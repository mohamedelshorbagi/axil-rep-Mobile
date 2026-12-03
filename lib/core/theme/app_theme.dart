import 'package:material_ui/material_ui.dart';

/// Theme entry point. No company colour is hard-coded: the per-company
/// palette is applied from the BE config in AXILR-99.
abstract final class AppTheme {
  static ThemeData fallback() => ThemeData(useMaterial3: true);
}
