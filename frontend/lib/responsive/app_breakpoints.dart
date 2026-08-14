class AppBreakpoints {
  AppBreakpoints._();

  // Menos de 700 px = MOBILE
  static const double mobile = 700;

  // Desde 700 hasta 1199 px = TABLET
  // Desde 1200 px = DESKTOP / WEB
  static const double desktop = 1200;

  static bool isMobile(double width) {
    return width < mobile;
  }

  static bool isTablet(double width) {
    return width >= mobile &&
        width < desktop;
  }

  static bool isDesktop(double width) {
    return width >= desktop;
  }
}