import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/night_colors.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/round_icon.dart';
import '../../../core/widgets/sky_image.dart';
import '../cubit/album_state.dart';
import 'album_cell.dart';
import 'album_detail.dart';

const _gap = 12.0;
const _columns = 3;

/// The sky album: every constellation by sky, each showing its figure once it
/// is finished and «؟؟؟» before. Tapping a finished one opens it.
class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key, required this.state, required this.onBack});

  final AlbumState state;
  final VoidCallback onBack;

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  AlbumEntry? _open;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final top = math.max(MediaQuery.paddingOf(context).top + 8, 34.0);
    final open = _open;
    return DefaultTextStyle(
      style: AppText.night(14),
      child: Stack(
        children: [
          const Positioned.fill(child: SkyImage(SkyImage.mountains)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: top - RoundIconButton.margin),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 20 - RoundIconButton.margin,
                  end: 20,
                ),
                child: Row(
                  spacing: 10 - RoundIconButton.margin,
                  children: [
                    RoundIconButton(
                      icon: AppIcons.back,
                      label: Strings.back,
                      onPressed: widget.onBack,
                    ),
                    Expanded(
                      child: Text(
                        Strings.album,
                        style: AppText.night(20, weight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      Strings.ofTotal(state.finished, state.total),
                      style: AppText.night(13, color: NightColors.muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final side =
                        (box.maxWidth - 40 - _gap * (_columns - 1)) / _columns;
                    return ListView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        math.max(24, MediaQuery.paddingOf(context).bottom),
                      ),
                      children: [
                        for (final sky in state.skies) ...[
                          _SkyHeader(sky),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: _gap,
                            runSpacing: 16,
                            children: [
                              for (final entry in sky.entries)
                                AlbumCell(
                                  entry: entry,
                                  side: side,
                                  onTap: () => setState(() => _open = entry),
                                ),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          if (open != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _open = null),
                child: ColoredBox(
                  color: NightColors.sheet,
                  child: Center(
                    child: SingleChildScrollView(
                      child: AlbumDetail(entry: open),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkyHeader extends StatelessWidget {
  const _SkyHeader(this.sky);

  final AlbumSky sky;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          'آسمان ${sky.sky.name}',
          style: AppText.night(15, weight: FontWeight.w600),
        ),
      ),
      Text(
        Strings.ofTotal(sky.finished, sky.entries.length),
        style: AppText.night(12, color: NightColors.muted),
      ),
    ],
  );
}
