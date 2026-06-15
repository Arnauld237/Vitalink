import 'package:flutter/material.dart';

class ScannerOverlayPainter extends CustomPainter {
  final double scanLinePosition;
  final double cornerRadius;
  final double borderWidth;

  ScannerOverlayPainter({
    required this.scanLinePosition,
    this.cornerRadius = 16,
    this.borderWidth = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final viewfinderSize = size.shortestSide * 0.7;
    final left = (size.width - viewfinderSize) / 2;
    final top = (size.height - viewfinderSize) / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, viewfinderSize, viewfinderSize),
      Radius.circular(cornerRadius),
    );

    _drawDarkOverlay(canvas, size, rect);
    _drawCornerBorders(canvas, rect);
    _drawScanLine(canvas, rect);
  }

  void _drawDarkOverlay(Canvas canvas, Size size, RRect viewfinder) {
    canvas
      ..save()
      ..clipPath(
        Path()..addRRect(viewfinder)..fillType = PathFillType.evenOdd,
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      )
      ..restore();
  }

  void _drawCornerBorders(Canvas canvas, RRect rect) {
    const color = Color(0xFF00D4FF);
    const lineWidth = 30.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final r = rect.tlRadius.x;
    final outer = Rect.fromLTWH(
      rect.left - borderWidth / 2,
      rect.top - borderWidth / 2,
      rect.width + borderWidth,
      rect.height + borderWidth,
    );

    final path = Path()
      ..moveTo(outer.left + r, outer.top)
      ..lineTo(outer.left + r + lineWidth, outer.top)
      ..moveTo(outer.left + outer.width - r - lineWidth, outer.top)
      ..lineTo(outer.left + outer.width - r, outer.top)
      ..moveTo(outer.left + outer.width, outer.top + r)
      ..lineTo(outer.left + outer.width, outer.top + r + lineWidth)
      ..moveTo(
        outer.left + outer.width,
        outer.top + outer.height - r - lineWidth,
      )
      ..lineTo(outer.left + outer.width, outer.top + outer.height - r)
      ..moveTo(outer.left + outer.width - r, outer.top + outer.height)
      ..lineTo(outer.left + outer.width - r - lineWidth, outer.top + outer.height)
      ..moveTo(outer.left + r + lineWidth, outer.top + outer.height)
      ..lineTo(outer.left + r, outer.top + outer.height)
      ..moveTo(outer.left, outer.top + outer.height - r)
      ..lineTo(outer.left, outer.top + outer.height - r - lineWidth)
      ..moveTo(outer.left, outer.top + r + lineWidth)
      ..lineTo(outer.left, outer.top + r);

    canvas.drawPath(path, paint);
  }

  void _drawScanLine(Canvas canvas, RRect rect) {
    const scanGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x0000D4FF),
        Color(0xFF00D4FF),
        Color(0xCC00D4FF),
        Color(0xFF00D4FF),
        Color(0x0000D4FF),
      ],
    );

    final paint = Paint()..shader = scanGradient.createShader(
      Rect.fromLTWH(rect.left, scanLinePosition - 3, rect.width, 6),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left + 8,
          scanLinePosition - 2,
          rect.width - 16,
          4,
        ),
        const Radius.circular(2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScannerOverlayPainter oldDelegate) =>
      oldDelegate.scanLinePosition != scanLinePosition;
}
