import 'package:flutter/material.dart';

/// Responsive breakpoints for different screen sizes
class Responsive {
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;
  static const double desktopMinWidth = 1025;

  /// Check if current device is mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileMaxWidth;
  }

  /// Check if current device is tablet
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileMaxWidth && width < desktopMinWidth;
  }

  /// Check if current device is desktop
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopMinWidth;
  }

  /// Get responsive value based on screen size
  static T getValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context) && desktop != null) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }

  /// Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isDesktop(context)) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 24);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    } else {
      return const EdgeInsets.all(16);
    }
  }

  /// Get max content width for centered layout on large screens
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 1200; // Max width for desktop content
    } else if (isTablet(context)) {
      return 800;
    } else {
      return double.infinity;
    }
  }

  /// Responsive font sizes
  static double getH1FontSize(BuildContext context) {
    return getValue(context, mobile: 24, tablet: 28, desktop: 32);
  }

  static double getH2FontSize(BuildContext context) {
    return getValue(context, mobile: 20, tablet: 22, desktop: 24);
  }

  static double getBodyFontSize(BuildContext context) {
    return getValue(context, mobile: 14, tablet: 15, desktop: 16);
  }

  /// Get number of columns for grid layouts
  static int getGridColumns(BuildContext context) {
    if (isDesktop(context)) {
      return 3;
    } else if (isTablet(context)) {
      return 2;
    } else {
      return 1;
    }
  }

  /// Get card width for dashboard cards
  static double getCardWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (isDesktop(context)) {
      return (screenWidth - 120) / 3; // 3 cards with spacing
    } else if (isTablet(context)) {
      return (screenWidth - 80) / 2; // 2 cards with spacing
    } else {
      return screenWidth - 32; // Full width with padding
    }
  }

  /// Wrap content in centered container for large screens
  static Widget centerMaxWidth(BuildContext context, Widget child) {
    final maxWidth = getMaxContentWidth(context);
    if (maxWidth == double.infinity) {
      return child;
    }
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }

  /// Get responsive spacing
  static double getSpacing(BuildContext context, {double mobile = 8, double desktop = 16}) {
    return isDesktop(context) ? desktop : mobile;
  }
}

/// Responsive layout builder widget
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= Responsive.desktopMinWidth && desktop != null) {
          return desktop!;
        } else if (constraints.maxWidth >= Responsive.mobileMaxWidth && tablet != null) {
          return tablet!;
        } else {
          return mobile;
        }
      },
    );
  }
}
