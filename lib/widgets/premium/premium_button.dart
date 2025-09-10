import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// Botão premium com múltiplas variações e micro-interações
class PremiumButton extends StatefulWidget {
  const PremiumButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.gradient,
    this.shadows,
  }) : super(key: key);

  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final double? width;
  final Gradient? gradient;
  final List<BoxShadow>? shadows;

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: VelloTokensPremium.animationFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: VelloTokensPremium.curveDefault,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = false);
      _controller.reverse();
      widget.onPressed?.call();
    }
  }

  void _onTapCancel() {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _getButtonConfig();
    final isDisabled = widget.isDisabled || widget.onPressed == null;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: AnimatedContainer(
              duration: VelloTokensPremium.animationMedium,
              curve: VelloTokensPremium.curveDefault,
              width: widget.width,
              height: config.height,
              decoration: BoxDecoration(
                gradient: widget.gradient ?? _getGradient(isDisabled),
                borderRadius: VelloTokensPremium.radiusLG,
                boxShadow: widget.shadows ?? _getShadows(isDisabled),
                border: _getBorder(),
              ),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: config.padding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isLoading) ...[
                        SizedBox(
                          width: config.iconSize,
                          height: config.iconSize,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getTextColor(isDisabled),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: config.iconSize,
                          color: _getTextColor(isDisabled),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: config.textStyle.copyWith(
                          color: _getTextColor(isDisabled),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ButtonConfig _getButtonConfig() {
    switch (widget.size) {
      case ButtonSize.small:
        return ButtonConfig(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: VelloTokensPremium.labelMedium,
          iconSize: 16,
        );
      case ButtonSize.medium:
        return ButtonConfig(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: VelloTokensPremium.labelLarge,
          iconSize: 20,
        );
      case ButtonSize.large:
        return ButtonConfig(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: VelloTokensPremium.headlineSmall,
          iconSize: 24,
        );
    }
  }

  Gradient? _getGradient(bool isDisabled) {
    if (isDisabled) {
      return LinearGradient(
        colors: [
          VelloTokensPremium.slate200,
          VelloTokensPremium.slate300,
        ],
      );
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return VelloTokensPremium.gradientPrimary;
      case ButtonVariant.secondary:
        return VelloTokensPremium.gradientSecondary;
      case ButtonVariant.success:
        return LinearGradient(
          colors: [
            VelloTokensPremium.brandPrimarySuccess,
            VelloTokensPremiumExtension.darken(VelloTokensPremium.brandPrimarySuccess, 0.1),
          ],
        );
      case ButtonVariant.outline:
      case ButtonVariant.ghost:
        return null;
    }
  }

  Color _getTextColor(bool isDisabled) {
    if (isDisabled) return VelloTokensPremium.slate400;

    switch (widget.variant) {
      case ButtonVariant.primary:
      case ButtonVariant.secondary:
      case ButtonVariant.success:
        return VelloTokensPremium.white;
      case ButtonVariant.outline:
        return VelloTokensPremium.brandPrimaryPrimary;
      case ButtonVariant.ghost:
        return VelloTokensPremium.textPrimary;
    }
  }

  List<BoxShadow>? _getShadows(bool isDisabled) {
    if (isDisabled) return null;

    switch (widget.variant) {
      case ButtonVariant.primary:
        return _isPressed 
          ? VelloTokensPremium.shadowSM 
          : VelloTokensPremium.shadowBrandPrimary;
      case ButtonVariant.secondary:
        return _isPressed 
          ? VelloTokensPremium.shadowSM 
          : VelloTokensPremium.shadowBrandSecondary;
      case ButtonVariant.success:
        return _isPressed 
          ? VelloTokensPremium.shadowSM 
          : VelloTokensPremium.shadowMD;
      case ButtonVariant.outline:
      case ButtonVariant.ghost:
        return null;
    }
  }

  Border? _getBorder() {
    switch (widget.variant) {
      case ButtonVariant.outline:
        return Border.all(
          color: widget.isDisabled 
            ? VelloTokensPremium.slate300 
            : VelloTokensPremium.brandPrimaryPrimary,
          width: 1.5,
        );
      default:
        return null;
    }
  }
}

/// Configuração do botão
class ButtonConfig {
  const ButtonConfig({
    required this.height,
    required this.padding,
    required this.textStyle,
    required this.iconSize,
  });

  final double height;
  final EdgeInsets padding;
  final TextStyle textStyle;
  final double iconSize;
}

/// Variações do botão
enum ButtonVariant {
  primary,
  secondary,
  success,
  outline,
  ghost,
}

/// Tamanhos do botão
enum ButtonSize {
  small,
  medium,
  large,
}