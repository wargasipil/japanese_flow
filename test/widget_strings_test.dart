import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The widgets' Android string resources (picker names, descriptions, and
/// the texts before a widget has its file) are copies of ARB texts. The ARB
/// files are the source: this keeps the copies equal.
void main() {
  Map<String, String> androidStrings(String folder) {
    final xml = File('android/app/src/main/res/$folder/strings.xml')
        .readAsStringSync();
    return {
      for (final m in RegExp(
        r'<string name="(widget_\w+)">([^<]*)</string>',
      ).allMatches(xml))
        m.group(1)!: m.group(2)!,
    };
  }

  /// `widget_quiz_wrong` -> `widgetQuizWrong`; the script names are the
  /// app's own.
  String arbKey(String name) => switch (name) {
    'widget_hiragana' => 'navHiragana',
    'widget_katakana' => 'navKatakana',
    _ => name.replaceAllMapped(
      RegExp(r'_(\w)'),
      (m) => m.group(1)!.toUpperCase(),
    ),
  };

  for (final (lang, folder) in [('id', 'values'), ('en', 'values-en')]) {
    test('Android widget texts match app_$lang.arb', () {
      final arb = jsonDecode(
        File('lib/l10n/app_$lang.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final strings = androidStrings(folder);
      expect(strings, hasLength(31));
      for (final MapEntry(:key, :value) in strings.entries) {
        expect(value, arb[arbKey(key)], reason: key);
      }
    });
  }
}
