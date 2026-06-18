import 'package:flutter/material.dart';

class HolidayResponsiveUtils {
  const HolidayResponsiveUtils(this.width);

  factory HolidayResponsiveUtils.of(BuildContext context) =>
      HolidayResponsiveUtils(MediaQuery.sizeOf(context).width);
  static const double globalScale = 0.96;
  final double width;

  bool get isTinyPhone => width < 340;
  bool get isSmallPhone => width < 360;
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1024;
  bool get isDesktop => width >= 1024;

  double get horizontalPadding {
    if (isSmallPhone) return 10;
    if (isMobile) return 14;
    if (isTablet) return 20;
    return 28;
  }

  double get sectionSpacing => isMobile ? 13 : 17;
  double get fieldSpacing => isMobile ? 10 : 13;
  double get contentMaxWidth =>
      isDesktop ? 920 : (isTablet ? 760 : double.infinity);

  double scaled(double value) {
    final scaledValue = value * globalScale;
    if (isTinyPhone) return scaledValue * 0.86;
    if (isSmallPhone) return scaledValue * 0.9;
    if (isTablet) return scaledValue * 1.03;
    if (isDesktop) return scaledValue * 1.08;
    return scaledValue;
  }
}
