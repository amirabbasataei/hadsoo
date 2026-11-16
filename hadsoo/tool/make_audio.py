#!/usr/bin/env python3
"""Synthesizes the game's music loop and sound effects into assets/audio/.

Everything is generated from code (numpy only), so the audio is original and
has no licensing strings attached. Requires numpy and ffmpeg (libvorbis).

    python3 tool/make_audio.py
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RNG = np.random.default_rng(7)


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def env(n, attack, release, curve=1.0):
    """Attack/release envelope over n samples."""
    a = max(1, int(attack * SR))
    r = max(1, int(release * SR))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a) if a < n else np.linspace(0, 1, n)
    if r < n:
        e[-r:] *= np.linspace(1, 0, r) ** curve
    return e


def epiano(freq, dur, vel=1.0):
    """Soft electric piano: two FM operators with a decaying brightness."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    idx = 1.6 * np.exp(-t * 3.2) * vel
    mod = np.sin(2 * np.pi * freq * 14 * t) * np.exp(-t * 18) * 0.35 * vel
    tone = np.sin(2 * np.pi * freq * t + idx * np.sin(2 * np.pi * freq * t) + mod)
    body = np.sin(2 * np.pi * freq * 0.5 * t) * 0.18
    return (tone + body) * np.exp(-t * 1.7) * env(n, 0.004, 0.25) * vel


