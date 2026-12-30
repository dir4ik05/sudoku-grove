import 'package:material_ui/material_ui.dart';

/// Open strokes, lightly tinted panes and a highlight along the inside edge.
enum Glyph {
  sprig,
  moon,
  sun,
  sliders,
  play,
  add,
  calendar,
  bars,
  book,
  arrow,
  pause,
  clock,
  undo,
  erase,
  pencil,
  hint,
  solved,
}

class Etching extends StatelessWidget {
  const Etching(this.shape, this.color, {super.key, this.size = 26});
  final Glyph shape;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _Etcher(shape, color)),
  );
}

class _Etcher extends CustomPainter {
  const _Etcher(this.shape, this.color);
  final Glyph shape;
  final Color color;
  @override
  bool shouldRepaint(_Etcher old) => old.shape != shape || old.color != color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final tint = Paint();
    void line(double x, double y, double a, double b) =>
        canvas.drawLine(Offset(x, y), Offset(a, b), pen);
    void pane(Path path, [double amount = .3]) {
      tint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: color.a * .03),
          color.withValues(alpha: color.a * amount),
        ],
      ).createShader(path.getBounds());
      canvas.drawPath(path, tint);
      canvas.drawPath(path, pen);
    }

    void box(
      double l,
      double t,
      double w,
      double h,
      double radius, [
      double amount = .32,
    ]) => pane(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(l, t, w, h),
          Radius.circular(radius),
        ),
      ),
      amount,
    );
    void dot(double x, double y, [double r = 1.32]) =>
        canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
    void orb(double x, double y, double radius) => pane(
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: radius)),
    );
    switch (shape) {
      case Glyph.sprig:
        pen.strokeWidth = 1.45;
        pane(
          Path()
            ..moveTo(13.5, 17)
            ..cubicTo(11, 8, 18, 4, 27, 3)
            ..cubicTo(27, 12, 22, 18, 13.5, 17)
            ..close(),
          .6,
        );
        pane(
          Path()
            ..moveTo(11, 22)
            ..quadraticBezierTo(2, 20, 3.8, 10)
            ..quadraticBezierTo(13, 13, 11, 22)
            ..close(),
          .45,
        );
        pane(
          Path()
            ..moveTo(12, 24)
            ..quadraticBezierTo(18, 16, 27, 21)
            ..quadraticBezierTo(21, 29, 12, 24)
            ..close(),
          .38,
        );
        canvas.drawPath(
          Path()
            ..moveTo(8.5, 29)
            ..quadraticBezierTo(12, 18, 21.5, 9),
          pen,
        );
      case Glyph.moon:
        pane(
          Path()
            ..moveTo(16.5, 4.7)
            ..cubicTo(2, 4, 0, 26, 15, 27.7)
            ..quadraticBezierTo(24, 28.5, 27.5, 19)
            ..cubicTo(18.5, 22, 12, 13, 16.5, 4.7)
            ..close(),
        );
        line(24, 4.8, 24, 11.4);
        line(20.7, 8.1, 27.3, 8.1);
      case Glyph.sun:
        orb(16, 16, 7);
        for (int i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(16, 16);
          canvas.rotate(i * .7853981634);
          line(0, -11, 0, -13.6);
          canvas.restore();
        }
      case Glyph.sliders:
        line(4, 10, 8, 10);
        orb(11.5, 10, 3.5);
        line(15, 10, 28, 10);
        line(4, 22, 17, 22);
        orb(20.5, 22, 3.5);
        line(24, 22, 28, 22);
      case Glyph.play:
        pane(
          Path()
            ..moveTo(9, 7)
            ..quadraticBezierTo(9, 4, 12, 5.5)
            ..lineTo(26, 14.2)
            ..quadraticBezierTo(28.6, 16, 26, 17.8)
            ..lineTo(12, 26.5)
            ..quadraticBezierTo(9, 28, 9, 25)
            ..close(),
          .7,
        );
      case Glyph.add:
        line(16, 6, 16, 26);
        line(6, 16, 26, 16);
      case Glyph.calendar:
      case Glyph.solved:
        box(4, 6.6, 24, 22, 5.2, .25);
        line(4, 13, 28, 13);
        line(10, 3.6, 10, 9);
        line(22, 3.6, 22, 9);
        if (shape == Glyph.solved) {
          line(11, 20.5, 14.6, 24);
          line(14.6, 24, 21, 17.5);
        } else {
          for (final x in [10.5, 16.0, 21.5]) {
            dot(x, 18.3, 1.05);
            if (x < 21) dot(x, 23, 1.05);
          }
        }
      case Glyph.bars:
        box(4, 15, 5.8, 12.6, 2.4, .22);
        box(13.1, 4, 5.8, 23.6, 2.4, .53);
        box(22.2, 10, 5.8, 17.6, 2.4, .32);
      case Glyph.book:
        for (int i = 0; i < 2; i++) {
          canvas.save();
          if (i == 1) {
            canvas.translate(32, 0);
            canvas.scale(-1, 1);
          }
          pane(
            Path()
              ..moveTo(16, 8)
              ..quadraticBezierTo(10, 4.1, 3.2, 6.3)
              ..lineTo(3.2, 25)
              ..quadraticBezierTo(9, 23, 16, 26.8)
              ..close(),
            i == 1 ? .2 : .36,
          );
          canvas.restore();
        }
        line(20.5, 6.3, 20.5, 14.5);
        line(20.5, 14.5, 22.7, 12.6);
        line(22.7, 12.6, 25, 14.5);
        line(25, 14.5, 25, 5.7);
      case Glyph.arrow:
        line(5, 16, 27, 16);
        line(5, 16, 14, 7);
        line(5, 16, 14, 25);
      case Glyph.pause:
        box(7, 5, 6, 22, 2.9, .45);
        box(19, 5, 6, 22, 2.9, .45);
      case Glyph.clock:
        orb(16, 17.8, 11.1);
        line(13, 2.7, 19, 2.7);
        line(16, 17.8, 20.5, 12);
        dot(16, 17.8);
      case Glyph.undo:
        canvas.drawPath(
          Path()
            ..moveTo(4, 12)
            ..lineTo(18.5, 12)
            ..cubicTo(31, 12, 31, 26, 18.5, 26)
            ..lineTo(12, 26),
          pen,
        );
        line(4, 12, 11, 5);
        line(4, 12, 11, 19);
      case Glyph.erase:
        pane(
          Path()
            ..moveTo(4, 18)
            ..lineTo(16.5, 5.5)
            ..quadraticBezierTo(19, 3, 21.6, 5.5)
            ..lineTo(28, 12)
            ..quadraticBezierTo(30, 14, 27.7, 16.4)
            ..lineTo(17, 27)
            ..lineTo(10, 27)
            ..lineTo(4, 21)
            ..quadraticBezierTo(2.4, 19.5, 4, 18)
            ..close(),
          .37,
        );
        line(10, 12, 21, 23);
        line(16, 27, 28, 27);
      case Glyph.pencil:
        pane(
          Path()
            ..moveTo(4, 28)
            ..lineTo(6, 20)
            ..lineTo(21, 5)
            ..quadraticBezierTo(23.4, 2.4, 26, 5)
            ..lineTo(27, 6)
            ..quadraticBezierTo(29.5, 8.6, 27, 11)
            ..lineTo(12, 26)
            ..close(),
          .44,
        );
        line(18, 8, 24, 14);
        line(6, 20, 12, 26);
        line(19, 27, 28, 27);
      case Glyph.hint:
        pane(
          Path()
            ..moveTo(11.4, 22)
            ..cubicTo(11, 17, 6.5, 17, 6.5, 11.7)
            ..cubicTo(6.5, -.4, 25.5, -.4, 25.5, 11.7)
            ..cubicTo(25.5, 17, 21, 17, 20.6, 22)
            ..close(),
          .42,
        );
        line(12, 25.4, 20, 25.4);
        line(14.5, 28.8, 17.5, 28.8);
        line(16, 21, 16, 15);
        line(13, 12.5, 16, 15);
        line(16, 15, 19, 12.5);
    }
  }
}
