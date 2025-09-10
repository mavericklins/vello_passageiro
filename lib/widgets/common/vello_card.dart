import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🎨 Tipos de card Vello Premium
/// 🔧 Define estilos visuais disponíveis
enum VelloCardType {
  /// 📋 Card padrão com elevação baixa
  standard,
  /// 🌟 Card elevado com sombra maior
  elevated,
  /// 🔲 Card com borda personalizada
  outlined,
  /// 🌈 Card com gradiente colorido
  gradient,
  /// 🪟 Card glass (efeito glassmorphism)
  glass,
}

/// 📋 Card padronizado do Vello Passageiro Premium
/// 🔧 Implementa design system consistente com glass effect
/// ⚙️ Suporta diferentes tipos, animações e interações
/// ✅ Componente base para layouts da aplicação
class VelloCard extends StatelessWidget {
  /// 🧩 Widget filho do card
  final Widget child;
  /// 🎨 Tipo visual do card
  final VelloCardType type;
  /// 📏 Padding interno (opcional)
  final EdgeInsetsGeometry? padding;
  /// 📏 Margem externa (opcional)
  final EdgeInsetsGeometry? margin;
  /// 🎯 Callback para interação
  final VoidCallback? onTap;
  /// 🎨 Cor de fundo personalizada
  final Color? backgroundColor;
  /// 🌟 Elevação personalizada
  final double? elevation;
  /// 🔲 Border radius personalizado
  final BorderRadius? borderRadius;
  /// 🌈 Gradiente personalizado
  final Gradient? gradient;
  /// 🔲 Borda personalizada
  final Border? border;
  /// 🪟 Se deve aplicar efeito glass
  final bool glass;

  /// 🔧 Construtor principal do VelloCard
  const VelloCard({
    Key? key,
    required this.child,
    this.type = VelloCardType.standard,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
    this.gradient,
    this.border,
    this.glass = false,
  }) : super(key: key);

