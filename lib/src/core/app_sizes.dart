/// Responsive design utilities and app sizing constants
///
/// Provides consistent spacing, breakpoints and responsive helpers
/// for maintaining design consistency across different screen sizes

import 'package:flutter/material.dart';

class AppSizes {
  // Spacing Values
  static const double spaceExtraSmall = 4.0;
  static const double spaceSmall = 8.0;
  static const double spaceMedium = 16.0;
  static const double spaceLarge = 24.0;
  static const double spaceExtraLarge = 32.0;
  static const double spaceHuge = 48.0;

  // Icon Sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconExtraLarge = 48.0;

  // Avatar Sizes
  static const double avatarSmall = 32.0;
  static const double avatarMedium = 48.0;
  static const double avatarLarge = 64.0;
  static const double avatarExtraLarge = 96.0;

  // Button Heights
  static const double buttonSmall = 36.0;
  static const double buttonMedium = 44.0;
  static const double buttonLarge = 52.0;

  // Border Radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusExtraLarge = 16.0;
  static const double radiusCircular = 100.0;

  // Input Field Heights
  static const double inputHeight = 48.0;
  static const double inputHeightSmall = 36.0;
  static const double inputHeightLarge = 56.0;

  // Card Properties
  static const double cardElevation = 2.0;
  static const double cardElevationHigh = 8.0;
  static const double cardPadding = 16.0;
  static const double cardRadius = 12.0;

  // Layout Constants
  static const double maxContentWidth = 1200.0;
  static const double sidebarWidth = 280.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 60.0;
  static const double tabHeight = 48.0;

  // List Item Heights
  static const double listItemSmall = 48.0;
  static const double listItemMedium = 56.0;
  static const double listItemLarge = 72.0;
  static const double listItemExtraLarge = 88.0;

  // Image Sizes
  static const double imageSmall = 48.0;
  static const double imageMedium = 80.0;
  static const double imageLarge = 120.0;
  static const double imageExtraLarge = 200.0;

  // Breakpoints for responsive design
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;

  // Shimmer dimensions
  static const double shimmerHeight = 16.0;
  static const double shimmerHeightLarge = 24.0;
  static const double shimmerRadius = 8.0;
}

/// Extension methods for responsive sizing
extension ResponsiveSize on BuildContext {
  /// Get screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if screen is mobile size
  bool get isMobile => screenWidth < AppSizes.mobileBreakpoint;

  /// Check if screen is tablet size
  bool get isTablet =>
      screenWidth >= AppSizes.mobileBreakpoint &&
      screenWidth < AppSizes.tabletBreakpoint;

  /// Check if screen is desktop size
  bool get isDesktop => screenWidth >= AppSizes.desktopBreakpoint;

  /// Check if screen is small (mobile or tablet)
  bool get isSmallScreen => screenWidth < AppSizes.tabletBreakpoint;

  /// Get responsive padding based on screen size
  EdgeInsets get responsivePadding {
    if (isMobile) {
      return const EdgeInsets.all(AppSizes.spaceMedium);
    } else if (isTablet) {
      return const EdgeInsets.all(AppSizes.spaceLarge);
    } else {
      return const EdgeInsets.all(AppSizes.spaceExtraLarge);
    }
  }

  /// Get responsive horizontal padding
  EdgeInsets get responsiveHorizontalPadding {
    if (isMobile) {
      return const EdgeInsets.symmetric(horizontal: AppSizes.spaceMedium);
    } else if (isTablet) {
      return const EdgeInsets.symmetric(horizontal: AppSizes.spaceLarge);
    } else {
      return const EdgeInsets.symmetric(horizontal: AppSizes.spaceExtraLarge);
    }
  }

  /// Get responsive content width
  double get responsiveContentWidth {
    if (isDesktop) {
      return AppSizes.maxContentWidth;
    } else {
      return screenWidth;
    }
  }

  /// Get columns count for grid layouts
  int get gridColumns {
    if (isMobile) {
      return 1;
    } else if (isTablet) {
      return 2;
    } else {
      return 3;
    }
  }

  /// Get responsive font size multiplier
  double get fontSizeMultiplier {
    if (isMobile) {
      return 1.0;
    } else if (isTablet) {
      return 1.1;
    } else {
      return 1.2;
    }
  }
}

/// Spacing widgets for consistent layout
class HorizontalSpacing extends StatelessWidget {
  final double width;

  const HorizontalSpacing(this.width, {super.key});

  const HorizontalSpacing.extraSmall({super.key})
      : width = AppSizes.spaceExtraSmall;
  const HorizontalSpacing.small({super.key}) : width = AppSizes.spaceSmall;
  const HorizontalSpacing.medium({super.key}) : width = AppSizes.spaceMedium;
  const HorizontalSpacing.large({super.key}) : width = AppSizes.spaceLarge;
  const HorizontalSpacing.extraLarge({super.key})
      : width = AppSizes.spaceExtraLarge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width);
  }
}

class VerticalSpacing extends StatelessWidget {
  final double height;

  const VerticalSpacing(this.height, {super.key});

  const VerticalSpacing.extraSmall({super.key})
      : height = AppSizes.spaceExtraSmall;
  const VerticalSpacing.small({super.key}) : height = AppSizes.spaceSmall;
  const VerticalSpacing.medium({super.key}) : height = AppSizes.spaceMedium;
  const VerticalSpacing.large({super.key}) : height = AppSizes.spaceLarge;
  const VerticalSpacing.extraLarge({super.key})
      : height = AppSizes.spaceExtraLarge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height);
  }
}

/// Responsive layout builder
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
        if (constraints.maxWidth >= AppSizes.desktopBreakpoint) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= AppSizes.mobileBreakpoint) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

/// Responsive value selector
class ResponsiveValue<T> {
  final T mobile;
  final T? tablet;
  final T? desktop;

  const ResponsiveValue({
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  T getValue(BuildContext context) {
    if (context.isDesktop) {
      return desktop ?? tablet ?? mobile;
    } else if (context.isTablet) {
      return tablet ?? mobile;
    } else {
      return mobile;
    }
  }
}
