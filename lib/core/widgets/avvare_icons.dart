import 'package:flutter/material.dart';

import '../theme.dart';

/// Thin rounded Lucide-style outline icons named in `design.md`:
/// - `droplets` (Take the Test)
/// - `scan-line` (Get Results)
/// - `sparkles` (Understand)
class AvvareLucideIcon extends StatelessWidget {
  const AvvareLucideIcon.droplets({
    super.key,
    this.size = 24,
    this.color = AvvareColors.primary,
  }) : _kind = _LucideIconKind.droplets;

  const AvvareLucideIcon.scanLine({
    super.key,
    this.size = 24,
    this.color = AvvareColors.primary,
  }) : _kind = _LucideIconKind.scanLine;

  const AvvareLucideIcon.sparkles({
    super.key,
    this.size = 24,
    this.color = AvvareColors.primary,
  }) : _kind = _LucideIconKind.sparkles;

  final double size;
  final Color color;
  final _LucideIconKind _kind;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LucideIconPainter(kind: _kind, color: color),
    );
  }
}

enum _LucideIconKind { droplets, scanLine, sparkles }

class _LucideIconPainter extends CustomPainter {
  _LucideIconPainter({required this.kind, required this.color});

  final _LucideIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case _LucideIconKind.droplets:
        final largeDrop = Path()
          ..moveTo(15.2 * s, 9.4 * s)
          ..cubicTo(17.8 * s, 12.2 * s, 19.5 * s, 14.3 * s, 19.5 * s, 16.5 * s)
          ..cubicTo(19.5 * s, 19.2 * s, 17.3 * s, 21.2 * s, 14.7 * s, 21.2 * s)
          ..cubicTo(12.1 * s, 21.2 * s, 9.9 * s, 19.2 * s, 9.9 * s, 16.5 * s)
          ..cubicTo(9.9 * s, 14.3 * s, 11.6 * s, 12.2 * s, 14.2 * s, 9.4 * s)
          ..cubicTo(14.5 * s, 9.1 * s, 14.9 * s, 9.1 * s, 15.2 * s, 9.4 * s)
          ..close();
        final smallDrop = Path()
          ..moveTo(7.4 * s, 3.3 * s)
          ..cubicTo(9.1 * s, 5.2 * s, 10.2 * s, 6.7 * s, 10.2 * s, 8.2 * s)
          ..cubicTo(10.2 * s, 9.9 * s, 8.8 * s, 11.2 * s, 7.1 * s, 11.2 * s)
          ..cubicTo(5.4 * s, 11.2 * s, 4.0 * s, 9.9 * s, 4.0 * s, 8.2 * s)
          ..cubicTo(4.0 * s, 6.7 * s, 5.1 * s, 5.2 * s, 6.8 * s, 3.3 * s)
          ..cubicTo(7.0 * s, 3.1 * s, 7.2 * s, 3.1 * s, 7.4 * s, 3.3 * s)
          ..close();
        canvas.drawPath(largeDrop, paint);
        canvas.drawPath(smallDrop, paint);

      case _LucideIconKind.scanLine:
        final tl = Path()
          ..moveTo(3 * s, 7 * s)
          ..lineTo(3 * s, 5 * s)
          ..quadraticBezierTo(3 * s, 3 * s, 5 * s, 3 * s)
          ..lineTo(7 * s, 3 * s);
        final tr = Path()
          ..moveTo(17 * s, 3 * s)
          ..lineTo(19 * s, 3 * s)
          ..quadraticBezierTo(21 * s, 3 * s, 21 * s, 5 * s)
          ..lineTo(21 * s, 7 * s);
        final bl = Path()
          ..moveTo(3 * s, 17 * s)
          ..lineTo(3 * s, 19 * s)
          ..quadraticBezierTo(3 * s, 21 * s, 5 * s, 21 * s)
          ..lineTo(7 * s, 21 * s);
        final br = Path()
          ..moveTo(21 * s, 17 * s)
          ..lineTo(21 * s, 19 * s)
          ..quadraticBezierTo(21 * s, 21 * s, 19 * s, 21 * s)
          ..lineTo(17 * s, 21 * s);
        canvas.drawPath(tl, paint);
        canvas.drawPath(tr, paint);
        canvas.drawPath(bl, paint);
        canvas.drawPath(br, paint);
        canvas.drawLine(Offset(7 * s, 12 * s), Offset(17 * s, 12 * s), paint);

      case _LucideIconKind.sparkles:
        final star = Path()
          ..moveTo(11 * s, 3.5 * s)
          ..lineTo(12.8 * s, 9.2 * s)
          ..lineTo(18.5 * s, 11 * s)
          ..lineTo(12.8 * s, 12.8 * s)
          ..lineTo(11 * s, 18.5 * s)
          ..lineTo(9.2 * s, 12.8 * s)
          ..lineTo(3.5 * s, 11 * s)
          ..lineTo(9.2 * s, 9.2 * s)
          ..close();
        canvas.drawPath(star, paint);
        canvas.drawLine(Offset(19 * s, 3 * s), Offset(19 * s, 7 * s), paint);
        canvas.drawLine(Offset(17 * s, 5 * s), Offset(21 * s, 5 * s), paint);
        canvas.drawLine(Offset(5 * s, 17 * s), Offset(5 * s, 20 * s), paint);
        canvas.drawLine(
          Offset(3.5 * s, 18.5 * s),
          Offset(6.5 * s, 18.5 * s),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _LucideIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
