import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A page of the menu.
class MenuPage {
  const MenuPage({
    required this.label,
    required this.icon,
    required this.body,
    this.title,
  });

  final String label;
  final IconData icon;
  final Widget body;

  /// The top bar's title, when it is not the [label].
  final String? title;
}

/// The app's frame, after San UI Kit's phone layout: a top bar with the page
/// title, and a bottom bar with the current page, the menu and the account.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.pages, required this.account});

  final List<MenuPage> pages;
  final Widget account;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _page = 0;
  bool _onAccount = false;

  void _openPage(int page) => setState(() {
    _page = page;
    _onAccount = false;
  });

  Future<void> _openMenu() async {
    final page = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          children: [
            for (final (i, page) in widget.pages.indexed)
              ListTile(
                leading: Icon(page.icon, size: 20),
                title: Text(page.label),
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
        ),
      ),
    );
    if (page != null && mounted) _openPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.pages[_page];
    return PopScope(
      // Back on the Account page returns to the page it was opened from.
      canPop: !_onAccount,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openPage(_page);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_onAccount ? 'Account' : page.title ?? page.label),
        ),
        body: _onAccount ? widget.account : page.body,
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
                    label: page.label,
                    selected: !onAccount,
                    onTap: onPageTap,
                  ),
                ),
              ),
              IconButton(
                onPressed: onMenuTap,
                tooltip: 'Menu',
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
                    icon: LucideIcons.user,
                    label: 'Account',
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

  final IconData icon;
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
              Icon(icon, size: 22, color: color),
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
