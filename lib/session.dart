import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:game_core/game_core.dart';

import 'sudoku/game.dart';
import 'sudoku/bank.dart';

enum Screen { home, levels, play, daily, stats, settings, guide, win }

class Session extends ChangeNotifier {
  Session({
    this.store,
    Json? snapshot,
    this.services = const Offline(),
    this.now = DateTime.now,
  }) {
    prefs = Preferences(snapshot?['preferences']);
    results = Results(snapshot?['won'] ?? []);
    for (final entry in (snapshot?['saved'] as Json? ?? {}).entries) {
      saved[entry.key] = Board.from(entry.value);
    }
    started = snapshot?['started'] ?? 0;
    services.send(snapshot == null ? Event.firstLaunch : Event.returned);
  }
  final LocalSave? store;
  final Analytics services;
  final DateTime Function() now;
  late final Preferences prefs;
  late final Results results;
  final saved = <String, Board>{};
  final clock = ValueNotifier(0);
  late int started;
  Screen page = Screen.home;
  Board? current;
  bool paused = false, saveError = false, record = false, closed = false;
  bool get playing => page == Screen.play && !paused;
  Board? get classic => saved['classic'];
  String tr(String ru, String en) => prefs['en'] ? en : ru;
  String level(int n) => prefs['en']
      ? ['Easy', 'Medium', 'Hard', 'Expert'][n]
      : ['Лёгкая', 'Средняя', 'Сложная', 'Эксперт'][n];
  Json snapshot() => {
    'preferences': prefs.data,
    'won': results.games,
    'started': started,
    'saved': saved.map((k, b) => MapEntry(k, b.toJson())),
  };
  void persist() {
    if (store == null) return;
    store!
        .write(snapshot())
        .then(
          (_) {
            if (saveError && !closed) {
              saveError = false;
              notifyListeners();
            }
          },
          onError: (Object error) {
            services.send(Event.error, {'source': 'storage'});
            if (!closed) {
              saveError = true;
              notifyListeners();
            }
          },
        );
  }

  void update() {
    persist();
    notifyListeners();
  }

  int get palette => switch (prefs.data['palette']) {
    1 => 1,
    2 => 2,
    3 => 3,
    _ => 0,
  };
  void choosePalette(int value) {
    prefs.data['palette'] = value;
    update();
  }

  bool get music => prefs.data['music'] != false;

  void setPref(String name, bool value) {
    prefs.data[name] = value;
    update();
  }

  void go(Screen target) {
    if (page == Screen.play) persist();
    page = target;
    paused = false;
    notifyListeners();
  }

  void back() {
    if (page == Screen.play && current!.day != null) {
      go(Screen.daily);
    } else {
      go(Screen.home);
    }
  }

  void play(Board board) {
    final key = board.day ?? 'classic';
    if (board.day != null && results.done(key)) return;
    if (saved[key] != board) {
      started++;
      saved[key] = board;
      services.send(Event.start, {
        'difficulty': board.level,
        'daily': board.day != null,
      });
      if (board.day != null) services.send(Event.daily);
    }
    current = board;
    clock.value = board.seconds;
    go(Screen.play);
    persist();
  }

  void start(int level) {
    int seed = Random().nextInt(0x7fffffff);
    final size = bank[level].length;
    if (classic?.level == level && seed % size == classic!.seed % size) seed++;
    play(Board.create(level, seed));
  }

  void startDaily(DateTime date) {
    if (localDay(date).isAfter(localDay(now()))) return;
    play(saved[dateKey(date)] ?? Board.daily(date));
  }

  void tick() {
    if (!playing) return;
    clock.value = ++current!.seconds;
    if (clock.value % 5 == 0) persist();
  }

  void pause(bool value) {
    if (page != Screen.play || paused == value) return;
    paused = value;
    update();
  }

  void select(int i) {
    if (!playing) return;
    current!.selected = i;
    prefs.feedback();
    notifyListeners();
  }

  void pencil() {
    if (!playing) return;
    current!.pencil = !current!.pencil;
    prefs.feedback();
    update();
  }

  void move({int? digit, bool undo = false, bool hint = false}) {
    if (!playing) return;
    final b = current!;
    final changed = undo
        ? b.undo()
        : hint
        ? b.hint()
        : b.enter(digit!);
    if (!changed) return;
    prefs.feedback(error: prefs['check'] && b.wrong(b.selected));
    if (hint) services.send(Event.hint, {'difficulty': b.level});
    if (b.won) {
      final previous = results.best(b.level);
      record = previous != null && b.seconds < previous;
      final data = {
        'time': b.seconds,
        'level': b.level,
        'hints': b.hints,
        'mistakes': b.mistakes,
      };
      results.games.add({...data, 'day': b.day, 'date': dateKey(now())});
      saved.remove(b.day ?? 'classic');
      services.send(Event.finish, {...data, 'daily': b.day != null});
      page = Screen.win;
    }
    update();
  }

  @override
  void dispose() {
    closed = true;
    clock.dispose();
    super.dispose();
  }
}
