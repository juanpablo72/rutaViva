import 'package:flutter/widgets.dart';

/// Corner radii. Cards use [card]–[cardLarge] (20–28 px) per the design system.
abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 16;
  static const double card = 20;
  static const double cardLarge = 28;
  static const double sheet = 28;
  static const double pill = 999;

  static const cardRadius = BorderRadius.all(Radius.circular(card));
  static const cardLargeRadius = BorderRadius.all(Radius.circular(cardLarge));
}

/// 4-point spacing scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Soft, layered shadows tinted with the brand indigo instead of pure black.
abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x145B4BFF), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A1B1B3A), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static const raised = [
    BoxShadow(color: Color(0x295B4BFF), blurRadius: 32, offset: Offset(0, 16)),
    BoxShadow(color: Color(0x0F1B1B3A), blurRadius: 8, offset: Offset(0, 2)),
  ];
}
