import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../lock/kana_pool.dart';
import '../lock/kana_words.dart';
import 'home_widget_channel.dart';
import 'home_widget_kind.dart';
import 'mirip_widget_art.dart';
import 'widget_config_screen.dart';
import 'widget_files.dart';
import 'widget_manual_sheet.dart';
import 'widget_row.dart';

/// Pengaturan > Widget di beranda (Android): the four home-screen widgets with how many are
/// placed, and "Tambah ke beranda" (pick the kana, then ask the launcher to
/// pin it).
class WidgetsCard extends StatefulWidget {
  const WidgetsCard({super.key, this.showTitle = true});

  /// False on Pengaturan's own Widget page, whose top bar has the title.
  final bool showTitle;

  @override
  State<WidgetsCard> createState() => _WidgetsCardState();
}

class _WidgetsCardState extends State<WidgetsCard> {
  Map<HomeWidgetKind, int> _counts = const {};
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the pin dialog or the home screen: count again.
    _lifecycle = AppLifecycleListener(onResume: _loadCounts);
    _loadCounts();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _loadCounts() async {
    final counts = await HomeWidgetChannel.instance.counts();
    if (mounted) setState(() => _counts = counts);
  }

  Future<void> _add(HomeWidgetKind kind) async {
    final l = AppLocalizations.of(context);
    final bundle = DefaultAssetBundle.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final groups = await Navigator.of(context).push<Set<KanaGroup>>(
      MaterialPageRoute(
        builder: (context) => WidgetConfigScreen(
          kind: kind,
          saveLabel: l.widgetAdd,
          onSave: (groups) => Navigator.pop(context, groups),
        ),
      ),
    );
    if (groups == null || !mounted) return;
    final folder = await HomeWidgetChannel.instance.folder();
    if (!mounted) return;
    String? pending;
    if (folder != null) {
      // The look-alike widgets need their pictures before they draw.
      if (kind.scripts) await MiripWidgetArt.ensureFor(context, folder);
      final words = await KanaWords.load(bundle);
      pending = WidgetFiles(folder)
          .writePending(kind: kind, groups: groups, l: l, words: words);
    }
    final pinned =
        pending != null && await HomeWidgetChannel.instance.pin(kind, pending);
    if (!mounted) return;
    if (pinned) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.widgetPinAsked)));
    } else {
      if (pending != null) File(pending).deleteSync();
      await showWidgetManualSheet(context, kind);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('widgets-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showTitle) ...[
              Text(
                l.widgetsTitle,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              l.widgetsSubtitle,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 4),
            for (final (i, kind) in HomeWidgetKind.values.indexed) ...[
              if (i > 0) Divider(height: 1, color: colors.outlineVariant),
              WidgetRow(
                kind: kind,
                installed: _counts[kind] ?? 0,
                onAdd: () => _add(kind),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
