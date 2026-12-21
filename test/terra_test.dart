import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrago/state.dart';
import 'package:terrago/app.dart';
import 'package:terrago/models/country.dart';

void main() {
  test('Population uses ISO3', () {
    final p = Population.fromJson({'countryiso3code': 'EGY', 'value': 100});
    expect(p.iso, 'EGY');
    expect(p.count, 100);
  });
  testWidgets('Welcome validates names on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storage.overrideWithValue(prefs)],
        child: const TerraGo(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start exploring'));
    await tester.pumpAndSettle();
    expect(find.text('Enter at least 2 characters'), findsOneWidget);
  });
  test('Stamps survive a new provider container', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer create() =>
        ProviderContainer(overrides: [storage.overrideWithValue(prefs)]);
    final first = create();
    first.read(profile.notifier).toggle('EG', stamp: true);
    first.dispose();
    final second = create();
    expect(second.read(profile).stamps, contains('EG'));
    second.dispose();
  });
}
