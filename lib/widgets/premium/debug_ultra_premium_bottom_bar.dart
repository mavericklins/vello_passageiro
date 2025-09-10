import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import '../../theme/vello_tokens_premium.dart';
import 'glass_container.dart';

/// VERSÃO DEBUG da Ultra Premium Bottom Bar
/// Inclui logs detalhados para identificar problemas de overflow
class DebugUltraPremiumBottomBar extends StatefulWidget {
  const DebugUltraPremiumBottomBar({
    Key? key,
    this.onTap,
    this.currentIndex = 2,
    this.enableDebugging = true,
  }) : super(key: key);

  final Function(int)? onTap;
  final int currentIndex;
  final bool enableDebugging;

  @override
  State<DebugUltraPremiumBottomBar> createState() => _DebugUltraPremiumBottomBarState();
}

class _DebugUltraPremiumBottomBarState extends State<DebugUltraPremiumBottomBar>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late List<AnimationController> _itemControllers;

  // DEBUG: Variáveis para medir dimensões
  final GlobalKey _containerKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();
  double? _containerWidth;
  double? _containerHeight;
  double? _itemWidth;
  bool _hasOverflow = false;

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

    // DEBUG: Medir dimensões após o primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureDimensions();
    });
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

  // DEBUG: Função para medir dimensões e detectar overflow
  void _measureDimensions() {
    if (!widget.enableDebugging) return;

    final containerRenderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
    final contentRenderBox = _contentKey.currentContext?.findRenderObject() as RenderBox?;

    if (containerRenderBox != null && contentRenderBox != null) {
      _containerWidth = containerRenderBox.size.width;
      _containerHeight = containerRenderBox.size.height;
      
      // Calcular largura disponível para cada item
      final availableWidth = _containerWidth! - 32; // Subtraindo padding horizontal
      _itemWidth = availableWidth / _items.length;
      
      // Detectar overflow
      final minItemWidth = 60.0; // Largura mínima necessária por item
      _hasOverflow = _itemWidth! < minItemWidth;

      // DEBUG: Logs detalhados
      _debugPrint('=== ANÁLISE DE OVERFLOW ===');
      _debugPrint('Container Width: ${_containerWidth?.toStringAsFixed(1)}px');
      _debugPrint('Container Height: ${_containerHeight?.toStringAsFixed(1)}px');
      _debugPrint('Available Width: ${availableWidth.toStringAsFixed(1)}px');
      _debugPrint('Items Count: ${_items.length}');
      _debugPrint('Item Width: ${_itemWidth?.toStringAsFixed(1)}px');
      _debugPrint('Min Required Width: ${minItemWidth}px');
      _debugPrint('Has Overflow: $_hasOverflow');
      
      if (_hasOverflow) {
        _debugPrint('🚨 OVERFLOW DETECTADO!');
        _debugPrint('Sugestões:');
        _debugPrint('1. Reduzir número de itens para ${(availableWidth / minItemWidth).floor()}');
        _debugPrint('2. Diminuir padding/margins');
        _debugPrint('3. Reduzir tamanho dos ícones/texto');
        _debugPrint('4. Usar scroll horizontal');
      } else {
        _debugPrint('✅ Sem overflow detectado');
      }
      _debugPrint('=========================');

      // Forçar rebuild se necessário
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _debugPrint(String message) {
    if (widget.enableDebugging) {
      debugPrint('[DebugBottomBar] $message');
    }
  }

  void _handleTap(int index) {
    if (index != widget.currentIndex) {
      HapticFeedback.lightImpact();
      
      _itemControllers[index].forward().then((_) {
        _itemControllers[index].reverse();
      });

      widget.onTap?.call(index);
      
      _debugPrint('Tapped item $index: ${_items[index].label}');
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // DEBUG: Informações de debug na tela
              if (widget.enableDebugging && _containerWidth != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _hasOverflow ? Colors.red[100] : Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _hasOverflow ? Colors.red : Colors.green,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DEBUG INFO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _hasOverflow ? Colors.red[800] : Colors.green[800],
                        ),
                      ),
                      Text(
                        'Container: ${_containerWidth?.toInt()}x${_containerHeight?.toInt()}px',
                        style: const TextStyle(fontSize: 9),
                      ),
                      Text(
                        'Item Width: ${_itemWidth?.toInt()}px (Min: 60px)',
                        style: const TextStyle(fontSize: 9),
                      ),
                      Text(
                        _hasOverflow ? '🚨 OVERFLOW DETECTADO' : '✅ SEM OVERFLOW',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: _hasOverflow ? Colors.red[800] : Colors.green[800],
                        ),
                      ),
                    ],
                  ),
                ),

              // Container principal
              Container(
                key: _containerKey,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                height: 88,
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
                    
                    // Container com glassmorphism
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
                        key: _contentKey,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(_items.length, (index) {
                            return Expanded(
                              child: _DebugUltraBottomBarItem(
                                item: _items[index],
                                isActive: index == widget.currentIndex,
                                onTap: () => _handleTap(index),
                                animationController: _itemControllers[index],
                                pulseController: _pulseController,
                                enableDebugging: widget.enableDebugging,
                                itemIndex: index,
                                availableWidth: _itemWidth,
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// DEBUG: Item com informações detalhadas
class _DebugUltraBottomBarItem extends StatefulWidget {
  const _DebugUltraBottomBarItem({
    Key? key,
    required this.item,
    required this.isActive,
    required this.onTap,
    required this.animationController,
    required this.pulseController,
    required this.enableDebugging,
    required this.itemIndex,
    this.availableWidth,
  }) : super(key: key);

  final UltraBottomBarItem item;
  final bool isActive;
  final VoidCallback onTap;
  final AnimationController animationController;
  final AnimationController pulseController;
  final bool enableDebugging;
  final int itemIndex;
  final double? availableWidth;

  @override
  State<_DebugUltraBottomBarItem> createState() => _DebugUltraBottomBarItemState();
}

class _DebugUltraBottomBarItemState extends State<_DebugUltraBottomBarItem>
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
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(28)),
                gradient: widget.isActive ? widget.item.gradient : null,
                color: widget.isActive ? null : Colors.transparent,
                // DEBUG: Mostrar bordas se overflow
                border: widget.enableDebugging && widget.availableWidth != null && widget.availableWidth! < 60
                  ? Border.all(color: Colors.red, width: 2)
                  : null,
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
                    padding: EdgeInsets.all(widget.isActive ? 10 : 8),
                    decoration: widget.isActive 
                      ? BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: const BorderRadius.all(Radius.circular(20)),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        )
                      : BoxDecoration(
                          color: widget.item.color.withOpacity(_isHovered ? 0.15 : 0.1),
                          borderRadius: const BorderRadius.all(Radius.circular(18)),
                        ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        widget.isActive ? widget.item.activeIcon : widget.item.icon,
                        key: ValueKey(widget.isActive),
                        size: widget.isActive ? 26 : 24,
                        color: widget.isActive 
                          ? VelloTokensPremium.white
                          : widget.item.color,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 6),
                  
                  // Label
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    style: VelloTokensPremium.labelSmall.copyWith(
                      color: widget.isActive 
                        ? VelloTokensPremium.white
                        : widget.item.color,
                      fontWeight: widget.isActive 
                        ? FontWeight.w700 
                        : FontWeight.w600,
                      fontSize: widget.isActive ? 11 : 10,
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