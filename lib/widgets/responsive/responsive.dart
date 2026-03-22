import 'package:flutter/material.dart';

class Responsive {

  final BuildContext context;

  Responsive(this.context);

  Size get screenSize => MediaQuery.of(context).size;

  double get width => screenSize.width;
  double get height => screenSize.height;

  /// percentage width
  double wp(double percent) => width * percent / 100;

  /// percentage height
  double hp(double percent) => height * percent / 100;

  /// responsive font size
  double sp(double size) => size * (width / 375);

  /// safe area padding
  EdgeInsets get padding => MediaQuery.of(context).padding;

  /// breakpoints
  bool get isSmallPhone => width < 360;
  bool get isPhone => width < 600;
  bool get isTablet => width >= 600 && width < 1024;
  bool get isDesktop => width >= 1024;
}