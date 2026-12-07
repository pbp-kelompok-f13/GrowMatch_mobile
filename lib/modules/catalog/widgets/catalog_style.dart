import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Colors used by the catalog screens that the global theme does not define.
class CatalogColors {
  CatalogColors._();

  static const Color hero = Color(0xFFF3EEDC);
  static const Color card = Color(0xFFFFFEF8);
  static const Color panel = Color(0xFFEDF3E8);
  static const Color careDark = Color(0xFF073F29);
  static const Color lime = Color(0xFFC9E265);
  static const Color muted = Color(0xFF6B7D72);
  static const Color divider = Color(0xFFE1E5DD);
  static const Color inputBorder = Color(0xFFCFD8CE);
  static const Color pinkShadow = Color(0x40FF0E86);
}

/// Text styles for the catalog: DM Serif Display headings, DM Sans body.
class CatalogText {
  CatalogText._();

  static TextStyle display(
    double size, {
    Color color = GrowMatchColors.ink,
    bool italic = false,
  }) {
    return TextStyle(
      fontFamily: GrowMatchTheme.headingFont,
      fontSize: size,
      height: 1.05,
      letterSpacing: -0.5,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    );
  }

  static TextStyle body(
    double size, {
    Color color = CatalogColors.muted,
    FontWeight weight = FontWeight.w400,
    double height = 1.5,
  }) {
    return TextStyle(
      fontFamily: GrowMatchTheme.bodyFont,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
    );
  }
}
