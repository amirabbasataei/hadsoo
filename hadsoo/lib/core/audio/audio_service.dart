import 'dart:async';
import 'dart:developer' as developer;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Every sound effect. [file] is the name under `assets/audio/`, [volume] is
/// relative to the music, and [voices] is how many can overlap.
enum Sfx {
  tap('tap', .5, voices: 3),
  delete('delete', .45),
  reveal('reveal', .6),
  error('error', .55),
  hint('hint', .6),
  win('win', .7),
  lose('lose', .6),
  coin('coin', .45, voices: 6),
  button('button', .55),
  star1('star_1', .55),
  star2('star_2', .55),
  star3('star_3', .55);

  const Sfx(this.file, this.volume, {this.voices = 2});

  final String file;
  final double volume;
  final int voices;

  /// The bell for the [index]th star (0 based) of the level result.
  static Sfx star(int index) => const [star1, star2, star3][index];
}

/// Plays the background music and the sound effects.
///
/// Audio is a nicety, never a requirement: until [start] has loaded a sound,
/// or if the device cannot play it, calls are silently ignored.
class AudioService with WidgetsBindingObserver {
  static const _musicAsset = 'audio/music.ogg';
  static const _musicVolume = .28;

  AudioPlayer? _music;
  final _pools = <Sfx, AudioPool>{};
  bool _musicPlaying = false;

  /// Starts the looping music, then loads the sound effects.
  Future<void> start() async {
    try {
      WidgetsBinding.instance.addObserver(this);
      final music = _music = AudioPlayer();
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setVolume(_musicVolume);
      await music.play(AssetSource(_musicAsset));
      _musicPlaying = true;

      // Effects must not take audio focus, or each one would pause the music.
      final context = AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build();
      for (final sfx in Sfx.values) {
        _pools[sfx] = await AudioPool.create(
          source: AssetSource('audio/${sfx.file}.ogg'),
          maxPlayers: sfx.voices,
          audioContext: context,
        );
      }
    } on Object catch (error, stack) {
      developer.log('Audio unavailable', error: error, stackTrace: stack);
    }
  }

  /// Plays [sfx] without waiting for it.
  void play(Sfx sfx) => unawaited(_play(sfx));

  Future<void> _play(Sfx sfx) async {
    try {
      await _pools[sfx]?.start(volume: sfx.volume);
    } on Object catch (error, stack) {
      developer.log('Could not play $sfx', error: error, stackTrace: stack);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final music = _music;
    if (music == null || !_musicPlaying) return;
    if (state == AppLifecycleState.paused) {
      music.pause();
    } else if (state == AppLifecycleState.resumed) {
      music.resume();
    }
  }
}
