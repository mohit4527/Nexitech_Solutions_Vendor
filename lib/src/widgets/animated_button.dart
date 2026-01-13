/// Custom animated button widget
///
/// Provides a reusable button with loading state, animations,
/// and consistent styling across the application
library;

import 'package:flutter/material.dart';
import '../core/app_sizes.dart';

enum AnimatedButtonType {
  elevated,
  outlined,
  text,
}

class AnimatedButton extends StatefulWidget {
  const AnimatedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.type = AnimatedButtonType.elevated,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius,
    this.elevation,
    this.padding,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  /// Primary button with solid background
  const AnimatedButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
  })  : type = AnimatedButtonType.elevated,
        backgroundColor = null,
        foregroundColor = null,
        borderColor = null,
        borderRadius = null,
        elevation = null,
        padding = null,
        animationDuration = const Duration(milliseconds: 200);

  /// Secondary button with outline
  const AnimatedButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height,
  })  : type = AnimatedButtonType.outlined,
        backgroundColor = null,
        foregroundColor = null,
        borderColor = null,
        borderRadius = null,
        elevation = null,
        padding = null,
        animationDuration = const Duration(milliseconds: 200);

  final VoidCallback? onPressed;
  final Widget child;
  final AnimatedButtonType type;
  final bool isLoading;
  final bool isDisabled;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final double? elevation;
  final EdgeInsetsGeometry? padding;
  final Duration animationDuration;

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.7,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (!widget.isDisabled && !widget.isLoading) {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEffectivelyDisabled = widget.isDisabled || widget.isLoading;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: _buildButton(context, theme, isEffectivelyDisabled),
            ),
          );
        },
      ),
    );
  }

  Widget _buildButton(
      BuildContext context, ThemeData theme, bool isEffectivelyDisabled) {
    final buttonChild = _buildButtonChild();

    switch (widget.type) {
      case AnimatedButtonType.elevated:
        return SizedBox(
          width: widget.width,
          height: widget.height ?? AppSizes.buttonMedium,
          child: ElevatedButton(
            onPressed: isEffectivelyDisabled ? null : widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              elevation: widget.elevation,
              padding: widget.padding,
              shape: RoundedRectangleBorder(
                borderRadius: widget.borderRadius ??
                    BorderRadius.circular(AppSizes.radiusMedium),
              ),
            ),
            child: buttonChild,
          ),
        );

      case AnimatedButtonType.outlined:
        return SizedBox(
          width: widget.width,
          height: widget.height ?? AppSizes.buttonMedium,
          child: OutlinedButton(
            onPressed: isEffectivelyDisabled ? null : widget.onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: widget.foregroundColor,
              padding: widget.padding,
              side: BorderSide(
                color: widget.borderColor ?? theme.primaryColor,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: widget.borderRadius ??
                    BorderRadius.circular(AppSizes.radiusMedium),
              ),
            ),
            child: buttonChild,
          ),
        );

      case AnimatedButtonType.text:
        return SizedBox(
          width: widget.width,
          height: widget.height ?? AppSizes.buttonMedium,
          child: TextButton(
            onPressed: isEffectivelyDisabled ? null : widget.onPressed,
            style: TextButton.styleFrom(
              foregroundColor: widget.foregroundColor,
              padding: widget.padding,
              shape: RoundedRectangleBorder(
                borderRadius: widget.borderRadius ??
                    BorderRadius.circular(AppSizes.radiusMedium),
              ),
            ),
            child: buttonChild,
          ),
        );
    }
  }

  Widget _buildButtonChild() {
    if (widget.isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: AppSizes.iconSmall,
            height: AppSizes.iconSmall,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.type == AnimatedButtonType.elevated
                    ? Colors.white
                    : Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceSmall),
          widget.child,
        ],
      );
    }

    return widget.child;
  }
}
