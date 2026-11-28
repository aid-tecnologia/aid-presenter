import 'package:aid_presenter/features/presentation/ink_controller.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:material_ui/material_ui.dart';

/// Canvas de tinta temporária sobreposto ao slide.
///
/// No HOST é interativo; no DISPLAY apenas desenha os traços recebidos.
class InkCanvas extends StatelessWidget {
  const InkCanvas({required this.controller, this.interactive = true, super.key});

  final InkController controller;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          behavior: interactive ? HitTestBehavior.opaque : HitTestBehavior.translucent,
          onPanStart: interactive
              ? (details) => controller.begin(
                    details.localPosition.dx / size.width,
                    details.localPosition.dy / size.height,
                  )
              : null,
          onPanUpdate: interactive
              ? (details) => controller.update(
                    details.localPosition.dx / size.width,
                    details.localPosition.dy / size.height,
                  )
              : null,
          onPanEnd: interactive ? (_) => controller.end() : null,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => CustomPaint(
              painter: _InkPainter(controller.strokes, size),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
    );
  }
}

class _InkPainter extends CustomPainter {
  const _InkPainter(this.strokes, this.size);

  final Iterable<InkStroke> strokes;
  final Size size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final now = DateTime.now();
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final opacity = stroke.opacity(now);
      if (opacity <= 0) continue;
      final paint = Paint()
        ..color = stroke.color.withValues(alpha: opacity)
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      final first = stroke.points.first;
      path.moveTo(first.x * size.width, first.y * size.height);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.x * size.width, point.y * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _InkPainter oldDelegate) => true;
}
