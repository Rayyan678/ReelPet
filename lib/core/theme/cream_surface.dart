import 'package:flutter/material.dart';

/// Adds a subtle paper texture over the app.
class CreamSurface extends StatelessWidget {
  const CreamSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        const IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _PaperGrain())),
        ),
      ],
    );
  }
}

class _PaperGrain extends CustomPainter {
  const _PaperGrain();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = const Color(0x0D303F50);
    for (var y = 0; y < size.height; y += 9) {
      for (var x = 0; x < size.width; x += 11) {
        final offset = (x * 17 + y * 13) % 7;
        canvas.drawCircle(Offset(x + offset.toDouble(), y + offset / 2), .55, ink);
      }
    }
  }

  @override
  bool shouldRepaint(_PaperGrain oldDelegate) => false;
}
