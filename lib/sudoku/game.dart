import 'dart:math';

import 'package:game_core/game_core.dart';

import 'bank.dart';
import 'solver.dart';

class Board {
  Board(this.level, this.seed, this.day, this.clues, this.answer)
    : values = [...clues];
  final int level, seed;
  final String? day;
  final List<int> clues, answer;
  List<int> values;
  List<int> marks = List.filled(81, 0);
  bool pencil = false;
  int selected = -1, seconds = 0, mistakes = 0, hints = 0;
  final history = <Json>[];
  bool get won =>
      List.generate(81, (i) => i).every((i) => values[i] == answer[i]);
  bool fixed(int i) => clues[i] != 0;
  bool wrong(int i) => values[i] != 0 && values[i] != answer[i];
  bool conflict(int i) =>
      values[i] != 0 && peers[i].any((j) => values[j] == values[i]);
  int left(int d) => max(0, 9 - values.where((v) => v == d).length);
  factory Board.create(int level, int seed, {String? day}) {
    final pool = bank[level];
    final record = pool[seed % pool.length];
    final digits = List.generate(9, (i) => i + 1);
    // Fixed permutation algorithm so the daily puzzle is stable across SDKs.
    int state = seed;
    for (int i = 8; i > 0; i--) {
      state = (state * 48271 + 1) % 2147483647;
      final j = state % (i + 1);
      final swap = digits[j];
      digits[j] = digits[i];
      digits[i] = swap;
    }
    final nums = decode(record).map((d) => d == 0 ? 0 : digits[d - 1]).toList();
    final b = Board(level, seed, day, nums.sublist(0, 81), nums.sublist(81));
    b.selected = b.values.indexOf(0);
    return b;
  }
  factory Board.daily(DateTime date) {
    final serial = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2020)).inDays;
    return Board.create(
      [0, 1, 1, 2, 1, 2, 3][date.weekday - 1],
      serial + 100000,
      day: dateKey(date),
    );
  }
  Json toJson() => {
    'level': level,
    'seed': seed,
    'day': day,
    'clues': clues.join(),
    'answer': answer.join(),
    'values': values.join(),
    'marks': marks,
    'seconds': seconds,
    'hints': hints,
    'mistakes': mistakes,
    'selected': selected,
    'pencil': pencil,
    'history': history,
  };
  factory Board.from(Json j) {
    final b = Board(
      j['level'],
      j['seed'],
      j['day'],
      decode(j['clues']),
      decode(j['answer']),
    );
    b.values = decode(j['values']);
    b.marks = List<int>.from(j['marks']);
    b.seconds = j['seconds'];
    b.hints = j['hints'];
    b.mistakes = j['mistakes'];
    b.selected = j['selected'];
    b.pencil = j['pencil'];
    b.history.addAll((j['history'] as List).cast<Json>());
    if ([b.clues, b.answer, b.values, b.marks].any((a) => a.length != 81) ||
        b.selected < 0 ||
        b.selected >= 81 ||
        b.level < 0 ||
        b.level > 3) {
      throw const FormatException('Invalid board');
    }
    return b;
  }
  void _remember() {
    history.add({
      'i': selected,
      'v': values.join(),
      'm': [...marks],
    });
    if (history.length > 100) history.removeAt(0);
  }

  bool undo() {
    if (history.isEmpty || won) return false;
    final step = history.removeLast();
    selected = step['i'];
    values = decode(step['v']);
    marks = List<int>.from(step['m']);
    return true;
  }

  bool enter(int digit, {bool hint = false}) {
    final i = selected;
    if (i < 0 || fixed(i) || won || digit < 0 || digit > 9) return false;
    if (pencil && digit > 0 && !hint) {
      if (values[i] != 0) return false;
      _remember();
      marks[i] ^= 1 << digit;
      return true;
    }
    if (values[i] == digit && marks[i] == 0) return false;
    _remember();
    values[i] = digit;
    marks[i] = 0;
    if (hint) {
      hints++;
      pencil = false;
    }
    if (wrong(i)) mistakes++;
    if (digit != 0 && !wrong(i)) {
      for (final p in peers[i]) {
        marks[p] &= ~(1 << digit);
      }
    }
    return true;
  }

  bool hint() {
    if (won) return false;
    if (selected < 0 || values[selected] == answer[selected]) {
      selected = values.indexed.firstWhere((e) => e.$2 != answer[e.$1]).$1;
    }
    return enter(answer[selected], hint: true);
  }
}
