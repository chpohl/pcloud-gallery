import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF3F6C8F);

/// The app's one theme; every screen takes its colours and type from here.
abstract final class AppTheme {
  static final light = _theme(Brightness.light);
  static final dark = _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  );
}
