import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';

/// AppBar premium com design moderno e micro-interações
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({
    Key? key,
    this.title,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.actions = const [],
    this.leading,
    this.automaticallyImplyLeading = true,
    this.showShadow = false,
  }) : super(key: key);

  final Widget? title;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final List<Widget> actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? VelloTokensPremium.white,
        boxShadow: showShadow ? VelloTokensPremium.shadowSM : null,
      ),
      child: AppBar(
        title: title,
        centerTitle: centerTitle,
        backgroundColor: Colors.transparent,
        foregroundColor: foregroundColor ?? VelloTokensPremium.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: leading,
        automaticallyImplyLeading: automaticallyImplyLeading,
        actions: actions,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Theme.of(context).brightness == Brightness.light 
            ? Brightness.dark 
            : Brightness.light,
          statusBarBrightness: Theme.of(context).brightness,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Logo Vello premium para AppBar
class VelloLogo extends StatelessWidget {
  const VelloLogo({
    Key? key,
    this.size = 24,
  }) : super(key: key);

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size + 8,
          height: size + 8,
          decoration: BoxDecoration(
            color: VelloTokensPremium.white,
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.25),
            child: Image.asset(
              'assets/logo.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Vello',
          style: VelloTokensPremium.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: VelloTokensPremium.brandPrimarySecondary,
          ),
        ),
      ],
    );
  }
}

/// Botão de ação premium para AppBar
class PremiumAppBarAction extends StatefulWidget {
  const PremiumAppBarAction({
    Key? key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.badge,
  }) : super(key: key);

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Widget? badge;

  @override
  State<PremiumAppBarAction> createState() => _PremiumAppBarActionState();
}

class _PremiumAppBarActionState extends State<PremiumAppBarAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: VelloTokensPremium.animationFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Stack(
              children: [
                IconButton(
                  onPressed: () {
                    _controller.forward().then((_) {
                      _controller.reverse();
                      widget.onPressed();
                    });
                  },
                  tooltip: widget.tooltip,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.backgroundColor ?? 
                        VelloTokensPremium.slate100,
                      borderRadius: VelloTokensPremium.radiusMD,
                      boxShadow: VelloTokensPremium.shadowSM,
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.foregroundColor ?? 
                        VelloTokensPremium.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
                if (widget.badge != null)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: widget.badge!,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Badge premium para notificações
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({
    Key? key,
    this.count,
    this.showDot = false,
    this.color,
  }) : super(key: key);

  final int? count;
  final bool showDot;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (showDot) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color ?? VelloTokensPremium.brandPrimaryError,
          shape: BoxShape.circle,
        ),
      );
    }

    if (count == null || count! <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      decoration: BoxDecoration(
        color: color ?? VelloTokensPremium.brandPrimaryError,
        borderRadius: VelloTokensPremium.radiusFull,
        boxShadow: VelloTokensPremium.shadowSM,
      ),
      child: Text(
        count! > 99 ? '99+' : count.toString(),
        style: VelloTokensPremium.labelSmall.copyWith(
          color: VelloTokensPremium.white,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}