import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';
import 'glass_container.dart';

/// VERSÃO CORRIGIDA da Ultra Premium Bottom Bar
/// Aplicando as soluções 1 e 3 para resolver overflow
class FixedUltraPremiumBottomBar extends StatefulWidget {
  const FixedUltraPremiumBottomBar({
    Key? key,
    this.onTap,
    this.currentIndex = 2,
    this.fixVersion = OverflowFix.hybrid, // Versão da correção
  }) : super(key: key);

  final Function(int)? onTap;
  final int currentIndex;
  final OverflowFix fixVersion;

  @override
  State<FixedUltraPremiumBottomBar> createState() => _FixedUltraPremiumBottomBarState();
}

enum OverflowFix {
  smaller,  // Solução 1: Botões menores
  hybrid,   // Solução 3: Híbrida
  original, // Original para comparação
}

class _FixedUltraPremiumBottomBarState extends State<FixedUltraPremiumBottomBar>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late List<AnimationController> _itemControllers;

  final List<UltraBottomBarItem> _items = [
    UltraBottomBarItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Financeiro',
      route: '/wallet',
      color: const Color(0xFF10B981),
      gradient: const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF059669), Color(0xFF047857)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
    UltraBottomBarItem(
      icon: Icons.route_outlined,
      activeIcon: Icons.route_rounded,
      label: 'Viagens',
      route: '/historico',
      color: const Color(0xFF3B82F6),
      gradient: const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF2563EB), Color(0xFF1D4ED8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
    UltraBottomBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Início',
      route: '/home',
      color: const Color(0xFFFF6B35),
      gradient: const LinearGradient(
        colors: [Color(0xFFFF6B35), Color(0xFFFF5722), Color(0xFFE64A19)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
    UltraBottomBarItem(
      icon: Icons.local_fire_department_outlined,
      activeIcon: Icons.local_fire_department_rounded,
      label: 'Ofertas',
      route: '/promocoes',
      color: const Color(0xFFF59E0B),
      gradient: const LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFD97706), Color(0xFFB45309)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
    UltraBottomBarItem(
      icon: Icons.apps_outlined,
      activeIcon: Icons.apps_rounded,
      label: 'Mais',
      route: '/perfil',
      color: const Color(0xFF8B5CF6),
      gradient: const LinearGradient(
        colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED), Color(0xFF6D28D9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.5, 1.0],
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 100.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _itemControllers = List.generate(
      _items.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      ),
    );

    _slideController.forward();
    _pulseController.repeat();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _pulseController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleTap(int index) {
    if (index != widget.currentIndex) {
      HapticFeedback.lightImpact();
      
      _itemControllers[index].forward().then((_) {
        _itemControllers[index].reverse();
      });

      widget.onTap?.call(index);
    } else {
      HapticFeedback.selectionClick();
    }
  }

  // Configurações baseadas na versão da correção
  EdgeInsets get _containerMargin {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return const EdgeInsets.fromLTRB(12, 0, 12, 24); // Margem reduzida
      case OverflowFix.hybrid:
        return const EdgeInsets.fromLTRB(8, 0, 8, 28); // Margem mínima
      case OverflowFix.original:
        return const EdgeInsets.fromLTRB(16, 0, 16, 32); // Original
    }
  }

  double get _containerHeight {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return 72; // Altura reduzida
      case OverflowFix.hybrid:
        return 76; // Altura otimizada
      case OverflowFix.original:
        return 88; // Original
    }
  }

  EdgeInsets get _contentPadding {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return const EdgeInsets.symmetric(horizontal: 4, vertical: 8);
      case OverflowFix.hybrid:
        return const EdgeInsets.symmetric(horizontal: 2, vertical: 10);
      case OverflowFix.original:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 12);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Container(
            margin: _containerMargin,
            height: _containerHeight,
            child: Stack(
              children: [
                // Glow effect
                if (widget.currentIndex >= 0 && widget.currentIndex < _items.length)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(Radius.circular(36)),
                        boxShadow: [
                          BoxShadow(
                            color: _items[widget.currentIndex].color.withOpacity(0.3),
                            blurRadius: 40,
                            offset: const Offset(0, 8),
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                
                // Container principal
                GlassContainer(
                  intensity: GlassIntensity.strong,
                  borderRadius: const BorderRadius.all(Radius.circular(36)),
                  blur: 15.0,
                  gradient: LinearGradient(
                    colors: [
                      VelloTokensPremium.white.withOpacity(0.9),
                      VelloTokensPremium.white.withOpacity(0.7),
                      VelloTokensPremium.white.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shadows: [
                    BoxShadow(
                      color: VelloTokensPremium.slate900.withOpacity(0.1),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                      spreadRadius: 0,
                    ),
                  ],
                  child: Container(
                    padding: _contentPadding,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(_items.length, (index) {
                        return Expanded(
                          child: _FixedUltraBottomBarItem(
                            item: _items[index],
                            isActive: index == widget.currentIndex,
                            onTap: () => _handleTap(index),
                            animationController: _itemControllers[index],
                            pulseController: _pulseController,
                            fixVersion: widget.fixVersion,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FixedUltraBottomBarItem extends StatefulWidget {
  const _FixedUltraBottomBarItem({
    Key? key,
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.animationController,
    required this.pulseController,
    required this.fixVersion,
  }) : super(key: key);

  final UltraBottomBarItem item;
  final bool isActive;
  final VoidCallback onTap;
  final AnimationController animationController;
  final AnimationController pulseController;
  final OverflowFix fixVersion;

  @override
  State<_FixedUltraBottomBarItem> createState() => _FixedUltraBottomBarItemState();
}

class _FixedUltraBottomBarItemState extends State<_FixedUltraBottomBarItem>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: widget.animationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: widget.pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  // Configurações baseadas na versão da correção
  EdgeInsets get _itemMargin {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return const EdgeInsets.symmetric(horizontal: 1, vertical: 4);
      case OverflowFix.hybrid:
        return const EdgeInsets.symmetric(horizontal: 0.5, vertical: 3);
      case OverflowFix.original:
        return const EdgeInsets.symmetric(horizontal: 2, vertical: 6);
    }
  }

  double get _iconPadding {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return widget.isActive ? 6 : 5;
      case OverflowFix.hybrid:
        return widget.isActive ? 7 : 6;
      case OverflowFix.original:
        return widget.isActive ? 10 : 8;
    }
  }

  double get _iconSize {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return widget.isActive ? 20 : 18;
      case OverflowFix.hybrid:
        return widget.isActive ? 22 : 20;
      case OverflowFix.original:
        return widget.isActive ? 26 : 24;
    }
  }

  double get _fontSize {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return widget.isActive ? 9 : 8;
      case OverflowFix.hybrid:
        return widget.isActive ? 9.5 : 8.5;
      case OverflowFix.original:
        return widget.isActive ? 11 : 10;
    }
  }

  double get _spacingHeight {
    switch (widget.fixVersion) {
      case OverflowFix.smaller:
        return 3;
      case OverflowFix.hybrid:
        return 4;
      case OverflowFix.original:
        return 6;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.animationController,
        _hoverController,
        if (widget.isActive) widget.pulseController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isActive 
            ? _pulseAnimation.value * (1.0 - (_scaleAnimation.value - 1.0).abs())
            : 1.0 - (_scaleAnimation.value - 1.0).abs(),
          child: GestureDetector(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _isHovered = true),
            onTapUp: (_) => setState(() => _isHovered = false),
            onTapCancel: () => setState(() => _isHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              height: double.infinity,
              margin: _itemMargin,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(28)),
                gradient: widget.isActive ? widget.item.gradient : null,
                color: widget.isActive ? null : Colors.transparent,
                boxShadow: widget.isActive ? [
                  BoxShadow(
                    color: widget.item.color.withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                    spreadRadius: 0,
                  ),
                ] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Container do ícone
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    padding: EdgeInsets.all(_iconPadding),
                    decoration: widget.isActive 
                      ? BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.all(Radius.circular(_iconPadding + 8)),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        )
                      : BoxDecoration(
                          color: widget.item.color.withOpacity(_isHovered ? 0.15 : 0.1),
                          borderRadius: BorderRadius.all(Radius.circular(_iconPadding + 6)),
                        ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        widget.isActive ? widget.item.activeIcon : widget.item.icon,
                        key: ValueKey(widget.isActive),
                        size: _iconSize,
                        color: widget.isActive 
                          ? VelloTokensPremium.white
                          : widget.item.color,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: _spacingHeight),
                  
                  // Label
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    style: TextStyle(
                      color: widget.isActive 
                        ? VelloTokensPremium.white
                        : widget.item.color,
                      fontWeight: widget.isActive 
                        ? FontWeight.w700 
                        : FontWeight.w600,
                      fontSize: _fontSize,
                      letterSpacing: widget.fixVersion == OverflowFix.hybrid ? -0.1 : 0,
                      height: 1.1,
                    ),
                    child: Text(
                      widget.item.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Item da ultra premium bottom bar
class UltraBottomBarItem {
  const UltraBottomBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
    required this.color,
    required this.gradient,
    this.badgeCount = 0,
    this.showBadge = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  final Color color;
  final LinearGradient gradient;
  final int badgeCount;
  final bool showBadge;
}