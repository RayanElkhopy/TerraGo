import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrago/app.dart';
import 'package:terrago/state.dart';

void main() {
  testWidgets('Search by capital, stamp Egypt and open quiz', (t) async {
    t.view.physicalSize = const Size(390, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final countries = await t.runAsync(() async {
      final container = ProviderContainer();
      try {
        return await container.read(countriesProvider.future);
      } finally {
        container.dispose();
      }
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          storage.overrideWithValue(prefs),
          countriesProvider.overrideWith((ref) async => countries!),
          populationProvider.overrideWith((ref) async => {}),
        ],
        child: const TerraGo(),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Rayan');
    await t.tap(find.text('Start exploring'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Cairo');
    await t.pumpAndSettle();
    expect(find.text('Egypt'), findsOneWidget);
    await t.tap(find.byTooltip('Toggle favorite'));
    await t.pumpAndSettle();
    await t.tap(find.text('Egypt'));
    await t.pumpAndSettle();
    await t.tap(find.text('Collect stamp'));
    await t.pumpAndSettle();
    expect(prefs.getStringList('stamps'), ['EG']);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Passport'));
    await t.pumpAndSettle();
    expect(find.text('EGY'), findsOneWidget);
    await t.tap(find.byTooltip('Flag quiz'));
    await t.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(4));
  });
}
