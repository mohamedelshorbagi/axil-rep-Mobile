import 'package:material_ui/material_ui.dart';

import '../auth/field_role.dart';
import '../config/company_config.dart';
import 'field_palette.dart';

/// The field app theme: the MedicalTech V1 prototype's phone look (AXILR-167)
/// in the company's colours from the config (AXILR-99). No company colour
/// is hard-coded: without one the prototype's default set is used.
abstract final class AppTheme {
  static ThemeData fallback() => build(FieldPalette.build());

  /// The company theme, tinted for the active [role] when the company
  /// configured a colour for it.
  static ThemeData forCompany(
    CompanyConfig config, {
    FieldRole? role,
    Brightness brightness = Brightness.light,
  }) => build(
    FieldPalette.build(
      brand: config.seedFor(role),
      accent: config.secondary,
      brightness: brightness,
    ),
    brightness: brightness,
  );

  /// Radii used across the app.
  static const cardRadius = 24.0;
  static const buttonRadius = 16.0;
  static const fieldRadius = 14.0;

  static ThemeData build(
    FieldPalette p, {
    Brightness brightness = Brightness.light,
  }) {
    final scheme =
        ColorScheme.fromSeed(seedColor: p.pri, brightness: brightness).copyWith(
          primary: p.txt,
          onPrimary: brightness == Brightness.light ? Colors.white : p.on,
          primaryContainer: p.soft,
          onPrimaryContainer: p.txt,
          secondary: p.pri,
          onSecondary: p.on,
          secondaryContainer: p.soft,
          onSecondaryContainer: p.txt,
          surface: p.surf,
          onSurface: p.ink,
          onSurfaceVariant: p.ink6,
          surfaceContainerLowest: p.surf,
          surfaceContainerLow: p.surf,
          surfaceContainer: p.surf,
          surfaceContainerHigh: p.surf2,
          surfaceContainerHighest: p.neutralBg,
          outline: p.line3,
          outlineVariant: p.line,
          error: p.red,
          onError: Colors.white,
          errorContainer: p.redBg,
          onErrorContainer: p.red,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    );
    const buttonText = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(fieldRadius),
      borderSide: BorderSide(color: p.line3),
    );
    return base.copyWith(
      extensions: [p],
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      dividerColor: p.line2,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -.8,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -.4,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: text.titleSmall?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodySmall: text.bodySmall?.copyWith(fontSize: 12, color: p.ink6),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -.4,
          color: p.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surf,
        surfaceTintColor: Colors.transparent,
        elevation: 1.5,
        shadowColor: const Color(0x330F172A),
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.txt,
        subtitleTextStyle: TextStyle(fontSize: 12.5, color: p.ink6),
        titleTextStyle: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: p.ink,
        ),
        minVerticalPadding: 10,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.pri,
          foregroundColor: p.on,
          disabledBackgroundColor: p.line,
          disabledForegroundColor: p.ink4,
          minimumSize: const Size(64, 48),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: p.surf,
          foregroundColor: p.ink,
          minimumSize: const Size(64, 48),
          side: BorderSide.none,
          elevation: .5,
          shadowColor: const Color(0x260F172A),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.surf,
          foregroundColor: p.ink,
          minimumSize: const Size(64, 48),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.txt,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.ink7),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surf,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.pri, width: 2),
        ),
        labelStyle: TextStyle(color: p.ink7),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surf,
        selectedColor: p.pri,
        secondarySelectedColor: p.pri,
        side: BorderSide(color: p.line),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(fontSize: 13, color: p.ink),
        secondaryLabelStyle: TextStyle(fontSize: 13, color: p.on),
        checkmarkColor: p.on,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: p.line,
          selectedBackgroundColor: p.surf,
          selectedForegroundColor: p.txt,
          foregroundColor: p.ink6,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.pri : p.line3,
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.pri : null,
        ),
        checkColor: WidgetStatePropertyAll(p.on),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.pri,
        linearTrackColor: p.line2,
        circularTrackColor: p.line2,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.hero1,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: p.pri,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surf,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surf,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.pri,
        foregroundColor: p.on,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.acc,
        textColor: const Color(0xFF0B1022),
      ),
    );
  }
}
