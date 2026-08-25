import 'package:flutter/material.dart';
import 'package:donkey/core/theme/design_tokens.dart';

enum DonkeyButtonVariant { primary, secondary, danger, outline, ghost }

class DonkeyButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final DonkeyButtonVariant variant;
  final Color? customColor;
  final Color? textColor;
  final IconData? icon;
  final Widget? iconWidget;
  final bool isLoading;
  final bool isFullWidth;
  final double height;
  final double fontSize;
  final EdgeInsetsGeometry? padding;

  const DonkeyButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = DonkeyButtonVariant.primary,
    this.customColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 54,
    this.fontSize = 16,
    this.padding,
  });

  const DonkeyButton.secondary({
    super.key,
    required this.text,
    required this.onPressed,
    this.customColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 52,
    this.fontSize = 15,
    this.padding,
  }) : variant = DonkeyButtonVariant.secondary;

  const DonkeyButton.outline({
    super.key,
    required this.text,
    required this.onPressed,
    this.customColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 52,
    this.fontSize = 15,
    this.padding,
  }) : variant = DonkeyButtonVariant.outline;

  const DonkeyButton.danger({
    super.key,
    required this.text,
    required this.onPressed,
    this.customColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 52,
    this.fontSize = 15,
    this.padding,
  }) : variant = DonkeyButtonVariant.danger;

  const DonkeyButton.ghost({
    super.key,
    required this.text,
    required this.onPressed,
    this.customColor,
    this.textColor,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = 52,
    this.fontSize = 15,
    this.padding,
  }) : variant = DonkeyButtonVariant.ghost;

  @override
  State<DonkeyButton> createState() => _DonkeyButtonState();
}

class _DonkeyButtonState extends State<DonkeyButton> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.04,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _animController.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _animController.reverse();
    }
  }

  void _onTapCancel() {
    if (widget.onPressed != null && !widget.isLoading) {
      _animController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Color bg;
    Color fg;
    Border? border;
    List<BoxShadow> shadows = [];

    switch (widget.variant) {
      case DonkeyButtonVariant.primary:
        bg = widget.customColor ?? AppColors.donkeyBlue;
        fg = widget.textColor ?? Colors.white;
        shadows = isDisabled ? [] : AppShadows.soft;
        break;
      case DonkeyButtonVariant.secondary:
        bg = widget.customColor ?? AppColors.donkeyBlueLight;
        fg = widget.textColor ?? AppColors.donkeyBlue;
        break;
      case DonkeyButtonVariant.outline:
        bg = Colors.transparent;
        fg = widget.textColor ?? widget.customColor ?? AppColors.donkeyBlue;
        border = Border.all(color: widget.customColor ?? AppColors.donkeyBlue, width: 1.5);
        break;
      case DonkeyButtonVariant.danger:
        bg = widget.customColor ?? AppColors.danger;
        fg = widget.textColor ?? Colors.white;
        shadows = isDisabled ? [] : [
          BoxShadow(
            color: AppColors.danger.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ];
        break;
      case DonkeyButtonVariant.ghost:
        bg = Colors.transparent;
        fg = widget.textColor ?? AppColors.warmBrown;
        break;
    }

    if (isDisabled && widget.variant == DonkeyButtonVariant.primary) {
      bg = bg.withValues(alpha: 0.5);
    }

    Widget content = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.iconWidget != null) ...[
          widget.iconWidget!,
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: fg),
          const SizedBox(width: 8),
        ],
        if (widget.isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        else
          Text(
            widget.text,
            style: TextStyle(
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w700,
              color: fg,
              letterSpacing: 0.2,
            ),
          ),
      ],
    );

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: isDisabled ? null : widget.onPressed,
        child: Container(
          width: widget.isFullWidth ? double.infinity : null,
          height: widget.height,
          padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: border,
            boxShadow: shadows,
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}
