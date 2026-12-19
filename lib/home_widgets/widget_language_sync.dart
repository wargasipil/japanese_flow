import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../lock/kana_words.dart';
import 'home_widget_channel.dart';
import 'widget_files.dart';

/// Keeps the home-screen widgets in the app's language: their files carry
/// texts and meanings, so files made in another language are written again
/// (also after the phone's language changed while the app was closed) and
/// those widgets redrawn. Sits around the app's home, which is always built.
class WidgetLanguageSync extends StatefulWidget {
  const WidgetLanguageSync({super.key, required this.child});

  final Widget child;

  @override
  State<WidgetLanguageSync> createState() => _WidgetLanguageSyncState();
}

class _WidgetLanguageSyncState extends State<WidgetLanguageSync> {
  String? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = AppLocalizations.of(context).localeName;
    if (homeWidgetsAvailable && locale != _locale) {
      _locale = locale;
      _sync();
    }
  }

  Future<void> _sync() async {
    final l = AppLocalizations.of(context);
    final bundle = DefaultAssetBundle.of(context);
    final folder = await HomeWidgetChannel.instance.folder();
    if (folder == null) return;
    final files = WidgetFiles(folder);
    final stale = [
      for (final w in files.list())
        if (w.lang != l.localeName) w,
    ];
    if (stale.isEmpty) return;
    final words = await KanaWords.load(bundle);
    for (final w in stale) {
      files.write(w.id, kind: w.kind, groups: w.groups, l: l, words: words);
    }
    await HomeWidgetChannel.instance.refresh([for (final w in stale) w.id]);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
