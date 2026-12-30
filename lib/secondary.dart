part of 'screens.dart';

extension _Secondary on Pages {
  String shortDate(DateTime date) {
    final month = tr(
      'янв фев мар апр май июн июл авг сен окт ноя дек',
      'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec',
    ).split(' ')[date.month - 1];
    return '${date.day} $month';
  }

  Widget metric(String number, String name) => Expanded(
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(number, style: type(25, c.ink, weight: 760)),
        ),
        gap(4),
        Text(name, style: type(12, c.soft), textAlign: TextAlign.center),
      ],
    ),
  );
  Widget settings(BuildContext context) {
    Widget toggle(String key, String text, IconData icon) => Press(
      onTap: () => g.setPref(key, !(key == 'music' ? g.music : g.prefs[key])),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 7, 9, 7),
        child: Row(
          children: [
            Icon(icon, size: 22, color: c.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: type(15, c.ink))),
            Switch(
              value: key == "music" ? g.music : g.prefs[key],
              activeTrackColor: c.primary,
              onChanged: (value) => g.setPref(key, value),
            ),
          ],
        ),
      ),
    );
    return page(tr('Настройки', 'Settings'), [
      gap(12),
      label(tr('Игра', 'Game')),
      gap(10),
      card([
        toggle(
          'check',
          tr('Проверять ошибки', 'Check mistakes'),
          Icons.check_circle_outline_rounded,
        ),
        toggle(
          'focus',
          tr('Подсветка области', 'Highlight peers'),
          Icons.grid_on_rounded,
        ),
        toggle(
          'music',
          tr('Фоновая музыка', 'Background music'),
          Icons.music_note_rounded,
        ),
        toggle('haptic', tr('Вибрация', 'Haptics'), Icons.vibration_rounded),
        toggle(
          'sound',
          tr('Звук касаний', 'Tap sounds'),
          Icons.volume_up_outlined,
        ),
      ]),
      gap(26),
      label(tr('Оформление', 'Appearance')),
      gap(10),
      card([
        toggle(
          'dark',
          tr('Тёмная тема', 'Dark theme'),
          Icons.dark_mode_outlined,
        ),
        Press(
          key: const ValueKey('boardSettings'),
          onTap: () => showPalettes(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Row(
              children: [
                Icon(Icons.palette_outlined, color: c.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('Тема поля', 'Board theme'),
                    style: type(15, c.ink),
                  ),
                ),
                Text(
                  paletteName(g.palette),
                  style: type(14, c.primary, weight: 760),
                ),
                Icon(Icons.chevron_right_rounded, color: c.soft),
              ],
            ),
          ),
        ),
        if (gameLanguages.length > 1)
          Press(
            onTap: () => g.setPref('en', !g.prefs['en']),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
              child: Row(
                children: [
                  Icon(Icons.language_rounded, color: c.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(tr('Язык', 'Language'), style: type(15, c.ink)),
                  ),
                  Text(
                    tr('Русский', 'English'),
                    style: type(15, c.primary, weight: 750),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.swap_horiz_rounded, color: c.primary),
                ],
              ),
            ),
          ),
      ]),
      gap(28),
      Text(
        tr(
          'Прогресс хранится только на устройстве. Игра работает без интернета.',
          'Progress stays on this device. You can play offline.',
        ),
        style: type(13, c.soft, height: 1.55),
        textAlign: TextAlign.center,
      ),
    ]);
  }

  Widget daily() {
    final now = localDay(g.now()),
        today = dateKey(now),
        done = g.results.done(today);
    final days = [
      for (int d = -27 - now.weekday; d <= 7 - now.weekday; d++)
        localDay(now, d),
    ];
    final unfinished = g.saved.values.where(
      (b) => b.day != null && b.day!.compareTo(dateKey(days.first)) < 0,
    );
    Widget cell(DateTime day) {
      final key = dateKey(day),
          completed = g.results.done(key),
          active = g.saved.containsKey(key),
          future = day.isAfter(now),
          isToday = key == today;
      final fg = completed
          ? c.onPrimary
          : future
          ? c.soft.withValues(alpha: .5)
          : isToday
          ? c.primary
          : c.ink;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Press(
            key: ValueKey(key),
            onTap: completed || future ? null : () => g.startDaily(day),
            label:
                '${shortDate(day)} ${completed
                    ? tr("решено", "solved")
                    : active
                    ? tr("начато", "in progress")
                    : ""}',
            fill: completed
                ? c.primary
                : active
                ? c.wash
                : null,
            edge: isToday ? c.primary : null,
            radius: 14,
            child: SizedBox(
              height: 44,
              child: Center(
                child: completed
                    ? Icon(Icons.check_rounded, color: fg, size: 19)
                    : Text(
                        '${day.day}',
                        style: type(15, fg, weight: isToday ? 800 : 580),
                      ),
              ),
            ),
          ),
        ),
      );
    }

    return page(tr('Задача дня', 'Daily puzzle'), [
      gap(14),
      Row(
        children: [
          Icon(Icons.local_fire_department_outlined, color: c.warm),
          const SizedBox(width: 7),
          Text(
            tr(
              'Серия дней  ·  ${streak(g.results.days, now)}',
              'Day streak  ·  ${streak(g.results.days, now)}',
            ),
            style: type(16, c.ink, weight: 720),
          ),
          const Spacer(),
          Text(shortDate(now), style: type(15, c.soft)),
        ],
      ),
      gap(20),
      Text(
        '${shortDate(days.first)} — ${shortDate(days.last)}',
        style: type(15, c.soft),
        textAlign: TextAlign.center,
      ),
      gap(12),
      Row(
        children: [
          for (final name in tr(
            'Пн Вт Ср Чт Пт Сб Вс',
            'Mo Tu We Th Fr Sa Su',
          ).split(' '))
            Expanded(
              child: Text(
                name,
                style: type(12, c.soft),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
      gap(6),
      for (int row = 0; row < 5; row++)
        Row(children: days.skip(row * 7).take(7).map(cell).toList()),
      gap(18),
      if (!done || gameModules.contains('statistics'))
        ActionButton(
          c,
          done
              ? tr('Задача решена', 'Solved today')
              : g.saved.containsKey(today)
              ? tr('Продолжить', 'Continue')
              : tr('Играть сегодня', 'Play today'),
          done ? () => g.go(Screen.stats) : () => g.startDaily(now),
          icon: done ? Icons.bar_chart_rounded : Icons.play_arrow_rounded,
        ),
      gap(14),
      if (!done || gameModules.contains('statistics'))
        Text(
          done
              ? tr(
                  'Нажмите, чтобы открыть статистику.',
                  'Tap to view your statistics.',
                )
              : tr(
                  'Сегодня · ${g.level(Board.daily(now).level)}',
                  'Today · ${g.level(Board.daily(now).level)}',
                ),
          textAlign: TextAlign.center,
          style: type(14, c.soft),
        ),
      gap(20),
      Text(
        tr(
          'Выберите прошедший день, чтобы решить пропущенную задачу.',
          'Select a past day to catch up on missed puzzles.',
        ),
        style: type(14, c.soft, height: 1.5),
        textAlign: TextAlign.center,
      ),
      for (final b in unfinished)
        TextButton(
          onPressed: () => g.play(b),
          child: Text('${tr("Продолжить", "Continue")} · ${b.day}'),
        ),
    ]);
  }

  Widget stats() {
    final r = g.results, games = r.games;
    final wins = games.length;
    final marks = [
      (tr('Первая победа', 'First win'), wins > 0),
      (tr('Без подсказок', 'No hints'), games.any((row) => row['hints'] == 0)),
      (
        tr('Без ошибок', 'No mistakes'),
        games.any((row) => row['mistakes'] == 0),
      ),
      (
        tr('Все сложности', 'All difficulties'),
        games.map((row) => row['level']).toSet().length == 4,
      ),
    ];
    return page(tr('Статистика', 'Statistics'), [
      gap(18),
      Row(
        children: [
          metric('${g.started}', tr('Начато', 'Started')),
          metric('$wins', tr('Решено', 'Solved')),
          metric('${r.days.length}', tr('Задач дня', 'Daily wins')),
        ],
      ),
      gap(30),
      label(tr('Победы и лучшее время', 'Wins and best times')),
      gap(12),
      card([
        for (int i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              children: [
                Expanded(child: Text(g.level(i), style: type(15, c.ink))),
                Text(
                  '${games.where((row) => row['level'] == i).length}',
                  style: type(15, c.soft),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 83,
                  child: FittedBox(
                    alignment: Alignment.centerRight,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      r.best(i) == null ? '—' : durationLabel(r.best(i)!),
                      style: type(16, c.primary, weight: 730),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ]),
      gap(26),
      label(tr('Достижения', 'Achievements')),
      gap(9),
      for (final (title, earned) in marks)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(
                earned
                    ? Icons.workspace_premium_outlined
                    : Icons.lock_outline_rounded,
                color: earned ? c.warm : c.soft,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: type(15, earned ? c.ink : c.soft)),
              ),
              if (earned) Icon(Icons.check_rounded, color: c.primary, size: 19),
            ],
          ),
        ),
    ]);
  }

  Widget guide() {
    final tips = [
      (
        Icons.grid_on_rounded,
        tr('По одному разу', 'Once each'),
        tr(
          'Заполните поле цифрами от 1 до 9. В каждой строке, столбце и квадрате 3 × 3 цифры не повторяются.',
          'Fill every row, column and 3 × 3 box with the numbers 1 to 9, without repeats.',
        ),
      ),
      (
        Icons.touch_app_outlined,
        tr('Начните с пропуска', 'Find a gap'),
        tr(
          'В строке ниже не хватает 5. Выберите пустую клетку и нажмите цифру под полем. Синие цифры можно менять.',
          'The row below needs a 5. Tap the empty cell and then the digit below the board. Blue digits are editable.',
        ),
      ),
      (
        Icons.edit_outlined,
        tr('Делайте заметки', 'Take notes'),
        tr(
          'Включите карандаш и отметьте варианты. Нажмите цифру повторно, чтобы убрать её. Выключите карандаш для обычного ввода.',
          'Turn on Notes and mark possible digits. Tap again to remove a digit. Turn Notes off to enter an answer.',
        ),
      ),
      (
        Icons.lightbulb_outline_rounded,
        tr('Если зашли в тупик', 'If you get stuck'),
        tr(
          'Подсказка впишет верную цифру. Отмена вернёт предыдущий ход. Число под каждой клавишей показывает, сколько таких цифр осталось поставить.',
          'Hint fills a correct digit. Undo reverses your last move. The count below each key shows how many are left.',
        ),
      ),
    ];
    return page(tr('Как играть', 'How to play'), [
      for (final (index, (icon, title, body)) in tips.indexed) ...[
        gap(11),
        Row(
          children: [
            Icon(icon, color: c.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: type(17, c.ink, weight: 750))),
          ],
        ),
        gap(7),
        Text(body, style: type(14, c.soft, weight: 540, height: 1.45)),
        if (index == 1) ...[
          gap(12),
          Row(
            children: [
              for (int n = 1; n < 10; n++)
                Expanded(
                  child: Container(
                    height: 39,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: n == 5 ? c.primary : c.wash,
                      border: Border.all(color: c.bg),
                    ),
                    child: Text(
                      n == 5 ? '?' : '$n',
                      style: type(18, n == 5 ? c.onPrimary : c.ink),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
      gap(15),
      ActionButton(
        c,
        tr('Выбрать сложность', 'Choose difficulty'),
        () => g.go(Screen.levels),
      ),
    ]);
  }
}
