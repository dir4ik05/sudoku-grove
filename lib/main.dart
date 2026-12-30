import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:game_core/game_core.dart';

import 'session.dart';
import 'screens.dart';
import 'glass.dart';
import 'brand.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  const analytics = Offline();
  FlutterError.onError = (details) {
    analytics.send(Event.error, {'source': 'flutter'});
    FlutterError.presentError(details);
  };
  try {
    final store = await LocalSave.open('sudoku-v1');
    final data = await store.read();
    final game = Session(store: store, snapshot: data);
    if (data == null) {
      game.prefs.data['en'] = gameLanguages.length == 1
          ? gameLanguages.first == 'en'
          : WidgetsBinding.instance.platformDispatcher.locale.languageCode !=
                'ru';
      game.persist();
    }
    runApp(Grove(game));
  } catch (_) {
    analytics.send(Event.error, {'source': 'load'});
    final game = Session()..saveError = true;
    runApp(Grove(game));
  }
}

class Grove extends StatefulWidget {
  const Grove(this.game, {super.key});
  final Session game;
  @override
  State<Grove> createState() => _GroveState();
}

class _GroveState extends State<Grove> with WidgetsBindingObserver {
  Session get g => widget.game;
  late final Timer timer;
  static const _audio = MethodChannel('bykov/game_audio');
  bool _active = true;
  bool? _playing;

  void _syncMusic() {
    final wanted = _active && g.music;
    if (_playing == wanted) return;
    _playing = wanted;
    unawaited(_setMusic(wanted));
  }

  Future<void> _setMusic(bool play) async {
    try {
      await _audio.invokeMethod<void>(
        'loop',
        play ? 'assets/music/prism.mp3' : null,
      );
    } on MissingPluginException {
      // No audio channel in headless Flutter widget tests.
    } on PlatformException {
      if (mounted && _playing == true && play) g.setPref('music', false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    g.addListener(_syncMusic);
    _syncMusic();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => g.tick());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _syncMusic();
    if (!_active) {
      g.pause(true);
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    g.removeListener(_syncMusic);
    _active = false;
    _syncMusic();
    timer.cancel();
    g.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: g,
    builder: (_, child) {
      final c = PrismInk(
        g.prefs['dark'],
        g.page == Screen.play ? g.palette : 0,
      );
      final language = g.prefs['en'] ? 'en' : 'ru';
      return GameShell(
        title: gameName,
        colors: c,
        font: gameFont,
        language: language,
        languages: gameLanguages,
        home: PopScope(
          canPop: g.page == Screen.home,
          onPopInvokedWithResult: (popped, result) {
            if (!popped) g.back();
          },
          child: Scaffold(
            body: Builder(
              builder: (ctx) => AnimatedContainer(
                decoration: BoxDecoration(gradient: c.ground),
                duration: motion(ctx, 400),
                child: Column(
                  children: [
                    if (g.saveError)
                      SafeArea(
                        bottom: false,
                        child: ColoredBox(
                          color: c.error,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              g.tr(
                                'Сохранение недоступно. Проверьте память устройства.',
                                'Cannot save. Check device storage.',
                              ),
                              style: type(13, c.sheet),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Builder(
                        builder: (context) => AnimatedSwitcher(
                          duration: motion(context, 355),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          reverseDuration: motion(context, 205),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween(
                                begin: const Offset(0, .018),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Pages(g, c, g.page, key: ValueKey(g.page)),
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
    },
  );
}
