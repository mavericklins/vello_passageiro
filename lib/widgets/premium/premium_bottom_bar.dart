import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';
import 'glass_container.dart';

/// 📱 Bottom bar premium com design glassmorphism
/// 🔧 Navegação principal do aplicativo com efeitos visuais
/// ⚙️ Suporta múltiplos estilos e animações
/// ✅ Integração perfeita com design system premium
class PremiumBottomBar extends StatefulWidget {
  /// 📋 Lista de itens da navegação
  final List<PremiumBottomBarItem> items;
  /// 🎯 Índice do item selecionado
  final int currentIndex;
  /// 🔄 Callback quando item é selecionado
  final Function(int) onTap;
  /// 🎨 Estilo visual da bottom bar
  final PremiumBottomBarStyle style;
  /// 🌟 Se deve aplicar efeito glass
  final bool glassEffect;
  /// 📏 Altura personalizada
  final double? height;
  /// 🎨 Cor de fundo personalizada
  final Color? backgroundColor;
  /// 🌈 Gradiente personalizado
  final Gradient? gradient;
  /// 📳 Se deve dar feedback háptico
  final bool hapticFeedback;

  /// 🔧 Construtor do PremiumBottomBar
  const PremiumBottomBar({
    Key? key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.style = PremiumBottomBarStyle.glass,
    this.glassEffect = true,
    this.height,
    this.backgroundColor,
    this.gradient,
    this.hapticFeedback = true,
  }) : super(key: key);

  /// 🪟 Factory para bottom bar glass
  /// 🔧 Estilo glassmorphism premium
  const PremiumBottomBar.glass({
    Key? key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.height,
    this.hapticFeedback = true,
  }) : style = PremiumBottomBarStyle.glass,
       glassEffect = true,
       backgroundColor = null,
       gradient = null,
       super(key: key);

  /// 🌈 Factory para bottom bar com gradiente
  /// 🔧 Efeito colorido premium
  const PremiumBottomBar.gradient({
    Key? key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.gradient,
    this.height,
    this.hapticFeedback = true,
  }) : style = PremiumBottomBarStyle.gradient,
       glassEffect = false,
       backgroundColor = null,
       super(key: key);

  @override
  State<PremiumBottomBar> createState() => _PremiumBottomBarState();
}

