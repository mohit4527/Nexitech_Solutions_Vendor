/// Shimmer loading effect widget
///
/// Provides skeleton loading animations with shimmer effects
/// for better user experience during data loading
library;

import 'package:flutter/material.dart';
import '../core/app_sizes.dart';

class ShimmerLoader extends StatefulWidget {
  const ShimmerLoader({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1500),
    this.enabled = true,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;
  final bool enabled;

  @override
  State<ShimmerLoader> createState() => _ShimmerLoaderState();
}

class _ShimmerLoaderState extends State<ShimmerLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutSine,
    ));

    if (widget.enabled) {
      _animationController.repeat();
    }
  }

  @override
  void didUpdateWidget(ShimmerLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled) {
        _animationController.repeat();
      } else {
        _animationController.stop();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor =
        widget.baseColor ?? (isDark ? Colors.grey[800]! : Colors.grey[300]!);
    final highlightColor = widget.highlightColor ??
        (isDark ? Colors.grey[700]! : Colors.grey[100]!);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

/// Pre-built shimmer skeletons for common UI elements
class ShimmerSkeleton extends StatelessWidget {
  const ShimmerSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.margin,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppSizes.radiusSmall),
      ),
    );
  }
}

/// Shimmer skeleton for text lines
class ShimmerText extends StatelessWidget {
  const ShimmerText({
    super.key,
    this.width,
    this.height = AppSizes.shimmerHeight,
    this.lines = 1,
    this.spacing = AppSizes.spaceSmall,
  });

  final double? width;
  final double height;
  final int lines;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(lines, (index) {
          final isLastLine = index == lines - 1;
          final lineWidth =
              width ?? (isLastLine && lines > 1 ? 120.0 : double.infinity);

          return Padding(
            padding: EdgeInsets.only(bottom: isLastLine ? 0 : spacing),
            child: ShimmerSkeleton(
              width: lineWidth,
              height: height,
            ),
          );
        }),
      ),
    );
  }
}

/// Shimmer skeleton for circular avatars
class ShimmerAvatar extends StatelessWidget {
  const ShimmerAvatar({
    super.key,
    this.size = AppSizes.avatarMedium,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: ShimmerSkeleton(
        width: size,
        height: size,
        borderRadius: BorderRadius.circular(size / 2),
      ),
    );
  }
}

/// Shimmer skeleton for cards
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({
    super.key,
    this.width,
    this.height = 120,
    this.padding = const EdgeInsets.all(AppSizes.spaceMedium),
    this.margin,
  });

  final double? width;
  final double height;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const ShimmerLoader(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerText(lines: 2),
            VerticalSpacing.medium(),
            Row(
              children: [
                ShimmerAvatar(size: 32),
                HorizontalSpacing.medium(),
                Expanded(child: ShimmerText()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer skeleton for list items
class ShimmerListItem extends StatelessWidget {
  const ShimmerListItem({
    super.key,
    this.leading,
    this.title = true,
    this.subtitle = false,
    this.trailing = false,
    this.height = AppSizes.listItemMedium,
    this.padding = const EdgeInsets.all(AppSizes.spaceMedium),
  });

  final Widget? leading;
  final bool title;
  final bool subtitle;
  final bool trailing;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding,
      child: ShimmerLoader(
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const HorizontalSpacing.medium(),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (title) const ShimmerText(width: 180),
                  if (subtitle) ...[
                    const VerticalSpacing.small(),
                    const ShimmerText(width: 120, height: 12),
                  ],
                ],
              ),
            ),
            if (trailing) ...[
              const HorizontalSpacing.medium(),
              const ShimmerSkeleton(width: 40, height: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shimmer skeleton for image placeholders
class ShimmerImage extends StatelessWidget {
  const ShimmerImage({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              borderRadius ?? BorderRadius.circular(AppSizes.radiusMedium),
        ),
      ),
    );
  }
}

/// Shimmer skeleton for grid items
class ShimmerGrid extends StatelessWidget {
  const ShimmerGrid({
    super.key,
    required this.itemCount,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = AppSizes.spaceMedium,
    this.crossAxisSpacing = AppSizes.spaceMedium,
    this.childAspectRatio = 1.0,
    this.padding = const EdgeInsets.all(AppSizes.spaceMedium),
  });

  final int itemCount;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return const ShimmerCard();
        },
      ),
    );
  }
}

/// Loading states for different screens
class LoadingStates {
  /// Shimmer for dashboard screen
  static Widget dashboard() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(AppSizes.spaceMedium),
      child: Column(
        children: [
          // Stats cards
          Row(
            children: [
              Expanded(child: ShimmerCard(height: 80)),
              HorizontalSpacing.medium(),
              Expanded(child: ShimmerCard(height: 80)),
            ],
          ),
          VerticalSpacing.large(),

          // Chart placeholder
          ShimmerCard(height: 200),
          VerticalSpacing.large(),

          // List items
          ShimmerListItem(leading: ShimmerAvatar()),
          ShimmerListItem(leading: ShimmerAvatar()),
          ShimmerListItem(leading: ShimmerAvatar()),
        ],
      ),
    );
  }

  /// Shimmer for service grid
  static Widget serviceGrid() {
    return const ShimmerGrid(
      itemCount: 6,
      crossAxisCount: 2,
      childAspectRatio: 0.8,
    );
  }

  /// Shimmer for booking list
  static Widget bookingList() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(AppSizes.spaceMedium),
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: AppSizes.spaceMedium),
          child: ShimmerCard(height: 100),
        );
      },
    );
  }

  /// Shimmer for profile screen
  static Widget profile() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(AppSizes.spaceMedium),
      child: Column(
        children: [
          // Profile header
          ShimmerAvatar(size: AppSizes.avatarExtraLarge),
          VerticalSpacing.large(),
          ShimmerText(width: 150),
          VerticalSpacing.small(),
          ShimmerText(width: 200),
          VerticalSpacing.extraLarge(),

          // Profile fields
          ShimmerCard(height: 60),
          VerticalSpacing.medium(),
          ShimmerCard(height: 60),
          VerticalSpacing.medium(),
          ShimmerCard(height: 60),
          VerticalSpacing.medium(),
          ShimmerCard(height: 120),
        ],
      ),
    );
  }
}