  /// 📋 Factory para card padrão premium
  /// 🔧 Configuração básica mais usada
  const VelloCard.standard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
  }) : type = VelloCardType.standard,
       elevation = null,
       borderRadius = null,
       gradient = null,
       border = null,
       glass = false,
       super(key: key);

  /// 🌟 Factory para card elevado premium
  /// 🔧 Maior destaque com sombra
  const VelloCard.elevated({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.elevation = 4,
  }) : type = VelloCardType.elevated,
       borderRadius = null,
       gradient = null,
       border = null,
       glass = false,
       super(key: key);

  /// 🔲 Factory para card com borda premium
  /// 🔧 Estilo outline com borda personalizada
  const VelloCard.outlined({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.border,
  }) : type = VelloCardType.outlined,
       elevation = null,
       borderRadius = null,
       gradient = null,
       glass = false,
       super(key: key);

  /// 🌈 Factory para card com gradiente premium
  /// 🔧 Efeito colorido de fundo
  const VelloCard.gradient({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.gradient,
  }) : type = VelloCardType.gradient,
       backgroundColor = null,
       elevation = null,
       borderRadius = null,
       border = null,
       glass = false,
       super(key: key);

  /// 🪟 Factory para card glass (para HUD sobre mapa)
  /// 🔧 Efeito glassmorphism premium
  const VelloCard.glass({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  }) : type = VelloCardType.glass,
       backgroundColor = null,
       elevation = null,
       borderRadius = null,
       gradient = null,
       border = null,
       glass = true,
       super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBorderRadius = borderRadius ?? VelloTokensPremium.radiusLarge;
    final cardPadding = padding ?? const EdgeInsets.all(VelloTokensPremium.spaceM);
    final cardMargin = margin ?? EdgeInsets.zero;

    Widget cardContent = Container(
      padding: cardPadding,
      decoration: _getDecoration(theme),
      child: child,
    );

    /// 🪟 Aplica glass effect se necessário
    if (glass || type == VelloCardType.glass) {
      cardContent = ClipRRect(
        borderRadius: cardBorderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: cardPadding,
            decoration: _getGlassDecoration(theme),
            child: child,
          ),
        ),
      );
    }

    /// 🎯 Wrapper para interação se onTap definido
    if (onTap != null) {
      cardContent = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: cardBorderRadius,
          child: cardContent,
        ),
      );
    }

    /// 📦 Container final com margem
    return Container(
      margin: cardMargin,
      child: _wrapWithElevation(cardContent, cardBorderRadius, theme),
    );
  }

  /// 🌟 Wrapper para elevação se necessário
  /// 🔧 Aplica Material com sombra para cards elevados
  Widget _wrapWithElevation(Widget content, BorderRadius borderRadius, ThemeData theme) {
    if (type == VelloCardType.elevated && elevation != null && elevation! > 0) {
      return Material(
        elevation: elevation!,
        borderRadius: borderRadius,
        shadowColor: theme.colorScheme.shadow,
        surfaceTintColor: Colors.transparent,
        color: Colors.transparent,
        child: content,
      );
    }
    return content;
  }

  /// 🎨 Obtém decoração baseada no tipo
  /// 🔧 BoxDecoration específica para cada estilo
  BoxDecoration _getDecoration(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    
    switch (type) {
      case VelloCardType.standard:
        return BoxDecoration(
          color: backgroundColor ?? theme.colorScheme.surface,
          borderRadius: borderRadius ?? VelloTokensPremium.radiusLarge,
          boxShadow: VelloTokensPremium.elevationLow,
        );

      case VelloCardType.elevated:
        return BoxDecoration(
          color: backgroundColor ?? theme.colorScheme.surface,
          borderRadius: borderRadius ?? VelloTokensPremium.radiusLarge,
          boxShadow: VelloTokensPremium.elevationMedium,
        );

      case VelloCardType.outlined:
        return BoxDecoration(
          color: backgroundColor ?? theme.colorScheme.surface,
          borderRadius: borderRadius ?? VelloTokensPremium.radiusLarge,
          border: border ?? Border.all(
            color: theme.colorScheme.outline.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: VelloTokensPremium.elevationLow,
        );

      case VelloCardType.gradient:
        return BoxDecoration(
          gradient: gradient ?? LinearGradient(
            colors: [VelloTokensPremium.brandPrimary, VelloTokensPremium.brandPrimaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: borderRadius ?? VelloTokensPremium.radiusLarge,
          boxShadow: [
            BoxShadow(
              color: VelloTokensPremium.brandPrimary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        );

      case VelloCardType.glass:
        return _getGlassDecoration(theme);
    }
  }

  /// 🪟 Obtém decoração para efeito glass
  /// 🔧 Glassmorphism com blur e transparência
  BoxDecoration _getGlassDecoration(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    
    return BoxDecoration(
      color: isDark 
        ? VelloTokensPremium.glassBackgroundDark.withOpacity(0.85)
        : VelloTokensPremium.glassBackground.withOpacity(0.85),
      borderRadius: borderRadius ?? VelloTokensPremium.radiusLarge,
      border: Border.all(
        color: (isDark ? VelloTokensPremium.white : VelloTokensPremium.black).withOpacity(0.1),
        width: 1,
      ),
      boxShadow: VelloTokensPremium.elevationMedium,
    );
  }
}

/// 👤 Card específico premium para informações do passageiro
/// 🔧 Componente especializado com layout otimizado
/// ⚙️ Inclui ícone, título, subtítulo e ações
/// ✅ Design consistente para perfis e dados
class VelloPassengerCard extends StatelessWidget {
  /// 🏷️ Título principal do card
  final String title;
  /// 📝 Subtítulo/descrição (opcional)
  final String? subtitle;
  /// 🎨 Ícone principal (opcional)
  final IconData? icon;
  /// 🎨 Cor personalizada do ícone
  final Color? iconColor;
  /// 🎯 Callback para interação
  final VoidCallback? onTap;
  /// 🎯 Widget trailing (ações, setas, etc.)
  final Widget? trailing;
  /// 📏 Se deve mostrar divisor inferior
  final bool showDivider;
  /// 🎨 Tipo do card base
  final VelloCardType cardType;

  /// 🔧 Construtor do VelloPassengerCard
  const VelloPassengerCard({
    Key? key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.onTap,
    this.trailing,
    this.showDivider = false,
    this.cardType = VelloCardType.standard,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return VelloCard(
      type: cardType,
      onTap: onTap,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceL),
      child: Column(
        children: [
          /// 📋 Linha principal com conteúdo
          Row(
            children: [
              /// 🎨 Container do ícone se fornecido
              if (icon != null) ...[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    /// 🌈 Gradiente sutil para o ícone
                    gradient: LinearGradient(
                      colors: [
                        (iconColor ?? VelloTokensPremium.brandPrimary).withOpacity(0.15),
                        (iconColor ?? VelloTokensPremium.brandPrimary).withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: VelloTokensPremium.radiusMedium,
                    border: Border.all(
                      color: (iconColor ?? VelloTokensPremium.brandPrimary).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor ?? VelloTokensPremium.brandPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceM),
              ],
              /// 📝 Área de texto expandida
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🏷️ Título principal
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    /// 📝 Subtítulo se fornecido
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              /// 🎯 Widget trailing se fornecido
              if (trailing != null) ...[
                const SizedBox(width: VelloTokensPremium.spaceM),
                trailing!,
              ],
              /// ➡️ Seta indicativa se tem onTap
              if (onTap != null) ...[
                const SizedBox(width: VelloTokensPremium.spaceS),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.primary,
                    size: 16,
                  ),
                ),
              ],
            ],
          ),
          /// 📏 Divisor se habilitado
          if (showDivider) ...[
            const SizedBox(height: VelloTokensPremium.spaceL),
            Container(
              height: 1,
              decoration: BoxDecoration(
                /// 🌈 Gradiente para o divisor
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.outline.withOpacity(0),
                    theme.colorScheme.outline.withOpacity(0.5),
                    theme.colorScheme.outline.withOpacity(0),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}