def pad(freq, dur):
    """Warm pad: detuned triangle-ish voices with a slow swell."""
    n = int(dur * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for detune in (-0.0035, 0.0, 0.0035):
        f = freq * (1 + detune)
        for h, g in ((1, 1.0), (2, 0.28), (3, 0.1)):
            out += g * np.sin(2 * np.pi * f * h * t + RNG.uniform(0, 6.28))
    return out * env(n, 1.4, 1.8, 1.5) / 4


def bass(freq, dur):
    n = int(dur * SR)
    t = np.arange(n) / SR
    tone = np.sin(2 * np.pi * freq * t) + 0.25 * np.sin(2 * np.pi * freq * 2 * t)
    return tone * np.exp(-t * 1.1) * env(n, 0.02, 0.4)


def brush(dur, vel=1.0):
    """Very soft filtered-noise tick used as a gentle shaker."""
    n = int(dur * SR)
    noise = RNG.standard_normal(n)
    noise = np.convolve(noise, np.ones(6) / 6, mode="same")
    noise -= np.convolve(noise, np.ones(60) / 60, mode="same")
    t = np.arange(n) / SR
    return noise * np.exp(-t * 55) * vel


def reverb_ir(seconds=2.6, decay=2.4):
    n = int(seconds * SR)
    t = np.arange(n) / SR
    ir = RNG.standard_normal((2, n)) * np.exp(-t * decay)
    # Darken the tail so it stays mellow.
    for ch in range(2):
        k = np.ones(18) / 18
        ir[ch] = np.convolve(ir[ch], k, mode="same")
    ir[:, :int(0.012 * SR)] *= np.linspace(0, 1, int(0.012 * SR))
    return ir / np.sqrt(np.sum(ir ** 2, axis=1, keepdims=True)) * 0.9


def circular_reverb(stereo, wet):
    """Convolves with the impulse response around the loop so it stays seamless."""
    n = stereo.shape[1]
    ir = reverb_ir()
    ir_full = np.zeros((2, n))
    ir_full[:, : ir.shape[1]] = ir
    out = np.zeros_like(stereo)
    for ch in range(2):
        out[ch] = np.fft.irfft(np.fft.rfft(stereo[ch]) * np.fft.rfft(ir_full[ch]), n)
    return stereo * (1 - wet) + out * wet


def pan(mono, position):
    left = np.cos((position + 1) * np.pi / 4)
    right = np.sin((position + 1) * np.pi / 4)
    return np.stack([mono * left, mono * right])


# --------------------------------------------------------------------- music

BPM = 70
BEAT = 60 / BPM
BAR = 4 * BEAT

# Each chord: (bass root, chord tones for pad/keys), key of D minor / F major.
DM9 = (38, [57, 60, 64, 67])        # Dm9  : A C E G over D
BBM7 = (34, [57, 62, 65, 69])       # Bbmaj7: A D F A over Bb
FM7 = (41, [57, 60, 64, 67])        # Fmaj7: A C E A over F... voiced softly
C9 = (36, [55, 59, 62, 64])         # Cadd9: G B D E over C
GM7 = (43, [58, 62, 65, 69])        # Gm7  : Bb D F A over G
AM7 = (45, [55, 60, 64, 67])        # Am7  : G C E G over A
EM7B5 = (40, [56, 62, 65, 67])
BB6 = (34, [60, 62, 65, 69])

PROGRESSION_A = [DM9, BBM7, FM7, C9, DM9, BBM7, GM7, AM7]
PROGRESSION_B = [BBM7, FM7, GM7, AM7, BBM7, FM7, GM7, C9]
SECTIONS = [PROGRESSION_A, PROGRESSION_B, PROGRESSION_A, PROGRESSION_B]
SCALE = [62, 65, 67, 69, 72, 74, 77, 79, 81]  # D F G A C D F G A (D minor pent+)


def melody_for(chord_tones, bars_seed, density):
    """A sparse, singable line that favours chord tones and ends phrases low."""
    rng = np.random.default_rng(bars_seed)
    notes = []
    pos = 0.0
    last = 4
    while pos < 4.0:
        if rng.random() < density:
            step = rng.choice([-2, -1, -1, 1, 1, 2])
            last = int(np.clip(last + step, 0, len(SCALE) - 1))
            length = float(rng.choice([1.0, 1.5, 2.0]))
            notes.append((pos, SCALE[last], min(length, 4.0 - pos)))
            pos += length
        else:
            pos += float(rng.choice([0.5, 1.0]))
    return notes


def render_music():
    bars = sum(len(s) for s in SECTIONS)
    total = int(bars * BAR * SR)
    tail = int(8 * SR)
    mix = np.zeros((2, total + tail))
    bar_index = 0
    for section_index, prog in enumerate(SECTIONS):
        for chord in prog:
            start = int(bar_index * BAR * SR)
            root, tones = chord

            def put(sig, at, position=0.0, gain=1.0):
                s = start + int(at * SR)
                st = pan(sig, position) * gain
                mix[:, s : s + st.shape[1]] += st[:, : mix.shape[1] - s]

            # Pad: whole bar, lightly overlapping into the next.
            for k, tone in enumerate(tones):
                put(pad(midi(tone), BAR + 1.2), 0, (k - 1.5) * 0.35, 0.16)
            # Bass: root on 1, softly again on the "and" of 3.
            put(bass(midi(root), BEAT * 2.6), 0, 0, 0.5)
            put(bass(midi(root), BEAT * 1.4), BEAT * 2.5, 0, 0.32)
            # Keys: slow rolled arpeggio, different shape per section.
            order = [0, 1, 2, 3, 2, 1] if section_index % 2 == 0 else [0, 2, 1, 3, 1, 2]
            for j, o in enumerate(order):
                at = j * BEAT * 0.66
                if at >= BAR:
                    break
                put(epiano(midi(tones[o] + 12), 2.4, 0.55), at, 0.25 + 0.1 * (j % 2), 0.2)
            # Melody: only on the second half of each section so it breathes.
            if bar_index % 8 >= 2 or section_index >= 2:
                if (bar_index % 2) == 0 or section_index >= 2:
                    seed = 100 + bar_index
                    for pos, note, length in melody_for(tones, seed, 0.62):
                        put(epiano(midi(note), length * BEAT + 1.4, 0.8),
                            pos * BEAT, -0.2, 0.26)
            # Shaker: quiet eighth ticks with a lazy swing.
            for e in range(8):
                swing = BEAT * 0.5 * e + (BEAT * 0.07 if e % 2 else 0)
                put(brush(0.12, 0.5 if e % 2 else 0.8), swing, 0.4 if e % 2 else -0.4, 0.05)
            bar_index += 1
    # Fold the tail onto the start so the loop is seamless.
    loop = mix[:, :total].copy()
    loop[:, : mix.shape[1] - total] += mix[:, total:][:, : total]
    loop = circular_reverb(loop, 0.38)
    # Gentle high-frequency roll-off for the mellow character.
    k = np.ones(3) / 3
    for ch in range(2):
        loop[ch] = np.convolve(loop[ch], k, mode="same")
    loop -= loop.mean(axis=1, keepdims=True)
    loop /= np.max(np.abs(loop)) / 0.85
    return loop


# ------------------------------------------------------------------- effects


def sfx_tap():
    n = int(0.09 * SR)
    t = np.arange(n) / SR
    f = 520 * np.exp(-t * 18) + 380
    ph = 2 * np.pi * np.cumsum(f) / SR
    return (np.sin(ph) * np.exp(-t * 55) * 0.8
            + np.sin(2 * ph) * np.exp(-t * 90) * 0.15)


def sfx_delete():
    n = int(0.11 * SR)
    t = np.arange(n) / SR
    f = 360 - 140 * (t / 0.11)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) * np.exp(-t * 38) * 0.7


def sfx_reveal():
    """Soft rising whoosh plus a warm two-note pluck: a row being checked."""
    n = int(0.55 * SR)
    t = np.arange(n) / SR
    noise = RNG.standard_normal(n)
    noise = np.convolve(noise, np.ones(40) / 40, mode="same")
    swoosh = noise * np.sin(np.pi * np.clip(t / 0.4, 0, 1)) ** 2 * 1.8
    out = swoosh * 0.35
    for at, note in ((0.04, 74), (0.16, 81)):
        s = int(at * SR)
        p = epiano(midi(note), 0.5, 0.6) * 0.45
        out[s : s + len(p)] += p[: n - s]
    return out


