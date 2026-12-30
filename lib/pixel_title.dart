import 'package:material_ui/material_ui.dart';
import 'package:game_core/game_core.dart';

class PixelTitle extends StatelessWidget {
  const PixelTitle(this.night, this.english, {super.key});
  final bool night, english;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: english ? 'Sudoku' : 'Судоку',
    child: RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 42 / 10,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: motion(context, 660),
          builder: (_, v, _) =>
              CustomPaint(painter: _Letters(night, english, v)),
        ),
      ),
    ),
  );
}

class _Letters extends CustomPainter {
  _Letters(this.night, this.english, this.step);
  final bool night, english;
  final double step;
  // Six columns per glyph, plus a shared baseline for the legs of Д.
  static const _masks = {
    'С': [30, 63, 51, 48, 48, 51, 63, 30],
    'У': [51, 51, 51, 63, 31, 3, 63, 30],
    'Д': [15, 31, 27, 27, 27, 51, 63, 63, 33],
    'О': [30, 63, 51, 51, 51, 51, 63, 30],
    'К': [51, 51, 54, 60, 60, 54, 51, 51],
    'S': [31, 63, 48, 62, 31, 3, 63, 62],
    'U': [51, 51, 51, 51, 51, 51, 63, 30],
    'D': [62, 63, 51, 51, 51, 51, 63, 62],
  };
  @override
  void paint(Canvas canvas, Size size) {
    final letters = english ? 'SUDОКU' : 'СУДОКУ';
    final a = size.width / 42;
    for (int i = 0; i < letters.length; i++) {
      final progress = Curves.easeOutCubic.transform(
        ((step - i * .065) / .675).clamp(0, 1),
      );
      if (progress == 0) continue;
      final rows = _masks[letters[i]]!;
      final face = Path();
      for (int y = 0; y < rows.length; y++) {
        for (int x = 0; x < 6; x++) {
          if (rows[y] & (32 >> x) != 0) {
            face.addRect(Rect.fromLTWH(x * a, y * a, a + .10, a + .10));
          }
        }
      }
      canvas.save();
      canvas.translate((.32 + i * 7) * a, (1 - progress) * a * 1.7);
      void layer(double x, double y, Color color) {
        canvas.drawPath(
          face.shift(Offset(x * a, y * a)),
          Paint()..color = color.withValues(alpha: progress),
        );
      }

      layer(.33, .66, const Color(0xff58dbcf));
      layer(.16, .36, const Color(0xff9674fb));
      layer(0, 0, Color(night ? 0xfff5f2ff : 0xff222039));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Letters old) =>
      night != old.night || english != old.english || step != old.step;
}
