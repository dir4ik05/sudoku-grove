part of 'screens.dart';

extension _Play on Pages {
  Widget play(BuildContext context) {
    final b = g.current!;
    return SafeArea(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final h = constraints.maxHeight;
          final compact = h < 680;
          final width = min(510.0, constraints.maxWidth - 24);
          // Reserve the toolbar and both key rows inside the system insets.
          final size = min(width, max(236.0, h - (compact ? 264 : 304)));
          final title = b.day == null
              ? g.level(b.level)
              : '${shortDate(DateTime.parse(b.day!))} · ${g.level(b.level)}';
          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          square(Glyph.arrow, tr('Назад', 'Back'), g.back),
                          Press(
                            key: const ValueKey('boardTheme'),
                            radius: 25,
                            label: tr('Тема поля', 'Board theme'),
                            onTap: () => showPalettes(context),
                            child: SizedBox.square(
                              dimension: 48,
                              child: Center(
                                child: Glass(
                                  c,
                                  radius: 18,
                                  child: SizedBox.square(
                                    dimension: 36,
                                    child: Icon(
                                      Icons.palette_outlined,
                                      color: c.primary,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 42),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: heading(title, size: 23),
                              ),
                            ),
                          ),
                          square(
                            g.paused ? Glyph.play : Glyph.pause,
                            g.paused
                                ? tr('Продолжить', 'Resume')
                                : tr('Пауза', 'Pause'),
                            () => g.pause(!g.paused),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(5, 2, 5, compact ? 6 : 10),
                        child: Row(
                          children: [
                            Etching(Glyph.clock, c.soft, size: 19),
                            const SizedBox(width: 5),
                            ValueListenableBuilder<int>(
                              valueListenable: g.clock,
                              builder: (_, v, child) => Text(
                                durationLabel(v),
                                style: type(15, c.ink, weight: 730),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              g.prefs['check']
                                  ? tr(
                                      'Ошибки  ${b.mistakes}',
                                      'Mistakes  ${b.mistakes}',
                                    )
                                  : tr('Проверка выкл.', 'Check off'),
                              style: type(13, c.soft),
                            ),
                          ],
                        ),
                      ),
                      if (g.paused)
                        SizedBox(
                          height: size,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.pause_circle_outline_rounded,
                                  color: c.primary,
                                  size: 60,
                                ),
                                gap(16),
                                heading(tr('Пауза', 'Paused')),
                                gap(25),
                                ActionButton(
                                  c,
                                  tr('Продолжить', 'Resume'),
                                  () => g.pause(false),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SizedBox.square(
                          dimension: size,
                          child: board(context, b, size),
                        ),
                      if (!g.paused) ...[
                        gap(compact ? 5 : 10),
                        Row(
                          children: [
                            toolButton(
                              context,
                              Glyph.undo,
                              tr('Отмена', 'Undo'),
                              b.history.isEmpty
                                  ? null
                                  : () => g.move(undo: true),
                            ),
                            toolButton(
                              context,
                              Glyph.erase,
                              tr('Стереть', 'Erase'),
                              b.fixed(b.selected) ||
                                      (b.values[b.selected] == 0 &&
                                          b.marks[b.selected] == 0)
                                  ? null
                                  : () => g.move(digit: 0),
                            ),
                            toolButton(
                              context,
                              Glyph.pencil,
                              tr('Заметки', 'Notes'),
                              g.pencil,
                              active: b.pencil,
                            ),
                            toolButton(
                              context,
                              Glyph.hint,
                              tr('Подсказка', 'Hint'),
                              () => g.move(hint: true),
                            ),
                          ],
                        ),
                        gap(compact ? 5 : 10),
                        Column(
                          children: [
                            for (final group in [
                              [1, 2, 3, 4, 5],
                              [6, 7, 8, 9],
                            ])
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (final digit in group)
                                    number(
                                      b,
                                      digit,
                                      width / 5,
                                      compact ? 52 : 63,
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ] else
                        SizedBox(height: compact ? 168 : 200),
                      gap(4),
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

  Widget toolButton(
    BuildContext context,
    Glyph icon,
    String name,
    VoidCallback? tap, {
    bool active = false,
  }) {
    final color = tap == null
        ? c.soft.withValues(alpha: .5)
        : active
        ? c.onPrimary
        : c.primary;
    return Expanded(
      child: Press(
        onTap: tap,
        label: name,
        selected: active,
        fill: active ? c.primary : null,
        radius: 14,
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedRotation(
                turns: active ? -.035 : 0,
                duration: motion(context, 230),
                curve: Curves.easeOutCubic,
                child: Etching(icon, color, size: 25),
              ),
              gap(4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, style: type(11.5, color, weight: 640)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget number(Board b, int d, double w, double h) {
    final count = b.left(d), selected = b.values[b.selected] == d;
    final fg = selected
        ? c.onPrimary
        : count == 0
        ? c.soft
        : c.primary;
    return SizedBox(
      width: w - .1,
      height: h + 4,
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Glass(
          c,
          finish: Finish.keycap,
          radius: 15,
          child: Press(
            key: ValueKey('digit$d'),
            onTap: () => g.move(digit: d),
            label: tr('$d, осталось $count', '$d, $count left'),
            radius: 16,
            fill: selected
                ? c.primary
                : count == 0
                ? c.bg.withValues(alpha: .42)
                : null,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$d',
                      style: type(
                        h < 60 ? 24 : 29,
                        fg,
                        weight: 760,
                        height: 1.12,
                      ),
                    ),
                    Text(
                      '$count',
                      style: type(11, selected ? fg : c.soft, weight: 680),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget board(BuildContext context, Board b, double size) {
    final cell = size / 9;
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: CustomPaint(
          foregroundPainter: _Grid(c),
          child: ColoredBox(
            color: c.sheet,
            child: Column(
              children: [
                for (int row = 0; row < 9; row++)
                  Row(
                    children: [
                      for (int col = 0; col < 9; col++)
                        tile(context, b, 9 * row + col, cell),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget tile(BuildContext context, Board b, int i, double size) {
    final v = b.values[i],
        selected = b.selected == i,
        match = v != 0 && v == b.values[b.selected],
        wrong =
            g.prefs['check'] && (b.wrong(i) || b.conflict(i) && !b.fixed(i));
    final focus = g.prefs['focus'] && peers[b.selected].contains(i);
    final fill = wrong
        ? (c.night ? const Color(0xff631d39) : const Color(0xffffd6dc))
        : selected
        ? c.primary
        : match
        ? Color.lerp(c.sheet, c.primary, c.night ? .33 : .24)!
        : focus
        ? c.wash
        : c.sheet;
    final color = wrong
        ? c.error
        : selected
        ? c.onPrimary
        : b.fixed(i)
        ? c.ink
        : c.pen;
    final marks = b.marks[i];
    final notes = [
      for (int d = 1; d <= 9; d++)
        if (marks & (1 << d) != 0) d,
    ];
    final description = v == 0
        ? (notes.isEmpty
              ? tr('пусто', 'empty')
              : tr('заметки $notes', 'notes $notes'))
        : '$v';
    final state = b.fixed(i)
        ? tr('дано', 'given')
        : wrong
        ? tr('ошибка', 'error')
        : '';
    return Semantics(
      label: tr(
        'Строка ${i ~/ 9 + 1}, столбец ${i % 9 + 1}, $description $state',
        'Row ${i ~/ 9 + 1}, column ${i % 9 + 1}, $description $state',
      ),
      selected: selected,
      button: true,
      child: GestureDetector(
        key: ValueKey('tile$i'),
        onTap: () => g.select(i),
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: motion(context, 180),
            curve: Curves.easeOutCubic,
            width: size,
            height: size,
            decoration: BoxDecoration(color: fill),
            foregroundDecoration: selected
                ? BoxDecoration(
                    border: Border.all(
                      width: 2,
                      color: wrong ? c.error : c.primary,
                    ),
                  )
                : null,
            child: Center(
              child: v != 0
                  ? TweenAnimationBuilder<double>(
                      key: ValueKey(v),
                      duration: motion(context, 220),
                      tween: Tween(begin: b.fixed(i) ? 1 : 0, end: 1),
                      curve: Curves.easeOutCubic,
                      builder: (_, s, child) => Opacity(
                        opacity: s,
                        child: Transform.scale(
                          scale: .84 + .16 * s,
                          child: child,
                        ),
                      ),
                      child: Text(
                        '$v',
                        textScaler: TextScaler.noScaling,
                        style: type(
                          size * .64,
                          color,
                          weight: b.fixed(i) ? 760 : 640,
                          height: 1.05,
                        ),
                      ),
                    )
                  : marks == 0
                  ? null
                  : Stack(
                      children: [
                        for (final n in notes)
                          Positioned(
                            left: (n - 1) % 3 * size / 3,
                            top: (n - 1) ~/ 3 * size / 3,
                            width: size / 3,
                            height: size / 3,
                            child: Center(
                              child: Text(
                                '$n',
                                textScaler: TextScaler.noScaling,
                                style: type(
                                  size * .28,
                                  selected ? c.onPrimary : c.ink,
                                  height: 1,
                                  weight: 720,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Grid extends CustomPainter {
  _Grid(this.c);
  final PrismInk c;
  @override
  bool shouldRepaint(_Grid old) => old.c.night != c.night;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.stroke;
    final w = size.width;
    for (int n = 1; n < 9; n++) {
      final s = w * n / 9;
      p
        ..color = n % 3 == 0 ? c.grid : c.grid.withValues(alpha: .52)
        ..strokeWidth = n % 3 == 0 ? 2.45 : .96;
      canvas.drawLine(Offset(0, s), Offset(w, s), p);
      canvas.drawLine(Offset(s, 0), Offset(s, w), p);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(1.38),
        const Radius.circular(8),
      ),
      p
        ..color = c.grid
        ..strokeWidth = 2.76,
    );
  }
}
