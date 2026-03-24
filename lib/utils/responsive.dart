import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;
  final MediaQueryData mediaQuery;

  Responsive(this.context) : mediaQuery = MediaQuery.of(context);

  // Get screen dimensions
  double get width => mediaQuery.size.width;
  double get height => mediaQuery.size.height;
  double get shortestSide => mediaQuery.size.shortestSide;
  double get longestSide => mediaQuery.size.longestSide;

  // Responsive width percentage
  double wp(double percentage) => width * percentage;

  // Responsive height percentage
  double hp(double percentage) => height * percentage;

  // Responsive font size based on shortest side
  double sp(double percentage) => shortestSide * percentage;

  // Responsive font size based on width
  double fw(double percentage) => width * percentage;

  // Responsive font size based on height
  double fh(double percentage) => height * percentage;

  // Icon size based on shortest side
  double icon(double percentage) => shortestSide * percentage;

  // Border radius based on shortest side
  double radius(double percentage) => shortestSide * percentage;

  /// Design canvas used across the app for `rw` / `rh` / `rs` helpers.
  static const double _designWidth = 375;
  static const double _designHeight = 812;

  /// Horizontal size: [designPixels] as on a **375pt-wide** layout (not % of screen).
  /// Example: `fromWidth(16)` ≈ 16 logical px on an iPhone-sized width.
  double fromWidth(double designPixels) =>
      width * (designPixels / _designWidth);

  /// Vertical size: [designPixels] as on an **812pt-tall** layout.
  double fromHeight(double designPixels) =>
      height * (designPixels / _designHeight);

  /// Fonts, icons, radii: scale vs shortest side using the same 375 base as width.
  double fromShortest(double designPixels) =>
      shortestSide * (designPixels / _designWidth);

  /// True fraction of screen width (0–1). Use when you intentionally want %.
  double fractionOfWidth(double fraction) => width * fraction;

  /// True fraction of screen height (0–1).
  double fractionOfHeight(double fraction) => height * fraction;

  // Check device type
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1200;
  bool get isDesktop => width >= 1200;
}
