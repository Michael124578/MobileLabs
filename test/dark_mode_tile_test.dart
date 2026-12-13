import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab_work/state/theme_controller.dart';
import 'package:lab_work/widgets/dark_mode_tile.dart';

void main() {
  testWidgets('Dark mode switch toggles the theme', (tester) async {
    final controller = ThemeController();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(body: DarkModeTile()),
        ),
      ),
    );

    expect(find.text('Dark mode'), findsOneWidget);
    final initialTile = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(initialTile.value, isFalse);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.dark);
    final updatedTile = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(updatedTile.value, isTrue);
  });

  testWidgets('Dark mode switch tapped twice returns to light mode', (
    tester,
  ) async {
    final controller = ThemeController();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(body: DarkModeTile()),
        ),
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.light);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isFalse);
  });
}
