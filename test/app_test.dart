import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Indonesian first, English only when the phone prefers it', () {
    expect(resolveLocale(null), const Locale('id'));
    expect(resolveLocale(const [Locale('ja')]), const Locale('id'));
    expect(resolveLocale(const [Locale('en', 'US')]), const Locale('en'));
    expect(
      resolveLocale(const [Locale('id'), Locale('en')]),
      const Locale('id'),
    );
    expect(
      resolveLocale(const [Locale('ja'), Locale('en')]),
      const Locale('en'),
    );
  });

  testWidgets('home speaks the chosen language and remembers it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language': 'id'});
    final settings = await AppSettings.load();
    await tester.pumpWidget(MainApp(settings: settings));
    await tester.pumpAndSettle();
    expect(find.text('Mulai dari Hiragana'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);

    settings.language = AppLanguage.en;
    await tester.pumpAndSettle();
    expect(find.text('Start with Hiragana'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'en');
  });

  testWidgets('Start with Hiragana opens the Hiragana page', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await tester.pumpWidget(MainApp(settings: await AppSettings.load()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start with Hiragana'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Hiragana'), findsOneWidget);
  });
}
