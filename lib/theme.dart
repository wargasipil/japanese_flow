import 'package:material_ui/material_ui.dart';

// Colors copied from San UI Kit (src/theme/colors.ts), which is the source of
// truth. Change them there first.

/// Kit colors that have no slot of their own in [ColorScheme].
extension KitColors on ColorScheme {
  /// The fill of the main action, with [onBrandSolid] on it. In dark mode it is
  /// darker than [primary], which is the brand color for text and icons.
  Color get brandSolid => brightness == Brightness.dark
      ? const Color(0xFF5F60EF)
      : const Color(0xFF4F46E5);

  Color get onBrandSolid => Colors.white;
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF4F46E5), // brand.fg
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFE0E7FF), // brand.subtle
  onPrimaryContainer: Color(0xFF4F46E5),
  secondary: Color(0xFF4F46E5),
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFE0E7FF),
  onSecondaryContainer: Color(0xFF4F46E5),
  error: Color(0xFFB91C1C),
  onError: Colors.white,
  surface: Colors.white,
  onSurface: Color(0xFF18181B), // ink
  onSurfaceVariant: Color(0xFF52525B), // ink.muted
  outline: Color(0xFFE4E4E7), // border
  outlineVariant: Color(0xFFE4E4E7),
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF818CF8), // brand.fg
  onPrimary: Color(0xFF1E1B4B),
  primaryContainer: Color(0xFF1E1B4B), // brand.subtle
  onPrimaryContainer: Color(0xFF818CF8),
  secondary: Color(0xFF818CF8),
  onSecondary: Color(0xFF1E1B4B),
  secondaryContainer: Color(0xFF1E1B4B),
  onSecondaryContainer: Color(0xFF818CF8),
  error: Color(0xFFF87171),
  onError: Color(0xFF18181B),
  surface: Color(0xFF18181B),
  onSurface: Color(0xFFFAFAFA), // ink
  onSurfaceVariant: Color(0xFFA1A1AA), // ink.muted
  outline: Color(0xFF27272A), // border
  outlineVariant: Color(0xFF27272A),
);

final lightTheme = _theme(_light, page: const Color(0xFFFAFAFA));
final darkTheme = _theme(_dark, page: const Color(0xFF09090B));

ThemeData _theme(ColorScheme colors, {required Color page}) {
  final border = BorderSide(color: colors.outlineVariant);
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: page,
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: colors.onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      shape: Border(bottom: border),
    ),
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: border,
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        selectedBackgroundColor: colors.secondaryContainer,
        selectedForegroundColor: colors.onSecondaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.brandSolid,
        foregroundColor: colors.onBrandSolid,
      ),
    ),
  );
}

/// The lock-screen cards' own colors. They are wallpapers, so they keep one
/// look in light and dark mode: brand indigo #1e1b4b (the app icon's ground),
/// pure black for OLED, and the kit's indigo scale for text.
abstract final class LockColors {
  static const indigo = Color(0xFF1E1B4B); // brand.subtle (dark), app icon
  static const black = Color(0xFF000000);
  static const posterTop = Color(0xFF312E81); // indigo.900
  static const posterBottom = Color(0xFF09090B); // page (dark)
  static const kana = Colors.white;
  static const soft = Color(0xFFA5B4FC); // indigo.300
  static const accent = Color(0xFF818CF8); // indigo.400, brand.fg (dark)
  static const strokeInk = Color(0xFFE0E7FF); // indigo.100
  static const numberFill = Color(0xFF4F46E5); // brand.solid
  static const divider = Color(0xFF27272A); // border (dark)
  static const label = Color(0xFF71717A); // zinc.500
  static const romaji = Color(0xFFA1A1AA); // ink.muted (dark)
  static const markFill = Color(0x1FFFFFFF);
  static const faint = Color(0x14FFFFFF);
  static const line = Color(0x33FFFFFF);
}
