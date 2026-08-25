import 'package:flutter/material.dart';
import 'package:donkey/shared/widgets/donkey_card.dart';

class RoundedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double borderRadius;

  const RoundedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.onTap,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return DonkeyCard(
      padding: padding,
      margin: margin,
      color: color,
      borderColor: borderColor,
      onTap: onTap,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

