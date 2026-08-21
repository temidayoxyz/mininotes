import 'package:flutter/material.dart';

/// Terminal palette + typography for mininotes.
abstract final class T {
  static const bg = Color(0xFF0A0E12);
  static const panel = Color(0xFF10161C);
  static const panelAlt = Color(0xFF151C24);
  static const border = Color(0xFF202B35);
  static const fg = Color(0xFFC9D6DF);
  static const dim = Color(0xFF5F7080);
  static const faint = Color(0xFF3B4854);
  static const accent = Color(0xFF3DF08A);
  static const accentDim = Color(0xFF23A05C);
  static const amber = Color(0xFFF0C36D);
  static const red = Color(0xFFFF6157);

  static const mono = 'JetBrainsMono';

  static TextStyle ts(
    double size, {
    Color color = fg,
    FontWeight weight = FontWeight.w400,
    bool italic = false,
    double? height,
  }) => TextStyle(
        fontFamily: mono,
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        height: height,
      );

  static ThemeData theme() {
    final scheme = ColorScheme.dark(
      primary: accent,
      secondary: accent,
      surface: panel,
      error: red,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: mono,
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.25),
        selectionHandleColor: accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: panelAlt,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: const BorderSide(color: border),
        ),
        contentTextStyle: ts(13, color: fg),
        actionTextColor: accent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: panel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: const BorderSide(color: border),
        ),
        titleTextStyle: ts(15, color: fg, weight: FontWeight.w700),
        contentTextStyle: ts(13, color: dim, height: 1.5),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panelAlt,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: const BorderSide(color: border),
        ),
        textStyle: ts(14, color: fg),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
