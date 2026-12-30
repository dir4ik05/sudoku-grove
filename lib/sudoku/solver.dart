import 'dart:math';

final units = [
  for (int u = 0; u < 27; u++)
    [
      for (int i = 0; i < 9; i++)
        u < 9
            ? u * 9 + i
            : u < 18
            ? i * 9 + u - 9
            : (u - 18) ~/ 3 * 27 + u % 3 * 3 + i ~/ 3 * 9 + i % 3,
    ],
];
int box(int i) => i ~/ 27 * 3 + i % 9 ~/ 3;
final peers = List.generate(
  81,
  (i) => ({
    ...units[i ~/ 9],
    ...units[i % 9 + 9],
    ...units[18 + box(i)],
  }..remove(i)).toList(),
);
bool single(int mask) => mask != 0 && (mask & (mask - 1)) == 0;
int count(int mask) {
  int n = 0;
  while (mask != 0) {
    mask &= mask - 1;
    n++;
  }
  return n;
}

List<int> decode(String line) => line.split('').map(int.parse).toList();

// MRV search, with a strict cutoff after the second solution.
List<String> solutions(String line, {int limit = 2, Random? rng}) {
  final grid = decode(line), used = List.filled(27, 0), found = <String>[];
  int taken(int i) => used[i ~/ 9] | used[i % 9 + 9] | used[18 + box(i)];
  void toggle(int i, int mask) {
    used[i ~/ 9] ^= mask;
    used[i % 9 + 9] ^= mask;
    used[18 + box(i)] ^= mask;
  }

  for (int i = 0; i < 81; i++) {
    if (grid[i] == 0) continue;
    final bit = 1 << grid[i];
    if ((taken(i) & bit) != 0) return found;
    toggle(i, bit);
  }
  void search() {
    int index = -1, best = 10, mask = 0;
    for (int i = 0; i < 81; i++) {
      if (grid[i] != 0) continue;
      final options = 0x3fe & ~taken(i), n = count(options);
      if (n == 0) return;
      if (n < best) {
        index = i;
        best = n;
        mask = options;
        if (n == 1) break;
      }
    }
    if (index < 0) {
      found.add(grid.join());
      return;
    }
    final digits = [
      for (int d = 1; d <= 9; d++)
        if (mask & (1 << d) != 0) d,
    ];
    if (rng != null) digits.shuffle(rng);
    for (final d in digits) {
      grid[index] = d;
      toggle(index, 1 << d);
      search();
      toggle(index, 1 << d);
      grid[index] = 0;
      if (found.length >= limit) break;
    }
  }

  search();
  return found;
}

// Grades reflect the strongest rule needed by this solver, in priority order.
// Only run on validated, unique puzzles.
int grade(String line) {
  final grid = decode(line), candidates = List.filled(81, 0x3fe);
  void place(int i, int d) {
    grid[i] = d;
    candidates[i] = 0;
    for (final p in peers[i]) {
      candidates[p] &= ~(1 << d);
    }
  }

  for (int i = 0; i < 81; i++) {
    if (grid[i] != 0) place(i, grid[i]);
  }
  int level = 0;
  next:
  while (grid.contains(0)) {
    for (int i = 0; i < 81; i++) {
      if (single(candidates[i])) {
        place(i, candidates[i].bitLength - 1);
        continue next;
      }
    }
    level = max(level, 1);
    for (final unit in units) {
      int seen = 0, twice = 0;
      for (final i in unit) {
        twice |= seen & candidates[i];
        seen |= candidates[i];
      }
      int hidden = seen & ~twice;
      if (hidden != 0) {
        int bit = hidden & -hidden;
        place(
          unit.firstWhere((i) => candidates[i] & bit != 0),
          bit.bitLength - 1,
        );
        continue next;
      }
    }
    level = 2;
    for (final unit in units) {
      for (int digit = 2; digit <= 512; digit <<= 1) {
        final cells = unit.where((i) => candidates[i] & digit != 0).toList();
        if (cells.length < 2) continue;
        // Pointing and claiming: all candidates in the intersection of two units.
        final first = cells.first;
        for (final v in [
          units[first ~/ 9],
          units[9 + first % 9],
          units[18 + box(first)],
        ]) {
          if (v == unit || !cells.every(v.contains)) continue;
          bool changed = false;
          for (final i in v) {
            if (!unit.contains(i) && candidates[i] & digit != 0) {
              candidates[i] &= ~digit;
              changed = true;
            }
          }
          if (changed) continue next;
        }
      }
      for (final i in unit) {
        final pair = candidates[i];
        if (count(pair) != 2 ||
            !unit.any((j) => j != i && candidates[j] == pair)) {
          continue;
        }
        bool changed = false;
        for (final j in unit) {
          if (candidates[j] != pair && candidates[j] & pair != 0) {
            candidates[j] &= ~pair;
            changed = true;
          }
        }
        if (changed) continue next;
      }
    }
    return 3;
  }
  return level;
}
