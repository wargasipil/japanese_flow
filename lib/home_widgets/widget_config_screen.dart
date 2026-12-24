import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../lock/kana_groups_picker.dart';
import '../lock/kana_pool.dart';
import '../mirip/mirip_groups.dart';
import 'home_widget_kind.dart';

/// Which kana one home-screen widget shows: the lock card's tick boxes
/// (Pasangan: tables only), at least one ticked, Hiragana Dasar at first.
/// Opens when a widget is added (launcher or Pengaturan) and from the widget's
/// long-press settings.
class WidgetConfigScreen extends StatefulWidget {
  const WidgetConfigScreen({
    super.key,
    required this.kind,
    required this.onSave,
    this.initialGroups,
    this.saveLabel,
    this.onClose,
  });

  final HomeWidgetKind kind;
  final ValueChanged<Set<KanaGroup>> onSave;

  /// The widget's groups so far; null for a new widget.
  final Set<KanaGroup>? initialGroups;

  /// The solid button's text; "Simpan" by default.
  final String? saveLabel;

  /// Shows a close button that calls this (the launcher's setup screen).
  final VoidCallback? onClose;

  @override
  State<WidgetConfigScreen> createState() => _WidgetConfigScreenState();
}

class _WidgetConfigScreenState extends State<WidgetConfigScreen> {
  late final Set<KanaGroup> _groups = widget.kind.fitGroups(
    widget.initialGroups ?? const [],
  );
  bool _saving = false;

  bool _toggle(KanaGroup group, bool on) {
    if (!on && _groups.length == 1 && _groups.contains(group)) return false;
    setState(() => on ? _groups.add(group) : _groups.remove(group));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final onClose = widget.onClose;
    return Scaffold(
      appBar: AppBar(
        leading: onClose == null
            ? null
            : IconButton(
                onPressed: onClose,
                tooltip: l.closeTooltip,
                icon: const Icon(LucideIcons.x),
              ),
        title: Text(l.widgetConfigTitle(widget.kind.title(l))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.kind.description(l),
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.kind.pairs
                ? l.widgetConfigPairHint
                : widget.kind.scripts
                ? l.widgetConfigScriptsHint
                : l.widgetConfigHint,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: KanaGroupsPicker(
                groups: _groups,
                onToggle: _toggle,
                pairs: widget.kind.pairs,
                scripts: widget.kind.scripts,
                keyPrefix: 'widget-group-',
                poolText: widget.kind.scripts
                    ? (l, groups) => l.widgetMiripPool(
                        groups.fold(
                          0,
                          (n, g) =>
                              n +
                              miripEntries(
                                katakana: g.script == KanaScript.katakana,
                              ).length,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            key: const ValueKey('widget-config-save'),
            onPressed: _saving
                ? null
                : () {
                    setState(() => _saving = true);
                    widget.onSave(Set.of(_groups));
                  },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              // The look-alike widgets draw their pictures first (once per
              // language), which takes a few seconds.
              _saving && widget.kind.scripts
                  ? l.widgetArtPreparing
                  : widget.saveLabel ?? l.widgetSave,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
