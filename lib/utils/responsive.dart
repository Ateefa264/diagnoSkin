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

  // Helper methods for common responsive values
  double fromWidth(double value) => width * (value / 100);
  double fromHeight(double value) => height * (value / 100);
  double fromShortest(double value) => shortestSide * (value / 100);

  // Check device type
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1200;
  bool get isDesktop => width >= 1200;
}
