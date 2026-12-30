import 'package:game_core/game_core.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';

const _hues = [gameAccent, 0xff006456, 0xff963907, 0xff263650];
const _pastels = [0xffc7baff, 0xff75efda, 0xffffc08c, 0xffc0d8ff];

class PrismInk extends InkSet {
  const PrismInk(super.night, [this.index = 0]) : super(paper: gamePaper);
  final int index;
  Color get vivid => Color(_hues[index]);
  Color get light => Color(_pastels[index]);
  @override
  Color get primary => night ? light : vivid;
  @override
  Color get onPrimary => night ? const Color(0xff171528) : Colors.white;
  @override
  Color get bg => night ? const Color(0xff191a30) : Color(gamePaper);
  @override
  Color get ink => night ? const Color(0xfffcfbff) : const Color(0xff19192c);
  @override
  Color get soft => night ? const Color(0xffe0dfef) : const Color(0xff434154);
  @override
  Color get sheet => night ? const Color(0xff27283f) : const Color(0xfffffeff);
  @override
  Color get line => night ? const Color(0xff64627d) : const Color(0xffcbc7d7);
  @override
  Color get wash => Color.lerp(sheet, primary, night ? .20 : .105)!;
  Color get grid => night ? const Color(0xffe3e4fc) : const Color(0xff202036);
  Color get pen => night ? const Color(0xff76efff) : const Color(0xff134dbb);
  Gradient get ground => LinearGradient(
    begin: const Alignment(-.83, .74),
    end: const Alignment(.94, -.94),
    colors: night
        ? const [
            Color(0xff28253e),
            Color(0xff19192e),
            Color(0xff252840),
            Color(0xff25354c),
          ]
        : const [
            Color(0xffebded9),
            Color(0xfff8efe9),
            Color(0xffe8e4ed),
            Color(0xffa4afc2),
          ],
    stops: const [0, .45, .73, 1],
  );
}

enum Finish { clear, violet, mint, panel, keycap }

/// Fixed highlights and a moving inner rim simulate a curved transparent edge.
/// No full-screen blur, frame loop, or sampled background texture is needed.
class Glass extends StatefulWidget {
  const Glass(
    this.c, {
    super.key,
    required this.child,
    this.radius = 24,
    this.finish = Finish.clear,
  });
  final PrismInk c;
  final Widget child;
  final double radius;
  final Finish finish;
  @override
  State<Glass> createState() => _GlassState();
}

