import 'package:material_ui/material_ui.dart';

import '../auth/field_role.dart';
import '../config/company_config.dart';

/// Builds the theme from the company config (AXILR-99). No company colour
/// is hard-coded: without a configured colour the default scheme is used.
abstract final class AppTheme {
  static ThemeData fallback() => ThemeData(useMaterial3: true);

  /// The company theme, tinted for the active [role] when the company
  /// configured a colour for it.
  static ThemeData forCompany(
    CompanyConfig config, {
    FieldRole? role,
    Brightness brightness = Brightness.light,
  }) {
    final seed = config.seedFor(role);
    if (seed == null) {
      return ThemeData(useMaterial3: true, brightness: brightness);
    }
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        secondary: config.secondary,
      ),
    );
  }
}
