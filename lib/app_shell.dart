import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme.dart';

/// A text of the app, read from the current language.
typedef AppText = String Function(AppLocalizations l);

/// A page of the menu.
class MenuPage {
  const MenuPage({
    required this.id,
    required this.label,
    required this.icon,
    required this.body,
    this.title,
    this.group,
  });

  /// A stable name for [AppShell.open]; never shown.
  final String id;

  final AppText label;

  /// Takes its size and color from the [IconTheme], like [Icon] does.
  final Widget icon;
  final Widget body;

  /// The top bar's title, when it is not the [label].
  final AppText? title;

  /// The menu heading above this page and the pages of the same group next to it.
  final AppText? group;
}

/// The app's frame, after San UI Kit's phone layout: a top bar with the page
/// title, and a bottom bar with the current page, the menu and the account.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.pages,
    required this.account,
    this.startPage,
    this.startOnAccount = false,
  });

  final List<MenuPage> pages;
  final Widget account;

  /// The [MenuPage.id] to open first; null opens the first page.
  final String? startPage;
  final bool startOnAccount;

  /// Opens the menu page with this [MenuPage.id], from inside a page.
  static void open(BuildContext context, String id) =>
      context.findAncestorStateOfType<_AppShellState>()?._openId(id);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _page = switch (widget.pages.indexWhere(
    (p) => p.id == widget.startPage,
  )) {
    -1 => 0,
    final i => i,
  };
  late bool _onAccount = widget.startOnAccount;

  void _openPage(int page) => setState(() {
    _page = page;
    _onAccount = false;
  });

  void _openId(String id) {
    final page = widget.pages.indexWhere((p) => p.id == id);
    if (page >= 0) _openPage(page);
  }

  Future<void> _openMenu() async {
    final page = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            children: [
              for (final (i, page) in widget.pages.indexed) ...[
                if (page.group?.call(l) case final group?
                    when i == 0 || widget.pages[i - 1].group?.call(l) != group)
                  _MenuHeading(group),
                ListTile(
                  leading: IconTheme.merge(
                    data: const IconThemeData(size: 20),
                    child: page.icon,
                  ),
                  title: Text(page.label(l)),
                  iconColor: Theme.of(context).colorScheme.primary,
                  selected: i == _page && !_onAccount,
                  selectedTileColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: () => Navigator.pop(context, i),
                ),
              ],
            ],
          ),
        );
      },
    );
    if (page != null && mounted) _openPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final page = widget.pages[_page];
    return PopScope(
      // Back on the Account page returns to the page it was opened from.
      canPop: !_onAccount,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openPage(_page);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _onAccount ? l.navAccount : (page.title ?? page.label)(l),
          ),
        ),
        // All pages stay alive, so each keeps its scroll position and choices.
        body: IndexedStack(
          index: _onAccount ? widget.pages.length : _page,
          children: [
            for (final page in widget.pages) page.body,
            widget.account,
          ],
        ),
        bottomNavigationBar: _BottomBar(
          page: page,
          onAccount: _onAccount,
          onPageTap: () => _openPage(_page),
          onMenuTap: _openMenu,
          onAccountTap: () => setState(() => _onAccount = true),
        ),
      ),
    );
  }
}

class _MenuHeading extends StatelessWidget {
  const _MenuHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          label.toUpperCase(),
          semanticsLabel: label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.page,
    required this.onAccount,
    required this.onPageTap,
    required this.onMenuTap,
    required this.onAccountTap,
  });

  final MenuPage page;
  final bool onAccount;
  final VoidCallback onPageTap;
  final VoidCallback onMenuTap;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: Border(top: BorderSide(color: colors.outlineVariant)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: _BottomItem(
                    icon: page.icon,
                    label: page.label(l),
                    selected: !onAccount,
                    onTap: onPageTap,
                  ),
                ),
              ),
              IconButton(
                onPressed: onMenuTap,
                tooltip: l.menuTooltip,
                icon: const Icon(LucideIcons.menu, size: 24),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(48),
                  backgroundColor: colors.brandSolid,
                  foregroundColor: colors.onBrandSolid,
                  overlayColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: _BottomItem(
                    icon: const Icon(LucideIcons.user),
                    label: l.navAccount,
                    selected: onAccount,
                    onTap: onAccountTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 96,
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              IconTheme.merge(
                data: IconThemeData(size: 22, color: color),
                child: icon,
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                // The bar has a fixed height, so large text stops growing here.
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  height: 1.33,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
