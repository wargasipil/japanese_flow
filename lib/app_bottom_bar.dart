import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';

/// The shell's bottom bar: exactly three items, the current page | the menu |
/// the account.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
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
