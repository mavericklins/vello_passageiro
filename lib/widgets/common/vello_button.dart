import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🎨 Tipos de botão Vello Premium
/// 🔧 Define estilos visuais disponíveis
enum VelloButtonType {
  /// 🔵 Botão primário (cor da marca)
  primary,
  /// ⚪ Botão secundário (neutro)
  secondary,
  /// ✅ Botão de sucesso (verde)
  success,
  /// ⚠️ Botão de aviso (amarelo)
  warning,
  /// ❌ Botão de erro (vermelho)
  error,
  /// 👻 Botão fantasma (transparente)
  ghost,
  /// 🔲 Botão com borda
  outlined,
  /// 🔴 Botão de perigo (vermelho intenso)
  danger,
}

/// 📏 Tamanhos de botão Vello Premium
/// 🔧 Define dimensões pré-configuradas
enum VelloButtonSize {
  /// 📦 Pequeno (para espaços compactos)
  small,
  /// 📋 Médio (padrão)
  medium,
  /// 📄 Grande (destaque)
  large,
}

/// 🔄 Estados do botão Vello Premium
/// 🔧 Define comportamentos visuais dinâmicos
enum VelloButtonState {
  /// 😐 Estado normal
  normal,
  /// ⏳ Carregando (com spinner)
  loading,
  /// ✅ Sucesso (com ícone de check)
  success,
  /// ❌ Erro (com ícone de erro)
  error,
}

/// 🎯 Botão padronizado do Vello Passageiro Premium
/// 🔧 Implementa design system consistente com estados visuais
/// ⚙️ Suporta animações, haptic feedback e acessibilidade
/// ✅ Componente central da interface Vello
class VelloButton extends StatefulWidget {
  /// 📝 Texto do botão
  final String text;
  /// 🎯 Callback quando pressionado
  final VoidCallback? onPressed;
  /// 🎨 Tipo visual do botão
  final VelloButtonType type;
  /// 📏 Tamanho do botão
  final VelloButtonSize size;
  /// 🔄 Estado atual do botão
  final VelloButtonState state;
  /// 📱 Se ocupa largura completa
  final bool isFullWidth;
  /// 🎨 Ícone do botão (opcional)
  final IconData? icon;
  /// 🧩 Widget customizado (sobrepõe text e icon)
  final Widget? child;
  /// 📳 Se deve dar feedback háptico
  final bool hapticFeedback;
  /// 🎨 Cor de fundo personalizada
  final Color? backgroundColor;
  /// 🎨 Cor do texto personalizada
  final Color? color;
  /// 🔲 Border radius personalizado
  final BorderRadius? borderRadius;
  /// 🏷️ Label personalizada (widget)
  final Widget? label;

  /// 🔧 Construtor principal do VelloButton
  const VelloButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.type = VelloButtonType.primary,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : super(key: key);

