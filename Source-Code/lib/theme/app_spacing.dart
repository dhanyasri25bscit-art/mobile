import 'package:material_ui/material_ui.dart';

/// Shared spacing scale for consistent rhythm and touch comfort across Antora.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Minimum interactive target size for accessibility compliance.
  static const double minTouchTarget = 48;

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(xl, lg, xl, xxl);
  static const EdgeInsets cardPadding = EdgeInsets.all(xl);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(lg);
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(horizontal: md, vertical: sm);

  /// Responsive screen padding adapting across compact phones (< 360dp) and
  /// wide phones/tablets (> 600dp).
  static EdgeInsets responsivePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 720) {
      final horizontal = (width - 640) / 2;
      return EdgeInsets.fromLTRB(horizontal, lg, horizontal, xxl);
    }
    if (width < 360) {
      return const EdgeInsets.fromLTRB(lg, md, lg, xxl);
    }
    return screenPadding;
  }
}

/// Shared corner radius tokens for cards, controls, badges, and sheets.
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius cardSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius cardMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius cardLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius cardXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius full = BorderRadius.all(Radius.circular(pill));
}
