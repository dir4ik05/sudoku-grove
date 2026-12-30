import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/main.dart';
import 'package:sudoku/session.dart';
import 'package:sudoku/sudoku/game.dart';

void main() {
  testWidgets(
    'a move commits immediately, then fades in unless motion is disabled',
    (t) async {
      final board = Board.create(0, 7);
      final game = Session()..play(board);
      game.prefs.data['haptic'] = false;
      await t.pumpWidget(Grove(game));
      await t.pumpAndSettle();
      double opacityOfDigit() => t
          .widget<Opacity>(
            find.descendant(
              of: find.byKey(ValueKey('tile${board.selected}')),
              matching: find.byType(Opacity),
            ),
          )
          .opacity;
      final value = board.answer[board.selected];
      game.move(digit: value);
      expect(board.values[board.selected], value);
      await t.pump();
      expect(opacityOfDigit(), 0);
      await t.pump(const Duration(milliseconds: 80));
      expect(opacityOfDigit(), inExclusiveRange(0, 1));
      await t.pump(const Duration(milliseconds: 160));
      expect(opacityOfDigit(), 1);
      game.move(undo: true);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await t.pumpAndSettle();
      game.move(digit: value);
      await t.pump();
      expect(opacityOfDigit(), 1);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
