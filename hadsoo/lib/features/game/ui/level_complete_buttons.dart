import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/sequence.dart';
import '../../../core/widgets/svg_icon.dart';
import 'win_timeline.dart';

class NextLevelButton extends StatelessWidget {
  const NextLevelButton({super.key, required this.t, required this.onTap});

  final double t;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Fx(
    opacity: WinTimeline.ctaOpacity(t, 0),
    dy: WinTimeline.ctaDy(t, 0),
    scale: WinTimeline.ctaScale(t, 0),
    child: Semantics(
      button: true,
      label: Strings.nextLevel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.coralTop, AppColors.coralBottom],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(5, 2, 25, .4),
                offset: Offset(0, 10),
                blurRadius: 18,
              ),
              BoxShadow(color: AppColors.ribbonFold, offset: Offset(0, 5)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final width = box.maxWidth * .4;
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Transform(
                          alignment: Alignment.center,
                          transform:
                              Matrix4.translationValues(
                                WinTimeline.shine(t) / 100 * width,
                                0,
                                0,
                              ) *
                              Matrix4.skewX(-20 * math.pi / 180),
                          child: Container(
                            width: width,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color.fromRGBO(255, 255, 255, 0),
                                  Color.fromRGBO(255, 255, 255, .45),
                                  Color.fromRGBO(255, 255, 255, 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Text(
                      Strings.nextLevel,
                      style: AppText.display(
                        size: 24,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                    const SvgIcon(
                      AppIcons.next,
                      size: 22,
                      color: Color(0xFFFFFFFF),
                      strokeWidth: 2.8,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ShareButton extends StatelessWidget {
  const ShareButton({super.key, required this.t});

  final double t;

  @override
  Widget build(BuildContext context) => Fx(
    opacity: WinTimeline.ctaOpacity(t, 1),
    dy: WinTimeline.ctaDy(t, 1),
    scale: WinTimeline.ctaScale(t, 1),
    child: Semantics(
      button: true,
      label: Strings.share,
      excludeSemantics: true,
      child: Container(
        width: 60,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color.fromRGBO(255, 255, 255, .12),
          border: Border.all(color: AppColors.glassBorder, width: 1.5),
        ),
        child: const SvgIcon(
          AppIcons.share,
          size: 24,
          color: Color(0xFFFFFFFF),
        ),
      ),
    ),
  );
}