  /// 🔵 Factory para botão primário (padrão)
  /// 🎯 Estilo principal da marca Vello
  const VelloButton.primary({
    Key? key,
    required this.text,
    this.onPressed,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : type = VelloButtonType.primary, super(key: key);

  /// ⚪ Factory para botão secundário
  /// 🔧 Estilo neutro para ações secundárias
  const VelloButton.secondary({
    Key? key,
    required this.text,
    this.onPressed,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : type = VelloButtonType.secondary, super(key: key);

  /// 🔲 Factory para botão com borda
  /// 🔧 Estilo outline para ações menos importantes
  const VelloButton.outlined({
    Key? key,
    required this.text,
    this.onPressed,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : type = VelloButtonType.outlined, super(key: key);

  /// 👻 Factory para botão fantasma
  /// 🔧 Estilo transparente para ações sutis
  const VelloButton.ghost({
    Key? key,
    required this.text,
    this.onPressed,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.icon,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : type = VelloButtonType.ghost, super(key: key);

  /// 🎨 Factory para botão com ícone
  /// 🔧 Combina ícone + texto automaticamente
  const VelloButton.icon({
    Key? key,
    required this.text,
    required this.icon,
    this.onPressed,
    this.size = VelloButtonSize.medium,
    this.state = VelloButtonState.normal,
    this.isFullWidth = false,
    this.child,
    this.hapticFeedback = true,
    this.backgroundColor,
    this.color,
    this.borderRadius,
    this.label,
  }) : type = VelloButtonType.primary, super(key: key);

  @override
  State<VelloButton> createState() => _VelloButtonState();
}

/// 🔧 Estado interno do VelloButton com animações
class _VelloButtonState extends State<VelloButton>
    with SingleTickerProviderStateMixin {
  /// 🎭 Controlador de animação para efeitos
  late AnimationController _animationController;
  /// 📈 Animação de escala para feedback tátil
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    /// 🎭 Configura animação de press
    _animationController = AnimationController(
      duration: VelloTokensPremium.animationFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,  // 📏 Reduz 5% quando pressionado
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    /// 🧹 Limpeza do controlador
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.isFullWidth ? double.infinity : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: _buildButton(context),
          );
        },
      ),
    );
  }

  /// 🏗️ Constrói o botão baseado no tipo
  /// 🔧 Factory method para diferentes estilos
  Widget _buildButton(BuildContext context) {
    final buttonStyle = _getButtonStyle(context);
    final content = _buildContent(context);

    Widget button;

    /// 🎨 Seleciona widget base pelo tipo
    switch (widget.type) {
      case VelloButtonType.primary:
      case VelloButtonType.success:
      case VelloButtonType.warning:
      case VelloButtonType.error:
      case VelloButtonType.danger:
        /// 🔵 ElevatedButton para tipos sólidos
        button = ElevatedButton(
          onPressed: _getOnPressed(),
          style: buttonStyle,
          child: content,
        );
        break;
      case VelloButtonType.secondary:
      case VelloButtonType.outlined:
        /// 🔲 OutlinedButton para tipos com borda
        button = OutlinedButton(
          onPressed: _getOnPressed(),
          style: buttonStyle,
          child: content,
        );
        break;
      case VelloButtonType.ghost:
        /// 👻 TextButton para tipo transparente
        button = TextButton(
          onPressed: _getOnPressed(),
          style: buttonStyle,
          child: content,
        );
        break;
    }

    /// 🎭 Wrapper para efeitos de animação
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      child: button,
    );
  }

  /// 🧩 Constrói conteúdo do botão baseado no estado
  /// 🔄 Alterna entre normal, loading, success, error
  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedSwitcher(
      duration: VelloTokensPremium.animationMedium,
      child: _buildContentByState(context, theme),
    );
  }

  /// 🔄 Widget de conteúdo baseado no estado atual
  /// 🎨 Diferentes layouts para cada estado
  Widget _buildContentByState(BuildContext context, ThemeData theme) {
    switch (widget.state) {
      case VelloButtonState.loading:
        /// ⏳ Estado de carregamento com spinner
        return SizedBox(
          key: const ValueKey('loading'),
          height: _getIconSize(),
          width: _getIconSize(),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(_getLoadingColor(theme)),
          ),
        );

      case VelloButtonState.success:
        /// ✅ Estado de sucesso com ícone
        return Row(
          key: const ValueKey('success'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: _getIconSize()),
            const SizedBox(width: VelloTokensPremium.spaceS),
            Text('Sucesso'),
          ],
        );

      case VelloButtonState.error:
        /// ❌ Estado de erro com ícone
        return Row(
          key: const ValueKey('error'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error, size: _getIconSize()),
            const SizedBox(width: VelloTokensPremium.spaceS),
            Text('Erro'),
          ],
        );

      case VelloButtonState.normal:
      default:
        /// 😐 Estado normal - prioriza child > ícone > texto
        if (widget.child != null) {
          return KeyedSubtree(
            key: const ValueKey('custom'),
            child: widget.child!,
          );
        }

        if (widget.icon != null) {
          /// 🎨 Layout com ícone + texto
          return Row(
            key: const ValueKey('icon'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: _getIconSize()),
              const SizedBox(width: VelloTokensPremium.spaceS),
              Text(widget.text),
            ],
          );
        }

