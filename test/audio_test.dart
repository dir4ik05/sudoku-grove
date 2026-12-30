import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/main.dart';
import 'package:sudoku/session.dart';
import 'package:sudoku/glass.dart';

void main() {
  testWidgets(
    'loop follows app lifecycle, respects mute and ignores ordinary moves',
    (t) async {
      const channel = MethodChannel('bykov/game_audio');
      final events = <String?>[];
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (message) async {
        expect(message.method, 'loop');
        events.add(message.arguments as String?);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final session = Session();
      await t.pumpWidget(Grove(session));
      await t.pumpAndSettle();
      const track = 'assets/music/prism.mp3';
      expect(events, [track]);
      session.choosePalette(3);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(events, [track, null, track]);
      session.setPref('music', false);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(events, [track, null, track, null]);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  test('digit contrast in all four board palettes, day and night', () {
    double ratio(Color one, Color two) {
      final a = one.computeLuminance() + .05, b = two.computeLuminance() + .05;
      return a > b ? a / b : b / a;
    }

    for (final dark in [true, false]) {
      for (int i = 0; i < 4; i++) {
        final c = PrismInk(dark, i);
        for (final ink in [c.ink, c.pen]) {
          for (final fill in [c.sheet, c.wash]) {
            expect(ratio(ink, fill), greaterThanOrEqualTo(4.5));
          }
        }
        expect(ratio(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
