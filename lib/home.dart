part of 'screens.dart';

extension _Home on Pages {
  Widget home(BuildContext context) {
    final saved = g.classic, today = g.now();
    final done = g.results.done(dateKey(today));
    final dark = c.night;
    Widget round(String key, String label, Widget icon, VoidCallback action) =>
        Glass(
          c,
          radius: 28,
          child: Press(
            key: ValueKey(key),
            onTap: action,
            label: label,
            radius: 27,
            child: SizedBox.square(
              dimension: 49,
              child: Center(
                child: AnimatedSwitcher(
                  duration: motion(context, 260),
                  child: icon,
                ),
              ),
            ),
          ),
        );
    Widget appear(Widget child, int delay) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion(context, 510 + delay),
      builder: (_, v, w) {
        final k = Curves.easeOutCubic.transform(
          ((v * (510 + delay) - delay) / 510).clamp(0, 1),
        );
        return Opacity(
          opacity: k,
          child: Transform.translate(offset: Offset(0, 16 * (1 - k)), child: w),
        );
      },
      child: child,
    );
    return SafeArea(
      child: LayoutBuilder(
        builder: (_, box) {
          final compact = box.maxHeight < 630;
          final height = max(box.maxHeight, compact ? 470.0 : 590.0);
          final pill = compact ? 56.0 : 67.0;
          final spacing = compact ? 12.0 : 17.0;
          Widget action(
            String key,
            Glyph icon,
            String text,
            Finish f,
            VoidCallback tap, {
            String? subtitle,
            String? label,
          }) {
            final fg = f == Finish.violet
                ? Colors.white
                : f == Finish.mint
                ? const Color(0xff093936)
                : c.ink;
            return Glass(
              c,
              radius: 42,
              finish: f,
              child: Press(
                key: ValueKey(key),
                label: label ?? text,
                radius: 42,
                onTap: tap,
                child: SizedBox(
                  height: pill,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 17 : 22,
                    ),
                    child: Row(
                      children: [
                        Etching(icon, fg, size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  text,
                                  style: type(
                                    compact ? 18 : 19,
                                    fg,
                                    weight: 780,
                                    spacing: -.35,
                                  ),
                                ),
                                if (subtitle != null)
                                  Text(
                                    subtitle,
                                    style: type(12, fg, weight: 640),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 24, color: fg),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          Widget link(String key, Glyph symbol, String text, Screen page) =>
              Expanded(
                child: Glass(
                  c,
                  radius: 23,
                  child: Press(
                    key: ValueKey(key),
                    label: text,
                    onTap: () => g.go(page),
                    radius: 23,
                    child: SizedBox(
                      height: compact ? 69 : 85,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Etching(symbol, c.ink, size: compact ? 24 : 29),
                          gap(5),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                text,
                                style: type(13.5, c.ink, weight: 720),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
          final bar = Row(
            children: [
              round(
                'music',
                g.music
                    ? tr('Выключить музыку', 'Mute music')
                    : tr('Включить музыку', 'Play music'),
                Icon(
                  g.music ? Icons.music_note_rounded : Icons.music_off_outlined,
                  key: ValueKey(g.music),
                  color: g.music ? c.primary : c.soft,
                  size: 24,
                ),
                () => g.setPref('music', !g.music),
              ),
              const Spacer(),
              round(
                'theme',
                dark
                    ? tr('Светлая тема', 'Light theme')
                    : tr('Тёмная тема', 'Dark theme'),
                Etching(
                  dark ? Glyph.sun : Glyph.moon,
                  c.ink,
                  key: ValueKey(dark),
                  size: 24,
                ),
                () => g.setPref('dark', !dark),
              ),
              if (gameModules.contains('settings')) ...[
                const SizedBox(width: 12),
                round(
                  'settings',
                  tr('Настройки', 'Settings'),
                  Etching(Glyph.sliders, c.ink, size: 25),
                  () => g.go(Screen.settings),
                ),
              ],
            ],
          );
          final info = saved == null
              ? null
              : '${g.level(saved.level)}  ·  ${durationLabel(saved.seconds)}';
          final menu = Glass(
            c,
            radius: compact ? 33 : 39,
            finish: Finish.panel,
            child: Padding(
              padding: EdgeInsets.all(compact ? 15 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  action(
                    'primary',
                    Glyph.play,
                    saved == null
                        ? tr('Новая игра', 'New game')
                        : tr('Продолжить', 'Continue'),
                    Finish.violet,
                    () => saved == null ? g.go(Screen.levels) : g.play(saved),
                    subtitle: info,
                    label: saved == null
                        ? null
                        : '${tr("Продолжить", "Continue")}, $info',
                  ),
                  if (saved != null) ...[
                    gap(spacing),
                    action(
                      'new',
                      Glyph.add,
                      tr('Новая игра', 'New game'),
                      Finish.clear,
                      () => g.go(Screen.levels),
                    ),
                  ],
                  if (gameModules.contains('daily')) ...[
                    gap(spacing),
                    action(
                      'daily',
                      done ? Glyph.solved : Glyph.calendar,
                      tr('Задача дня', 'Daily puzzle'),
                      Finish.mint,
                      () => g.go(Screen.daily),
                      label:
                          '${tr("Задача дня", "Daily puzzle")}, ${shortDate(today)}${done ? tr(", решено", ", solved") : ""}',
                    ),
                  ],
                  gap(spacing),
                  Row(
                    children: [
                      if (gameModules.contains('statistics'))
                        link(
                          'stats',
                          Glyph.bars,
                          tr('Статистика', 'Statistics'),
                          Screen.stats,
                        ),
                      SizedBox(width: spacing),
                      if (gameModules.contains('guide'))
                        link(
                          'guide',
                          Glyph.book,
                          tr('Как играть', 'How to play'),
                          Screen.guide,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                height: height,
                width: min(490, box.maxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 18 : 24,
                    compact ? 9 : 18,
                    compact ? 18 : 24,
                    compact ? 13 : 24,
                  ),
                  child: Column(
                    children: [
                      bar,
                      const Spacer(flex: 5),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 12,
                        ),
                        child: PixelTitle(dark, g.prefs['en']),
                      ),
                      const Spacer(flex: 3),
                      appear(menu, 115),
                      const Spacer(flex: 5),
                      appear(
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.apps_rounded, size: 17, color: c.soft),
                            const SizedBox(width: 8),
                            Text(
                              'BYKOV GAME FACTORY',
                              textScaler: TextScaler.noScaling,
                              style: type(11, c.soft, weight: 820, spacing: 2),
                            ),
                          ],
                        ),
                        195,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