class _GlassState extends State<Glass> {
  bool down = false;
  void setDown(bool v) {
    if (v != down && widget.finish != Finish.panel) setState(() => down = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, f = widget.finish;
    final mint = f == Finish.mint, violet = f == Finish.violet;
    final panel = f == Finish.panel, keycap = f == Finish.keycap;
    final tint = violet
        ? const Color(0xff753bee)
        : mint
        ? const Color(0xff26dbd2)
        : const Color(0xff83799f);
    final glass = c.night ? const Color(0xff403f61) : Colors.white;
    final colors = violet
        ? const [
            Color(0xff9876fd),
            Color(0xff7551e7),
            Color(0xff5b34c5),
            Color(0xff8764f8),
          ]
        : mint
        ? const [
            Color(0xffb3fff5),
            Color(0xff67e5d6),
            Color(0xff4dc8c2),
            Color(0xff9bf3e5),
          ]
        : [
            glass.withValues(alpha: keycap ? .91 : .64),
            glass.withValues(
              alpha: keycap
                  ? .68
                  : panel
                  ? .16
                  : .26,
            ),
            glass.withValues(alpha: keycap ? .66 : .18),
            (panel
                    ? (c.night
                          ? const Color(0xff665699)
                          : const Color(0xffc9c3ff))
                    : glass)
                .withValues(alpha: .44),
          ];
    return Listener(
      onPointerDown: (_) => setDown(true),
      onPointerUp: (_) => setDown(false),
      onPointerCancel: (_) => setDown(false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: down ? 1.0 : 0.0),
        duration: motion(context, down ? 95 : 350),
        curve: down ? Curves.easeOut : Curves.easeOutQuart,
        builder: (_, v, child) => Transform.translate(
          offset: Offset(0, v * (keycap ? 1.0 : 2.6)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
                stops: const [0, .28, .7, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: (c.night ? Colors.black : const Color(0xff44385e))
                      .withValues(
                        alpha:
                            (panel
                                ? .17
                                : keycap
                                ? .115
                                : .20) *
                            (1 - .55 * v),
                      ),
                  offset: Offset(
                    panel ? 7 : 2,
                    (panel
                            ? 13
                            : keycap
                            ? 4
                            : 8) *
                        (1 - v * .65),
                  ),
                  blurRadius: panel
                      ? 24
                      : keycap
                      ? 6
                      : 11,
                  spreadRadius: panel ? -5 : -2,
                ),
                if (violet || mint)
                  BoxShadow(
                    color: tint.withValues(alpha: .56 - v * .35),
                    blurRadius: 13,
                    spreadRadius: -5,
                    offset: Offset(2, 10 - v * 6),
                  ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: _Rim(widget.radius, c.night, f, v),
              child: panel
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(widget.radius),
                        gradient: const RadialGradient(
                          center: Alignment(.97, .89),
                          radius: .64,
                          colors: [
                            Color(0x935DF9F3),
                            Color(0x4F98D9FF),
                            Color(0x308075FA),
                            Color(0x006a67f9),
                          ],
                          stops: [0, .3, .62, 1],
                        ),
                      ),
                      child: child,
                    )
                  : child,
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class _Rim extends CustomPainter {
  _Rim(this.radius, this.night, this.finish, this.pressure);
  final double radius, pressure;
  final bool night;
  final Finish finish;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 8) return;
    final r = Offset.zero & size;
    final t = RRect.fromRectAndRadius(r, Radius.circular(radius));
    final strong = finish == Finish.violet || finish == Finish.mint;
    final panel = finish == Finish.panel;
    void stroke(double inset, double width, Gradient gradient) {
      final brush = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = gradient.createShader(r);
      canvas.drawRRect(t.deflate(inset), brush);
    }

    final sheen = Colors.white.withValues(alpha: night ? .56 : .95);
    stroke(
      1.05,
      panel ? 2.1 : 1.55,
      LinearGradient(
        begin: Alignment(-.75 + pressure, -1),
        end: Alignment(.64, 1),
        colors: [
          sheen,
          const Color(0x43ffffff),
          Color(night ? 0x24ffffff : 0x388479a7),
          panel ? const Color(0xff9dfafa) : sheen,
        ],
        stops: const [0, .27, .68, .94],
      ),
    );
    stroke(
      2.95,
      2.4,
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: strong ? .32 : .17),
          Colors.transparent,
          Colors.transparent,
          Colors.white.withValues(alpha: strong ? .42 : .2),
        ],
        stops: const [0, .21, .76, 1],
      ),
    );
    if (strong) {
      final inner = t.deflate(4.5);
      final glint = Paint()
        ..shader = LinearGradient(
          begin: Alignment(-.18 + pressure, -1),
          end: Alignment(.05, .9),
          colors: const [
            Color(0x61ffffff),
            Color(0x09ffffff),
            Color(0x00ffffff),
            Color(0x28ffffff),
          ],
          stops: const [0, .28, .66, 1],
        ).createShader(r);
      canvas.drawRRect(inner, glint);
    }
    if (strong || panel) {
      stroke(
        1.9,
        1.15,
        LinearGradient(
          begin: Alignment(-1, -.4 + pressure),
          end: Alignment(1, .4),
          colors: const [
            Color(0x00ffffff),
            Color(0xdbffffff),
            Color(0x10ffffff),
            Color(0x00ffffff),
            Color(0xa6ffffff),
            Color(0x00ffffff),
          ],
          stops: const [0, .13, .28, .68, .91, 1],
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_Rim old) =>
      old.radius != radius ||
      old.pressure != pressure ||
      old.night != night ||
      old.finish != finish;
}
