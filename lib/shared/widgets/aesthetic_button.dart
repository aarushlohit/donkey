import 'package:flutter/material.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class AestheticButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isLoading;
  final bool isFullWidth;
  final bool isOutlined;
  final IconData? icon;
  final double? height;
  final double? fontSize;

  const AestheticButton({
    super.key,
    String? text,
    String? label,
    required this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isOutlined = false,
    this.icon,
    this.height,
    this.fontSize,
  }) : text = text ?? label ?? "";

  @override
  Widget build(BuildContext context) {
    return DonkeyButton(
      text: text,
      onPressed: onPressed,
      variant: isOutlined ? DonkeyButtonVariant.outline : DonkeyButtonVariant.primary,
      customColor: backgroundColor,
      textColor: textColor,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      icon: icon,
      height: height ?? 52,
      fontSize: fontSize ?? 16,
    );
  }
}