def sfx_error():
    n = int(0.28 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for at, f in ((0.0, 196), (0.1, 165)):
        s = int(at * SR)
        m = n - s
        tt = np.arange(m) / SR
        tone = (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * f * 2 * tt))
        out[s:] += tone * np.exp(-tt * 14) * env(m, 0.004, 0.05) * 0.5
    return out


def sfx_hint():
    """Little ascending sparkle."""
    n = int(0.9 * SR)
    out = np.zeros(n)
    for i, note in enumerate((81, 86, 89, 93)):
        s = int(i * 0.07 * SR)
        t = np.arange(n - s) / SR
        tone = np.sin(2 * np.pi * midi(note) * t) * np.exp(-t * 7)
        tone += 0.25 * np.sin(2 * np.pi * midi(note) * 2 * t) * np.exp(-t * 12)
        out[s:] += tone * env(n - s, 0.003, 0.1) * 0.35
    return out


def sfx_win():
    """Warm rising arpeggio that settles on a bright major chord."""
    n = int(2.4 * SR)
    out = np.zeros(n)
    notes = [(0.0, 62), (0.12, 66), (0.24, 69), (0.36, 74), (0.5, 78), (0.64, 81)]
    for at, note in notes:
        s = int(at * SR)
        p = epiano(midi(note), 1.8, 0.9) * 0.4
        out[s : s + len(p)] += p[: n - s]
    for note in (62, 66, 69, 74):
        s = int(0.64 * SR)
        p = pad(midi(note), 1.6) * 0.5
        out[s : s + len(p)] += p[: n - s]
    return out


def sfx_lose():
    n = int(1.3 * SR)
    out = np.zeros(n)
    for at, note in ((0.0, 69), (0.22, 65), (0.46, 62)):
        s = int(at * SR)
        p = epiano(midi(note), 1.0, 0.7) * 0.5
        out[s : s + len(p)] += p[: n - s]
    return out


def sfx_star(index=0):
    """Bright bell; later stars sit higher."""
    n = int(1.1 * SR)
    t = np.arange(n) / SR
    base = midi(84 + 3 * index)
    tone = (np.sin(2 * np.pi * base * t)
            + 0.35 * np.sin(2 * np.pi * base * 2.76 * t) * np.exp(-t * 6)
            + 0.2 * np.sin(2 * np.pi * base * 5.4 * t) * np.exp(-t * 12))
    return tone * np.exp(-t * 4.2) * env(n, 0.003, 0.2) * 0.4


def sfx_coin():
    n = int(0.5 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for at, f in ((0.0, midi(88)), (0.07, midi(93))):
        s = int(at * SR)
        tt = t[: n - s]
        out[s:] += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 11) * 0.4
    return out * env(n, 0.002, 0.08)


def sfx_button():
    n = int(0.22 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for at, note in ((0.0, 74), (0.06, 79)):
        s = int(at * SR)
        tt = t[: n - s]
        out[s:] += np.sin(2 * np.pi * midi(note) * tt) * np.exp(-tt * 16) * 0.5
    return out * env(n, 0.003, 0.05)


# --------------------------------------------------------------------- output


def write_ogg(name, data, quality):
    """Encodes float samples (n,) or (2,n) in [-1,1] to assets/audio/<name>.ogg."""
    if data.ndim == 1:
        data = data[None, :]
    peak = np.max(np.abs(data))
    if peak > 0.95:
        data = data / peak * 0.95
    pcm = (np.clip(data.T, -1, 1) * 32767).astype("<i2")
    with tempfile.TemporaryDirectory() as tmp:
        wav = Path(tmp) / f"{name}.wav"
        with wave.open(str(wav), "wb") as w:
            w.setnchannels(data.shape[0])
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        OUT.mkdir(parents=True, exist_ok=True)
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav),
             "-c:a", "libvorbis", "-q:a", str(quality), str(OUT / f"{name}.ogg")],
            check=True,
        )


def main():
    write_ogg("music", render_music(), 3)
    for name, fn in {
        "tap": sfx_tap,
        "delete": sfx_delete,
        "reveal": sfx_reveal,
        "error": sfx_error,
        "hint": sfx_hint,
        "win": sfx_win,
        "lose": sfx_lose,
        "coin": sfx_coin,
        "button": sfx_button,
    }.items():
        write_ogg(name, fn(), 4)
    for i in range(3):
        write_ogg(f"star_{i + 1}", sfx_star(i), 4)


if __name__ == "__main__":
    main()
