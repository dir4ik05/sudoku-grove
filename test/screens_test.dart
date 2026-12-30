import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/main.dart';
import 'package:sudoku/glyphs.dart';
import 'package:sudoku/session.dart';
import 'package:sudoku/sudoku/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('CAPTURE');
  setUpAll(() async {
    for (final name in ['Lora', 'Manrope', 'MaterialIcons']) {
      final path = name == 'MaterialIcons'
          ? 'fonts/MaterialIcons-Regular.otf'
          : 'assets/fonts/${name.toLowerCase()}.ttf';
      await (FontLoader(name)..addFont(rootBundle.load(path))).load();
    }
  });
  for (final size in [
    const Size(360, 640),
    const Size(320, 568),
    const Size(361, 640),
    const Size(412, 890),
    const Size(800, 1024),
  ]) {
    testWidgets('all screens ${size.width}', (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final originalShadows = debugDisableShadows;
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = originalShadows);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      final insets = size.width == 361 || size.width == 320;
      if (insets) {
        t.view.padding = const FakeViewPadding(top: 24, bottom: 48);
        addTearDown(t.view.resetPadding);
      }
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final g = Session(now: () => DateTime(2026, 12, 30));
      g.prefs.data['haptic'] = false;
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: Grove(g)));
      Future<void> shot(String name) async {
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final review =
            name.startsWith('resume') ||
            name.startsWith('palette') ||
            name == '01-home' && size.width != 360;
        if (!capture || (!review && size.width != 360)) return;
        await t.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: review ? 1.5 : 3);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File(
            review
                ? 'build/review/$name-${size.width.toInt()}.png'
                : 'release/screens/$name.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> tap(Finder finder) async {
        await t.ensureVisible(finder.first);
        await t.pumpAndSettle();
        await t.tap(finder.first);
        await t.pumpAndSettle();
      }

      Future<void> text(String label) => tap(find.text(label));
      Future<void> back() => tap(find.byKey(const ValueKey(Glyph.arrow)));
      await shot('01-home');
      await tap(find.byKey(const ValueKey('music')));
      expect(g.music, isFalse);
      await tap(find.byKey(const ValueKey('music')));
      expect(g.music, isTrue);
      await tap(find.byKey(const ValueKey('theme')));
      expect(g.prefs['dark'], isTrue);
      await shot('10-moon');
      await tap(find.byKey(const ValueKey('theme')));
      expect(g.prefs['dark'], isFalse);
      await tap(find.byKey(const ValueKey('guide')));
      await shot('08-guide');
      await back();
      await text('Новая игра');
      await shot('02-levels');
      await text('Лёгкая');
      expect(g.playing, isTrue);
      final lastKey = find.byKey(const ValueKey('digit9'));
      expect(
        t.getBottomRight(lastKey).dy,
        lessThanOrEqualTo(size.height - (insets ? 48 : 0)),
      );
      expect(t.getSize(lastKey).height, greaterThanOrEqualTo(48));
      final b = g.current!, i = g.current!.selected;
      await tap(find.byKey(const ValueKey('boardTheme')));
      expect(g.paused, isTrue);
      if (size.width == 360) await shot('palette-chooser');
      await tap(find.byKey(const ValueKey('palette1')));
      expect(g.palette, 1);
      expect(g.playing, isTrue);
      expect(g.current, same(b));
      if (size.width == 360) await shot('palette-mint');
      await text('Заметки');
      expect(b.pencil, isTrue);
      await tap(find.byKey(const ValueKey('digit2')));
      expect(b.marks[i], 4);
      await text('Отмена');
      expect(b.marks[i], 0);
      await text('Заметки');
      await tap(find.byKey(ValueKey('digit${b.answer[i]}')));
      expect(b.values[i], b.answer[i]);
      await text('Стереть');
      expect(b.values[i], 0);
      await text('Подсказка');
      expect(b.hints, 1);
      await tap(find.byKey(const ValueKey(Glyph.pause)));
      expect(g.paused, isTrue);
      await text('Продолжить');
      expect(g.playing, isTrue);
      await back();
      await shot('resume');
      expect(
        t.getBottomRight(find.byKey(const ValueKey('guide'))).dy,
        lessThanOrEqualTo(size.height - (insets ? 48 : 0)),
      );
      await text('Продолжить');
      expect(g.current, same(b));
      await back();
      await text('Новая игра');
      await text('Сложная');
      await text('Отмена');
      expect(g.classic, same(b));
      await back();
      await text('Задача дня');
      await shot('04-daily');
      await text('Играть сегодня');
      expect(g.current!.day, '2026-12-30');
      await back();
      await back();
      await tap(find.byKey(const ValueKey('settings')));
      await shot('06-settings');
      await text('Фоновая музыка');
      expect(g.music, isFalse);
      await tap(find.byKey(const ValueKey('boardSettings')));
      await tap(find.byKey(const ValueKey('palette2')));
      final restored = Session(snapshot: g.snapshot());
      expect(restored.palette, 2);
      expect(restored.music, isFalse);
      restored.dispose();
      await text('Проверять ошибки');
      expect(g.prefs['check'], isFalse);
      await text('Проверять ошибки');
      await text('Язык');
      expect(find.text('Settings'), findsOneWidget);
      await text('Language');
      await text('Тёмная тема');
      expect(g.prefs['dark'], isTrue);
      await back();
      g.play(Board.create(1, 933));
      final a = g.current!;
      for (int j = 0; j < 3; j++) {
        final cell = a.values.indexOf(0);
        g.select(cell);
        g.move(digit: a.answer[cell]);
      }
      g.select(a.values.indexOf(0));
      g.pencil();
      g.move(digit: 2);
      g.move(digit: 6);
      g.pencil();
      await t.pump(const Duration(seconds: 21));
      await shot('09-night');
      g.choosePalette(0);
      g.setPref('dark', false);
      await shot('03-play');
      for (int j = 0; j < 81; j++) {
        if (a.values[j] != 0) continue;
        await t.pump(const Duration(seconds: 3));
        g.select(j);
        g.move(digit: a.answer[j]);
      }
      await shot('07-win');
      expect(g.page, Screen.win);
      await text('В меню');
      await text('Статистика');
      await shot('05-stats');
      await back();
      expect(g.page, Screen.home);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
