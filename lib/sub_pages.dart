import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';

/// The pages inside one menu page (Pengaturan > Tema ...). The shell's top
/// bar shows the open one's [title] with a Back arrow, and Back (arrow or
/// system) calls [back]; the bottom bar keeps showing the menu page.
abstract interface class SubPages implements Listenable {
  /// The open sub-page's title; null while the menu page itself shows.
  AppText? get title;

  /// Opens the sub-page with this id; null (or an unknown id) shows the menu
  /// page itself.
  void show(String? id);

  /// Back from a sub-page to the menu page.
  void back();
}
