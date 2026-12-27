import 'package:material_ui/material_ui.dart';

import 'app_bottom_bar.dart';
import 'l10n/app_localizations.dart';
import 'section_heading.dart';
import 'sub_pages.dart';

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
    this.subPages,
    this.badge,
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

  /// Pages inside this one (Pengaturan > Tema): the top bar shows their title
  /// and a Back arrow, the bottom bar keeps showing this page.
  final SubPages? subPages;

  /// A small tag after the label in the menu ("Baru"); null shows none.
  final AppText? badge;
}

/// The app's frame, after San UI Kit's phone layout: a top bar with the page
/// title, and a bottom bar with the current page, the menu and the account.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.pages,
    required this.account,
    this.startPage,
    this.startSub,
    this.startMenu = false,
    this.startOnAccount = false,
  });

  final List<MenuPage> pages;
  final Widget account;

  /// The [MenuPage.id] to open first; null opens the first page.
  final String? startPage;

  /// The sub-page of [startPage] to open first (see [MenuPage.subPages]).
  final String? startSub;

  /// Opens the menu sheet at start (previews).
  final bool startMenu;
  final bool startOnAccount;

  /// Opens the menu page with this [MenuPage.id] from inside a page, on its
  /// sub-page [sub] when given (else the page itself).
  static void open(BuildContext context, String id, {String? sub}) =>
      context.findAncestorStateOfType<_AppShellState>()?._openId(id, sub: sub);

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

  @override
  void initState() {
    super.initState();
    if (widget.startSub case final sub?) {
      widget.pages[_page].subPages?.show(sub);
    }
    if (widget.startMenu) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openMenu();
      });
    }
  }

  SubPages? get _subPages => widget.pages[_page].subPages;

  /// A page picked in the menu (or [AppShell.open]): it shows from its top,
  /// or on [sub].
  void _openPage(int page, {String? sub}) {
    setState(() {
      _page = page;
      _onAccount = false;
    });
    widget.pages[page].subPages?.show(sub);
  }

  void _openId(String id, {String? sub}) {
    final page = widget.pages.indexWhere((p) => p.id == id);
    if (page >= 0) _openPage(page, sub: sub);
  }

  /// Back to the current page as it was (an open sub-page stays open).
  void _leaveAccount() => setState(() => _onAccount = false);

  /// The current page's bar item: from Akun back to the page as it was; on
  /// the page, from a sub-page back to the page's top.
  void _pageTap() => _onAccount ? _leaveAccount() : _subPages?.show(null);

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
                  SectionHeading(group),
                ListTile(
                  key: ValueKey('menu-${page.id}'),
                  leading: IconTheme.merge(
                    data: const IconThemeData(size: 20),
                    child: page.icon,
                  ),
                  title: Text(page.label(l)),
                  trailing: page.badge == null
                      ? null
                      : _MenuBadge(page.badge!(l)),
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
    // A sub-page opening or closing changes the top bar.
    return ListenableBuilder(
      listenable: Listenable.merge([
        for (final page in widget.pages) page.subPages,
      ]),
      builder: (context, _) => _frame(context),
    );
  }

  Widget _frame(BuildContext context) {
    final l = AppLocalizations.of(context);
    final page = widget.pages[_page];
    final sub = _onAccount ? null : page.subPages?.title;
    return PopScope(
      // Back on the Account page returns to the page it was opened from; on
      // a sub-page, to its menu page.
      canPop: !_onAccount && sub == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onAccount ? _leaveAccount() : page.subPages?.back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: sub == null
              ? null
              : BackButton(
                  key: const ValueKey('sub-page-back'),
                  onPressed: page.subPages?.back,
                ),
          title: Text(
            _onAccount ? l.navAccount : (sub ?? page.title ?? page.label)(l),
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
        bottomNavigationBar: AppBottomBar(
          page: page,
          onAccount: _onAccount,
          onPageTap: _pageTap,
          onMenuTap: _openMenu,
          onAccountTap: () => setState(() => _onAccount = true),
        ),
      ),
    );
  }
}

/// The brand-subtle pill after a new page's name in the menu.
class _MenuBadge extends StatelessWidget {
  const _MenuBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          text,
          style: TextStyle(
            color: colors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
