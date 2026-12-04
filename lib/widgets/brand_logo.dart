// PURPOSE:  The NutriTrack logo.
// USES:     Flutter widgets.
// STRATEGY: Draw the logo in code so it stays sharp at any size.
// DOES:     Small, medium or large logo.

import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum LogoSize { small, medium, large }

class NutriTrackBrandLogo extends StatelessWidget {
  final LogoSize size;
  final bool showText;
  final bool isDarkBackground;
  final bool isStacked;

  const NutriTrackBrandLogo({
    super.key,
    this.size = LogoSize.medium,
    this.showText = false,
    this.isDarkBackground = false,
    this.isStacked = false,
  });

  double get _dimension {
    switch (size) {
      case LogoSize.small:
        return 34.0;
      case LogoSize.medium:
        return 48.0;
      case LogoSize.large:
        return 72.0;
    }
  }

  double get _iconSize {
    switch (size) {
      case LogoSize.small:
        return 18.0;
      case LogoSize.medium:
        return 26.0;
      case LogoSize.large:
        return 38.0;
    }
  }

  double get _borderRadius {
    switch (size) {
      case LogoSize.small:
        return 9.0;
      case LogoSize.medium:
        return 13.0;
      case LogoSize.large:
        return 20.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final logoIcon = Container(
      width: _dimension,
      height: _dimension,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(_borderRadius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.28),
            blurRadius: _dimension * 0.24,
            offset: Offset(0, _dimension * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ambient pulse ring
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: _dimension * 0.45,
              height: _dimension * 0.45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          ),
          // Main Center Icon
          Icon(
            Icons.eco_rounded,
            color: Colors.white,
            size: _iconSize,
          ),
          // Secondary accent dot
          Positioned(
            right: _dimension * 0.2,
            bottom: _dimension * 0.2,
            child: Container(
              width: _dimension * 0.16,
              height: _dimension * 0.16,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );

    if (!showText) {
      return logoIcon;
    }

    final textColor = isDarkBackground
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;

    final textWidget = Column(
      crossAxisAlignment: isStacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        RichText(
          text: TextSpan(
            text: 'Nutri',
            style: TextStyle(
              fontSize: size == LogoSize.large ? 28 : (size == LogoSize.medium ? 20 : 16),
              fontWeight: FontWeight.bold,
              letterSpacing: -0.6,
              color: textColor,
            ),
            children: const [
              TextSpan(
                text: 'Track',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Text(
          'SMART NUTRITION',
          style: TextStyle(
            fontSize: size == LogoSize.large ? 10 : 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: AppColors.primary.withValues(alpha: 0.85),
          ),
        ),
      ],
    );

    if (isStacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoIcon,
          const SizedBox(height: 12),
          textWidget,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logoIcon,
        const SizedBox(width: 10),
        textWidget,
      ],
    );
  }
}