/// 🔧 Estado interno da bottom bar premium
class _PremiumBottomBarState extends State<PremiumBottomBar>
    with TickerProviderStateMixin {
  /// 🎭 Controlador da animação de seleção
  late AnimationController _selectionController;
  /// 📈 Animação de escala para item selecionado
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa animação de seleção
    _selectionController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _selectionController,
      curve: Curves.elasticOut,
    ));

    /// ▶️ Inicia animação inicial
    _selectionController.forward();
  }

  @override
  void didUpdateWidget(PremiumBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    /// 🔄 Anima quando índice muda
    if (oldWidget.currentIndex != widget.currentIndex) {
      _selectionController.reset();
      _selectionController.forward();
    }
  }

  @override
  void dispose() {
    /// 🧹 Limpeza do controlador
    _selectionController.dispose();
    super.dispose();
  }

  /// 🎨 Obtém gradiente baseado no estilo
  /// 🌈 Diferentes gradientes para cada estilo
  Gradient _getGradient() {
    if (widget.gradient != null) return widget.gradient!;

    switch (widget.style) {
      case PremiumBottomBarStyle.glass:
        return LinearGradient(
          colors: [
            VelloTokensPremium.white.withOpacity(0.1),
            VelloTokensPremium.white.withOpacity(0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );

      case PremiumBottomBarStyle.gradient:
        return LinearGradient(
          colors: [
            VelloTokensPremium.brandPrimary.withOpacity(0.9),
            VelloTokensPremium.brandPrimaryDark.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

      case PremiumBottomBarStyle.solid:
        return LinearGradient(
          colors: [
            widget.backgroundColor ?? VelloTokensPremium.white,
            widget.backgroundColor ?? VelloTokensPremium.white,
          ],
        );
    }
  }

  /// 🎯 Processa tap no item
  /// 📳 Adiciona feedback háptico se habilitado
  void _handleTap(int index) {
    if (widget.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    widget.onTap(index);
  }

  /// 🧱 Constrói item individual da bottom bar
  /// 🎨 Design premium com animações
  Widget _buildItem(PremiumBottomBarItem item, int index) {
    final isSelected = index == widget.currentIndex;
    final theme = Theme.of(context);

    return Expanded(
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return GestureDetector(
            onTap: () => _handleTap(index),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  /// 🎨 Container do ícone com animação
                  Transform.scale(
                    scale: isSelected ? _scaleAnimation.value : 1.0,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        /// 🎨 Fundo para item selecionado
                        color: isSelected
                            ? (item.activeColor ?? VelloTokensPremium.brandPrimary)
                                .withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        /// 🔲 Borda sutil para selecionado
                        border: isSelected
                            ? Border.all(
                                color: (item.activeColor ?? VelloTokensPremium.brandPrimary)
                                    .withOpacity(0.3),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Icon(
                        /// 🎯 Ícone ativo ou inativo
                        isSelected ? (item.activeIcon ?? item.icon) : item.icon,
                        color: isSelected
                            ? (item.activeColor ?? VelloTokensPremium.brandPrimary)
                            : (item.inactiveColor ?? VelloTokensPremium.textSecondary),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  /// 📝 Label do item
                  Text(
                    item.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isSelected
                          ? (item.activeColor ?? VelloTokensPremium.brandPrimary)
                          : (item.inactiveColor ?? VelloTokensPremium.textSecondary),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final barHeight = widget.height ?? 80.0;

    return Container(
      height: barHeight + MediaQuery.of(context).padding.bottom,
      child: Stack(
        children: [
          /// 🪟 Container principal com efeito glass ou gradiente
          if (widget.glassEffect && widget.style == PremiumBottomBarStyle.glass)
            Positioned.fill(
              child: GlassContainer(
                intensity: GlassIntensity.medium,
                blur: 20.0,
                padding: EdgeInsets.zero,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: Container(),
              ),
            )
          else
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: _getGradient(),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  /// 🌟 Sombra sutil para elevação
                  boxShadow: [
                    BoxShadow(
                      color: VelloTokensPremium.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
              ),
            ),

          /// 📱 Conteúdo da bottom bar
          Positioned.fill(
            child: SafeArea(
              child: Container(
                height: barHeight,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: widget.items
                      .asMap()
                      .entries
                      .map((entry) => _buildItem(entry.value, entry.key))
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 📋 Item da bottom bar premium
/// 🔧 Configuração completa de um item de navegação
class PremiumBottomBarItem {
  /// 🎨 Ícone principal
  final IconData icon;
  /// 🎯 Ícone quando ativo (opcional)
  final IconData? activeIcon;
  /// 📝 Label do item
  final String label;
  /// 🎨 Cor quando ativo
  final Color? activeColor;
  /// 🎨 Cor quando inativo
  final Color? inactiveColor;
  /// 🏷️ Badge de notificação (opcional)
  final String? badge;

  /// 🔧 Construtor do PremiumBottomBarItem
  const PremiumBottomBarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.activeColor,
    this.inactiveColor,
    this.badge,
  });
}

/// 🎨 Estilos disponíveis para bottom bar
/// 🔧 Diferentes temas visuais
enum PremiumBottomBarStyle {
  /// 🪟 Efeito glassmorphism
  glass,
  /// 🌈 Gradiente colorido
  gradient,
  /// 🔳 Cor sólida
  solid,
}

/// 🎯 Bottom bar premium com navegação rápida
/// 🔧 Configuração padrão para casos comuns
class QuickPremiumBottomBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const QuickPremiumBottomBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PremiumBottomBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        /// 🏠 Home
        PremiumBottomBarItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Início',
        ),
        /// 🗺️ Mapa
        PremiumBottomBarItem(
          icon: Icons.map_outlined,
          activeIcon: Icons.map,
          label: 'Mapa',
        ),
        /// 📋 Viagens
        PremiumBottomBarItem(
          icon: Icons.directions_car_outlined,
          activeIcon: Icons.directions_car,
          label: 'Viagens',
        ),
        /// 💰 Carteira
        PremiumBottomBarItem(
          icon: Icons.account_balance_wallet_outlined,
          activeIcon: Icons.account_balance_wallet,
          label: 'Carteira',
        ),
        /// 👤 Perfil
        PremiumBottomBarItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Perfil',
        ),
      ],
    );
  }
}