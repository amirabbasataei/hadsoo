import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Short ivory message with a red "!" badge.
class AppToast extends StatelessWidget {
  const AppToast(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 14, 8),
    decoration: BoxDecoration(
      color: AppColors.ivory,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color.fromRGBO(10, 5, 40, .35),
          offset: Offset(0, 8),
          blurRadius: 16,
        ),
        BoxShadow(color: AppColors.ivoryEdge, offset: Offset(0, 4)),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        const CustomPaint(size: Size(18, 18), painter: _BadgePainter()),
        Text(
          text,
          style: AppText.ui(
            size: 14,
            weight: FontWeight.w800,
            color: AppColors.ink,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(const Offset(9, 9), 8, Paint()..color = AppColors.coral);
    final white = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9, 4.6), const Offset(9, 10), white);
    canvas.drawCircle(
      const Offset(9, 12.9),
      1.2,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  @override
  bool shouldRepaint(_BadgePainter old) => false;
}
