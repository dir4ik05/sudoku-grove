import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:sudoku/session.dart';
import 'package:sudoku/sudoku/game.dart';

class TestAd implements Advertising {
  int ads = 0;
  @override
  Future<bool> interstitial() async {
    ads++;
    return true;
  }

  @override
  Future<bool> rewarded() async => throw StateError('unavailable');
}

class Recorder implements Analytics {
  final events = <Event>[];
  @override
  void send(Event event, [Map<String, Object> fields = const {}]) {
    events.add(event);
  }
}

void main() {
  test('Cap, frequency, opt out and unavailable reward', () async {
    final ad = TestAd(), log = Recorder();
    final service = Monetization(
      ads: ad,
      analytics: log,
      enabled: true,
      cooldown: Duration.zero,
    );
    expect(await service.requestExtraHint(), isFalse);
    expect(log.events, [Event.error]);
    expect(await service.afterWin(1), isFalse);
    expect(await service.afterWin(4), isTrue);
    service.adFree = true;
    expect(await service.afterWin(8), isFalse);
    service.adFree = false;
    expect(await service.afterWin(12), isTrue);
    expect(await service.afterWin(16), isFalse);
    expect(ad.ads, 2);
  });
  test('Future dates and wrong full grid cannot be registered as wins', () {
    final log = Recorder(),
        game = Session(services: log, now: () => DateTime(2026, 1, 1));
    game.prefs.data['haptic'] = false;
    game.setPref('check', false);
    game.startDaily(DateTime(2026, 1, 2));
    expect(game.started, 0);
    final board = Board.daily(DateTime(2026, 1, 1));
    game.play(board);
    final target = board.selected;
    for (int i = 0; i < 81; i++) {
      if (board.fixed(i)) continue;
      game.select(i);
      game.move(digit: target == i ? board.answer[i] % 9 + 1 : board.answer[i]);
    }
    expect(game.results.games, isEmpty);
    game.move(hint: true);
    expect(game.results.games.single['mistakes'], 1);
    expect(log.events, [
      Event.firstLaunch,
      Event.start,
      Event.daily,
      Event.hint,
      Event.finish,
    ]);
  });
}
