enum Event {
  firstLaunch,
  returned,
  start,
  finish,
  hint,
  daily,
  adShown,
  adSkipped,
  adReward,
  error,
}

abstract interface class Analytics {
  void send(Event event, [Map<String, Object> fields = const {}]);
}

abstract interface class Advertising {
  Future<bool> rewarded();
  Future<bool> interstitial();
}

abstract interface class Purchases {
  Future<bool> restoreAdFree();
  Future<bool> buyAdFree();
}

class Offline implements Advertising, Purchases, Analytics {
  const Offline();
  @override
  void send(Event event, [Map<String, Object> fields = const {}]) {}
  @override
  Future<bool> rewarded() async => false;
  @override
  Future<bool> interstitial() async => false;
  @override
  Future<bool> restoreAdFree() async => false;
  @override
  Future<bool> buyAdFree() async => false;
}

class Monetization {
  Monetization({
    this.ads = const Offline(),
    this.shop = const Offline(),
    this.analytics = const Offline(),
    this.enabled = false,
    this.every = 4,
    this.sessionCap = 2,
    this.cooldown = const Duration(minutes: 10),
  });
  final Advertising ads;
  final Purchases shop;
  final Analytics analytics;
  final bool enabled;
  final int every, sessionCap;
  final Duration cooldown;
  bool adFree = false, _busy = false;
  int _shown = 0;
  DateTime? _last;
  Future<bool> afterWin(int wins) async =>
      every > 0 && wins > 0 && wins % every == 0 && await _show(false);
  Future<bool> requestExtraHint() => _show(true);
  Future<bool> _show(bool reward) async {
    if (!enabled ||
        adFree ||
        _busy ||
        _shown >= sessionCap ||
        (_last != null && DateTime.now().difference(_last!) < cooldown)) {
      return false;
    }
    _busy = true;
    try {
      final success = await (reward ? ads.rewarded() : ads.interstitial());
      if (success) {
        _last = DateTime.now();
        _shown++;
        analytics.send(Event.adShown);
        if (reward) analytics.send(Event.adReward);
      } else {
        analytics.send(Event.adSkipped);
      }
      return success;
    } catch (_) {
      analytics.send(Event.error, {'source': 'ads'});
      return false;
    } finally {
      _busy = false;
    }
  }
}
