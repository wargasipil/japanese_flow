import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'account_page.dart';
import 'app_shell.dart';
import 'kana_page.dart';
import 'theme.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Japanese Flow',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: AppShell(
        pages: const [
          MenuPage(
            label: 'Home',
            title: 'Japanese Flow',
            icon: Icon(LucideIcons.house),
            body: Center(child: Text('Hello World!')),
          ),
          MenuPage(
            label: 'Hiragana',
            group: 'Kana',
            icon: KanaIcon('あ'),
            body: KanaPage(),
          ),
          MenuPage(
            label: 'Katakana',
            group: 'Kana',
            icon: KanaIcon('ア'),
            body: KanaPage(katakana: true),
          ),
        ],
        account: AccountPage(
          themeMode: _themeMode,
          onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
        ),
      ),
    );
  }
}
