import 'package:flutter/material.dart';

class AppSpacing {
  AppSpacing._();

  static const double xs   = 4.0;
  static const double sm   = 8.0;
  static const double md   = 12.0;
  static const double lg   = 16.0;
  static const double xl   = 20.0;
  static const double xxl  = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;

  static const EdgeInsets screenPadding  = EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0);
  static const EdgeInsets cardPadding    = EdgeInsets.all(16.0);
  static const EdgeInsets sectionSpacing = EdgeInsets.only(bottom: 20.0);
}

class AppRadius {
  AppRadius._();

  static const double xs   = 6.0;
  static const double sm   = 10.0;
  static const double md   = 14.0;   // buttons spec
  static const double lg   = 16.0;
  static const double xl   = 20.0;   // cards spec
  static const double xxl  = 28.0;
  static const double full = 100.0;
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0DF06292), blurRadius: 12, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x07000000), blurRadius: 20, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> elevated = [
    BoxShadow(color: Color(0x22F06292), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 3)),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x44D45B78), blurRadius: 18, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> glass = [
    BoxShadow(color: Color(0x14D45B78), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
}
