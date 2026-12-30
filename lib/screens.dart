import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:game_core/game_core.dart';

import 'glass.dart';
import 'pixel_title.dart';
import 'glyphs.dart';
import 'brand.dart';
import 'session.dart';
import 'sudoku/game.dart';
import 'sudoku/solver.dart';

part 'home.dart';
part 'play.dart';
part 'secondary.dart';
part 'themes.dart';

class Pages extends StatelessWidget {
  const Pages(this.g, this.c, this.screen, {super.key});
  final Session g;
  final PrismInk c;
  final Screen screen;
  String tr(String ru, String en) => g.tr(ru, en);
  Widget gap(double h) => SizedBox(height: h);
  Widget square(Glyph icon, String name, VoidCallback tap, {Color? color}) =>
      Press(
        key: ValueKey(icon),
        label: name,
        onTap: tap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(child: Etching(icon, color ?? c.ink, size: 25)),
        ),
      );
  Widget heading(String text, {double size = 33}) => Text(
    text,
    style: type(size, c.ink, weight: 820, spacing: -.65),
    textAlign: TextAlign.center,
  );
  Widget label(String text) => Text(
    text.toUpperCase(),
    style: type(11, c.soft, weight: 800, spacing: 1.55),
  );
  Widget card(List<Widget> children) => Glass(
    c,
    finish: Finish.panel,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0)
            Divider(color: c.line, height: 1, indent: 16, endIndent: 16),
          w,
        ],
      ],
    ),
  );
  Widget nav(String title) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 13),
    child: Row(
      children: [
        square(Glyph.arrow, tr('Назад', 'Back'), g.back),
        Expanded(child: heading(title, size: 24)),
        const SizedBox(width: 48),
      ],
    ),
  );
  Widget page(String title, List<Widget> items) => BoundedPage(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [nav(title), ...items, gap(24)],
    ),
    padding: 18,
  );
  @override
  Widget build(BuildContext context) => switch (screen) {
    Screen.home => home(context),
    Screen.levels => levels(context),
    Screen.play => play(context),
    Screen.settings => settings(context),
    Screen.guide => guide(),
    Screen.stats => stats(),
    Screen.daily => daily(),
    Screen.win => win(context),
  };
  Future<void> choose(BuildContext context, int n) async {
    if (g.classic != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: c.bg,
          title: Text(
            tr('Начать заново?', 'Start a new game?'),
            style: type(23, c.ink, serif: true),
          ),
          content: Text(
            tr(
              'Новая игра заменит текущую обычную партию. Задачи дня сохранятся.',
              'This replaces your current classic game. Daily games will stay saved.',
            ),
            style: type(15, c.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr('Отмена', 'Cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('Начать', 'Start')),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    g.start(n);
  }

  Widget levels(BuildContext context) {
    final detail = [
      tr('Один возможный вариант', 'Single candidates'),
      tr('Скрытые одиночки', 'Hidden singles'),
      tr('Пары и пересечения', 'Pairs and intersections'),
      tr('Продвинутая логика', 'Advanced logic'),
    ];
    return page(tr('Сложность', 'Difficulty'), [
      gap(8),
      Center(
        child: SizedBox(width: 164, child: PixelTitle(c.night, g.prefs['en'])),
      ),
      gap(14),
      card([
        for (int n = 0; n < 4; n++)
          Press(
            onTap: () => choose(context, n),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    height: 27,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int j = 0; j < 4; j++)
                          Container(
                            width: 5,
                            height: 9 + j * 5.0,
                            margin: const EdgeInsets.only(right: 3),
                            decoration: BoxDecoration(
                              color: j <= n ? c.primary : c.line,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.level(n), style: type(18, c.ink, weight: 730)),
                        gap(4),
                        Text(detail[n], style: type(13, c.soft)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.soft),
                ],
              ),
            ),
          ),
      ]),
      gap(17),
      if (gameModules.contains('guide'))
        Press(
          onTap: () => g.go(Screen.guide),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              tr('Как играть', 'How to play'),
              style: type(15, c.primary, weight: 750),
              textAlign: TextAlign.center,
            ),
          ),
        ),
    ]);
  }

  Widget win(BuildContext context) {
    final b = g.current!;
    return BoundedPage(
      Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              gap(20),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: motion(context, 610),
                curve: Curves.easeOutQuart,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Icon(
                  Icons.workspace_premium_outlined,
                  color: c.warm,
                  size: 72,
                ),
              ),
              gap(12),
              heading(
                g.record
                    ? tr('Новый рекорд!', 'New best!')
                    : tr('Решено!', 'Solved!'),
                size: 38,
              ),
              gap(8),
              Text(
                '${b.day == null ? tr("Классика", "Classic") : tr("Задача дня", "Daily puzzle")}  ·  ${g.level(b.level)}',
                style: type(15, c.soft),
              ),
              gap(18),
              Glass(
                c,
                finish: Finish.panel,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: 152,
                    child: PixelTitle(c.night, g.prefs['en']),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: [
                Row(
                  children: [
                    metric(durationLabel(b.seconds), tr('Время', 'Time')),
                    metric('${b.mistakes}', tr('Ошибки', 'Mistakes')),
                    metric('${b.hints}', tr('Подсказки', 'Hints')),
                  ],
                ),
                gap(32),
                ActionButton(
                  c,
                  tr('Новая игра', 'New game'),
                  () => g.go(Screen.levels),
                  icon: Icons.add_rounded,
                ),
                gap(10),
                ActionButton(
                  c,
                  tr('В меню', 'Home'),
                  () => g.go(Screen.home),
                  secondary: true,
                ),
                gap(18),
              ],
            ),
          ),
        ],
      ),
      padding: 0,
    );
  }
}