        /// 📝 Layout apenas com texto
        return KeyedSubtree(
          key: const ValueKey('text'),
          child: Text(widget.text),
        );
    }
  }

  /// 🎯 Obtém callback processado para onPressed
  /// 🔧 Adiciona haptic feedback e valida estados
  VoidCallback? _getOnPressed() {
    /// 🚫 Desabilita se carregando
    if (widget.state == VelloButtonState.loading) return null;
    /// 🚫 Desabilita se não tem callback
    if (widget.onPressed == null) return null;

    return () {
      /// 📳 Feedback háptico se habilitado
      if (widget.hapticFeedback) {
        HapticFeedback.lightImpact();
      }
      /// 🎯 Chama callback original
      widget.onPressed!();
    };
  }

  /// 🎨 Obtém estilo completo do botão
  /// 🔧 Combina cores, padding, forma e animações
  ButtonStyle _getButtonStyle(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _getColors(theme);
    final padding = _getPadding();
    final textStyle = _getTextStyle();

    return ButtonStyle(
      /// 🎨 Cor de fundo com estados
      backgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.disabled)) {
          return theme.colorScheme.surfaceVariant;
        }
        if (states.contains(MaterialState.pressed)) {
          return colors['backgroundPressed'];
        }
        return widget.backgroundColor ?? colors['background'];
      }),
      /// 🎨 Cor do texto com estados
      foregroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.disabled)) {
          return theme.colorScheme.onSurfaceVariant;
        }
        return colors['foreground'];
      }),
      /// 🔲 Borda se necessária
      side: _needsBorder()
          ? MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.disabled)) {
                return BorderSide(color: theme.colorScheme.outline, width: 1);
              }
              return BorderSide(color: colors['border']!, width: 1);
            })
          : null,
      /// 📏 Padding baseado no tamanho
      padding: MaterialStateProperty.all(padding),
      /// 🔲 Forma com border radius
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(borderRadius: _getBorderRadius()),
      ),
      /// 🌟 Elevação com estados
      elevation: _getElevation(),
      /// 📝 Estilo do texto
      textStyle: MaterialStateProperty.all(textStyle),
      /// 📏 Tamanho mínimo
      minimumSize: MaterialStateProperty.all(_getMinimumSize()),
      /// ⏱️ Duração da animação
      animationDuration: VelloTokensPremium.animationMedium,
    );
  }

  /// 🎨 Obtém mapa de cores baseado no tipo
  /// 🔧 Paleta específica para cada estilo
  Map<String, Color> _getColors(ThemeData theme) {
    switch (widget.type) {
      case VelloButtonType.primary:
        return {
          'background': VelloTokensPremium.brandPrimary,
          'backgroundPressed': VelloTokensPremium.brandPrimaryDark,
          'foreground': VelloTokensPremium.white,
          'border': VelloTokensPremium.brandPrimary,
        };
      case VelloButtonType.secondary:
        return {
          'background': VelloTokensPremium.gray200,
          'backgroundPressed': VelloTokensPremium.gray300,
          'foreground': VelloTokensPremium.textSecondary,
          'border': VelloTokensPremium.gray200,
        };
      case VelloButtonType.success:
        return {
          'background': VelloTokensPremium.success,
          'backgroundPressed': VelloTokensPremium.successDark,
          'foreground': VelloTokensPremium.white,
          'border': VelloTokensPremium.success,
        };
      case VelloButtonType.warning:
        return {
          'background': VelloTokensPremium.warning,
          'backgroundPressed': VelloTokensPremium.warningDark,
          'foreground': VelloTokensPremium.white,
          'border': VelloTokensPremium.warning,
        };
      case VelloButtonType.error:
        return {
          'background': VelloTokensPremium.danger,
          'backgroundPressed': VelloTokensPremium.dangerDark,
          'foreground': VelloTokensPremium.white,
          'border': VelloTokensPremium.danger,
        };
      case VelloButtonType.ghost:
        return {
          'background': Colors.transparent,
          'backgroundPressed': theme.colorScheme.primary.withOpacity(0.08),
          'foreground': theme.colorScheme.primary,
          'border': Colors.transparent,
        };
      case VelloButtonType.outlined:
        return {
          'background': Colors.transparent,
          'backgroundPressed': theme.colorScheme.surfaceVariant,
          'foreground': theme.colorScheme.onSurface,
          'border': theme.colorScheme.outline,
        };
      case VelloButtonType.danger:
        return {
          'background': VelloTokensPremium.danger,
          'backgroundPressed': VelloTokensPremium.dangerDark,
          'foreground': VelloTokensPremium.white,
          'border': VelloTokensPremium.danger,
        };
    }
  }

  /// 🔲 Verifica se tipo precisa de borda
  /// 🔧 Helper para lógica de estilização
  bool _needsBorder() {
    return widget.type == VelloButtonType.secondary ||
           widget.type == VelloButtonType.outlined;
  }

  /// 🔲 Obtém border radius baseado no tamanho
  /// 📏 Raios proporcionais ao tamanho do botão
  BorderRadius _getBorderRadius() {
    return widget.borderRadius ?? 
      switch (widget.size) {
        VelloButtonSize.small => VelloTokensPremium.radiusSmall,
        VelloButtonSize.medium => VelloTokensPremium.radiusMedium,
        VelloButtonSize.large => VelloTokensPremium.radiusLarge,
      };
  }

  /// 📏 Obtém padding baseado no tamanho
  /// 🔧 Espaçamento interno proporcional
  EdgeInsetsGeometry _getPadding() {
    switch (widget.size) {
      case VelloButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceM, vertical: VelloTokensPremium.spaceS);
      case VelloButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceL, vertical: VelloTokensPremium.spaceM);
      case VelloButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceXL, vertical: VelloTokensPremium.spaceL);
    }
  }

  /// 📝 Obtém estilo do texto baseado no tamanho
  /// 🔧 Tipografia proporcional ao botão
  TextStyle _getTextStyle() {
    switch (widget.size) {
      case VelloButtonSize.small:
        return const TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
      case VelloButtonSize.medium:
        return const TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
      case VelloButtonSize.large:
        return const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    }
  }

  /// 📏 Obtém tamanho mínimo baseado no tamanho
  /// 🔧 Garantia de área tocável adequada
  Size _getMinimumSize() {
    switch (widget.size) {
      case VelloButtonSize.small:
        return const Size(64, 36);
      case VelloButtonSize.medium:
        return const Size(64, VelloTokensPremium.minTouchTarget);
      case VelloButtonSize.large:
        return const Size(64, 56);
    }
  }

  /// 🌟 Obtém elevação baseada no tipo
  /// 🔧 Sombras apropriadas para cada estilo
  MaterialStateProperty<double?> _getElevation() {
    /// 🚫 Tipos planos sem elevação
    if (widget.type == VelloButtonType.ghost ||
        widget.type == VelloButtonType.secondary ||
        widget.type == VelloButtonType.outlined) {
      return MaterialStateProperty.all(0);
    }

    /// 🌟 Elevação dinâmica baseada em estados
    return MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.pressed)) return 1;
      if (states.contains(MaterialState.hovered)) return 4;
      if (states.contains(MaterialState.disabled)) return 0;
      return 2;
    });
  }

  /// 📏 Obtém tamanho dos ícones baseado no tamanho do botão
  /// 🔧 Ícones proporcionais ao botão
  double _getIconSize() {
    switch (widget.size) {
      case VelloButtonSize.small:
        return 16;
      case VelloButtonSize.medium:
        return 18;
      case VelloButtonSize.large:
        return 20;
    }
  }

  /// 🎨 Obtém cor do spinner de loading
  /// 🔧 Cor apropriada para cada tipo de botão
  Color _getLoadingColor(ThemeData theme) {
    switch (widget.type) {
      case VelloButtonType.primary:
      case VelloButtonType.success:
      case VelloButtonType.warning:
      case VelloButtonType.error:
      case VelloButtonType.danger:
        return VelloTokensPremium.white;
      case VelloButtonType.secondary:
      case VelloButtonType.ghost:
      case VelloButtonType.outlined:
        return theme.colorScheme.primary;
    }
  }
}