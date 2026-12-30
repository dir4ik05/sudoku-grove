import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:sudoku/session.dart';
import 'package:sudoku/sudoku/bank.dart';
import 'package:sudoku/sudoku/game.dart';
import 'package:sudoku/sudoku/solver.dart';

void main() {
  test(
    'All bank entries are unique, solvable once, and rated by technique',
    () {
      final seen = <String>{};
      for (final (level, group) in bank.indexed) {
        expect(group, isNotEmpty);
        for (final (i, pair) in group.indexed) {
          final clues = pair.substring(0, 81), answer = pair.substring(81);
          expect(seen.add(answer), isTrue);
          expect(solutions(clues), [answer]);
          expect(grade(clues), level);
          final variant = Board.create(level, i);
          expect(solutions(variant.clues.join()), [variant.answer.join()]);
          expect(grade(variant.clues.join()), level);
        }
      }
      expect(solutions('0' * 81), hasLength(2));
      expect(solutions('11${'0' * 79}'), isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
  test('Fixed clues, notes, peer cleanup, undo, errors, erase and hint', () {
    final b = Board.create(0, 3);
    b.selected = b.clues.indexWhere((v) => v > 0);
    expect(b.enter(0), isFalse);
    final i = b.clues.indexOf(0),
        j = peers[i].firstWhere((p) => b.values[p] == 0);
    b.selected = j;
    b.pencil = true;
    b.enter(b.answer[i]);
    expect(b.marks[j], 1 << b.answer[i]);
    b.pencil = false;
    b.selected = i;
    b.enter(b.answer[i]);
    expect(b.marks[j], 0);
    b.undo();
    expect(b.marks[j], isNonZero);
    expect(b.values[i], 0);
    b.enter(b.answer[i] % 9 + 1);
    expect(b.wrong(i), isTrue);
    expect(b.mistakes, 1);
    b.enter(0);
    expect(b.values[i], 0);
    b.hint();
    expect(b.values[i], b.answer[i]);
    expect(b.hints, 1);
  });
  test(
    'Save queue survives restart, pause, separate daily, win exactly once',
    () async {
      final dir = await Directory.systemTemp.createTemp();
      addTearDown(() => dir.delete(recursive: true));
      final local = LocalSave(File('${dir.path}/save'));
      DateTime now() => DateTime(2026, 1, 1);
      final s = Session(store: local, now: now);
      s.setPref('haptic', false);
      s.start(1);
      s.tick();
      s.pause(true);
      s.tick();
      s.pause(false);
      s.move(hint: true);
      s.back();
      s.startDaily(now());
      s.pencil();
      s.move(digit: 5);
      await local.flushed;
      final next = Session(
        store: local,
        snapshot: await local.read(),
        now: now,
      );
      expect(next.saved, hasLength(2));
      expect(next.classic!.seconds, 1);
      expect(next.classic!.hints, 1);
      next.startDaily(now());
      final b = next.current!;
      expect(b.marks[b.selected], 32);
      next.move(undo: true);
      expect(b.marks[b.selected], 0);
      next.pencil();
      for (int i = 0; i < 81; i++) {
        if (b.fixed(i)) continue;
        next.select(i);
        next.move(digit: b.answer[i]);
      }
      next.move(hint: true);
      next.startDaily(now());
      expect(next.page, Screen.win);
      expect(next.results.games, hasLength(1));
      await local.flushed;
      final last = Session(snapshot: await local.read());
      expect(last.saved, hasLength(1));
      expect(last.results.done('2026-01-01'), isTrue);
    },
  );
  test('Date stability and calendar streak including yesterday', () {
    final date = DateTime(2026, 1, 1);
    expect(
      Board.daily(date).clues,
      Board.daily(DateTime(2026, 1, 1, 23)).clues,
    );
    expect(streak(['2025-12-30', '2025-12-31'], date), 2);
    expect(streak(['2025-12-31', '2026-01-01'], date), 2);
  });
  test('No offline rewards, charges or impressions', () async {
    final m = Monetization();
    expect(await m.requestExtraHint(), isFalse);
    expect(await m.afterWin(4), isFalse);
    expect(await m.shop.buyAdFree(), isFalse);
  });
}
