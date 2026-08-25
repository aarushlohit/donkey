import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';

class DonkeyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;
  final Clip clipBehavior;

  const DonkeyCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.borderWidth = 1.2,
    this.borderRadius = AppRadius.r20,
    this.onTap,
    this.shadows,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.cardSurface;
    final border = borderColor ?? AppColors.borderSoft;
    final activeShadows = shadows ?? AppShadows.soft;

    Widget cardContent = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: borderWidth),
        boxShadow: activeShadows,
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
