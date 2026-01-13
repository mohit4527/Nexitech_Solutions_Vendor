import 'package:flutter/material.dart';

/// FIXS Logo Widget - Using the new professional FIXS logo image
class FixsLogo extends StatelessWidget {
  final double size;
  final bool showBorder;
  final Color? backgroundColor;

  const FixsLogo({
    super.key,
    this.size = 40,
    this.showBorder = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.transparent,
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: Colors.grey.withOpacity(0.2), width: 2)
            : null,
        boxShadow: showBorder
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.05),
        child: ClipOval(
          child: Image.asset(
            'assets/images/fixs_logo.jpg',
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: size,
                height: size,
                color: Colors.white,
                child: Icon(
                  Icons.content_cut,
                  size: size * 0.5,
                  color: const Color(0xFFE53935),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Large FIXS Logo for splash and login screens
class FixsLogoLarge extends StatelessWidget {
  final double size;
  final bool showShadow;

  const FixsLogoLarge({
    super.key,
    this.size = 120,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Container(
        padding: EdgeInsets.all(size * 0.08),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.15),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.1),
          child: Image.asset(
            'assets/images/fixs_logo.jpg',
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size * 0.1),
                ),
                child: Icon(
                  Icons.content_cut,
                  size: size * 0.4,
                  color: const Color(0xFFE53935),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// FIXS Logo for headers and navigation
class FixsLogoHeader extends StatelessWidget {
  final double size;

  const FixsLogoHeader({
    super.key,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.05),
        child: Image.asset(
          'assets/images/fixs_logo.jpg',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size * 0.05),
              ),
              child: Icon(
                Icons.content_cut,
                size: size * 0.6,
                color: const Color(0xFFE53935),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// App Title widget for use with the logo
class FixsTitle extends StatelessWidget {
  final double fontSize;
  final Color? color;
  final FontWeight? fontWeight;

  const FixsTitle({
    super.key,
    this.fontSize = 28,
    this.color,
    this.fontWeight = FontWeight.bold,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'FIXS',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Colors.white,
        letterSpacing: 2.0,
        shadows: [
          Shadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

// Note: Old CustomPaint implementation has been replaced with the new image-based logo
