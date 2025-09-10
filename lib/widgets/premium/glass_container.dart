import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🪟 Container com efeito glassmorphism premium
/// 🔧 Oferece diferentes intensidades e variações do efeito glass
/// ⚙️ Usado para HUDs, overlays e elementos flutuantes
/// ✅ Integração perfeita com mapas e backgrounds complexos
class GlassContainer extends StatelessWidget {
  /// 🧩 Widget filho do container
  final Widget child;
  /// 📏 Largura personalizada
  final double? width;
  /// 📏 Altura personalizada
  final double? height;
  /// 🔲 Border radius personalizado
  final BorderRadius? borderRadius;
  /// 👻 Opacidade do efeito glass
  final double opacity;
  /// 🌫️ Intensidade do blur
  final double blur;
  /// 🔲 Borda personalizada
  final Border? border;
  /// 📏 Padding interno
  final EdgeInsets? padding;
  /// 📏 Margem externa
  final EdgeInsets? margin;
  /// 🌈 Gradiente personalizado
  final Gradient? gradient;
  /// 🌟 Sombras personalizadas
  final List<BoxShadow>? shadows;
  /// ⚡ Intensidade do efeito glass
  final GlassIntensity intensity;

  /// 🔧 Construtor do GlassContainer
  const GlassContainer({
    Key? key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius,
    this.opacity = 0.1,
    this.blur = 10.0,
    this.border,
    this.padding,
    this.margin,
    this.gradient,
    this.shadows,
    this.intensity = GlassIntensity.medium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? VelloTokensPremium.radiusLG;
    final effectiveGradient = gradient ?? _getGradientForIntensity();
    final effectiveShadows = shadows ?? _getShadowsForIntensity();
    final effectiveBorder = border ?? _getBorderForIntensity();

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: effectiveBorderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: effectiveGradient,
              borderRadius: effectiveBorderRadius,
              border: effectiveBorder,
              boxShadow: effectiveShadows,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// 🌈 Obtém gradiente baseado na intensidade
  /// 🎨 Diferentes níveis de transparência
  Gradient _getGradientForIntensity() {
    switch (intensity) {
      case GlassIntensity.light:
        return LinearGradient(
          colors: [
            VelloTokensPremium.white.withOpacity(0.05),
            VelloTokensPremium.white.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case GlassIntensity.medium:
        return LinearGradient(
          colors: [
            VelloTokensPremium.white.withOpacity(0.1),
            VelloTokensPremium.white.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case GlassIntensity.strong:
        return LinearGradient(
          colors: [
            VelloTokensPremium.white.withOpacity(0.2),
            VelloTokensPremium.white.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case GlassIntensity.ultra:
        return LinearGradient(
          colors: [
            VelloTokensPremium.white.withOpacity(0.3),
            VelloTokensPremium.white.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  /// 🌟 Obtém sombras baseadas na intensidade
  /// 🔧 Diferentes níveis de elevação
  List<BoxShadow> _getShadowsForIntensity() {
    switch (intensity) {
      case GlassIntensity.light:
        return [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ];
      case GlassIntensity.medium:
        return [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ];
      case GlassIntensity.strong:
        return [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ];
      case GlassIntensity.ultra:
        return [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.15),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ];
    }
  }

  /// 🔲 Obtém borda baseada na intensidade
  /// 🎨 Diferentes níveis de contraste
  Border _getBorderForIntensity() {
    switch (intensity) {
      case GlassIntensity.light:
        return Border.all(
          color: VelloTokensPremium.white.withOpacity(0.1),
          width: 0.5,
        );
      case GlassIntensity.medium:
        return Border.all(
          color: VelloTokensPremium.white.withOpacity(0.15),
          width: 1,
        );
      case GlassIntensity.strong:
        return Border.all(
          color: VelloTokensPremium.white.withOpacity(0.2),
          width: 1.5,
        );
      case GlassIntensity.ultra:
        return Border.all(
          color: VelloTokensPremium.white.withOpacity(0.25),
          width: 2,
        );
    }
  }
}

/// ⚡ Enum para intensidade do efeito glass
/// 🔧 Define níveis pré-configurados
enum GlassIntensity {
  /// 🪶 Efeito sutil e leve
  light,
  /// 📋 Efeito médio (padrão)
  medium,
  /// 💪 Efeito forte e visível
  strong,
  /// 🔥 Efeito máximo e dramático
  ultra,
}

/// 🎯 Variações pré-configuradas do GlassContainer
/// 🔧 Factories para casos de uso comuns

/// 🗺️ Glass container para HUD de mapa
/// 🔧 Otimizado para sobreposição em mapas
class MapGlassHUD extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? width;
  final double? height;

  const MapGlassHUD({
    Key? key,
    required this.child,
    this.padding,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: width,
      height: height,
      intensity: GlassIntensity.medium,
      blur: 15.0,
      padding: padding ?? const EdgeInsets.all(VelloTokensPremium.spaceM),
      borderRadius: VelloTokensPremium.radiusMedium,
      child: child,
    );
  }
}

/// 📱 Glass container para modal/dialog
/// 🔧 Otimizado para sobreposições de tela cheia
class ModalGlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const ModalGlassContainer({
    Key? key,
    required this.child,
    this.padding,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        intensity: GlassIntensity.strong,
        blur: 20.0,
        padding: padding ?? const EdgeInsets.all(VelloTokensPremium.spaceL),
        borderRadius: VelloTokensPremium.radiusLarge,
        child: child,
      ),
    );
  }
}

/// 🎮 Glass container para controles flutuantes
/// 🔧 Otimizado para botões de ação flutuantes
class FloatingControlsGlass extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment alignment;
  final double spacing;

  const FloatingControlsGlass({
    Key? key,
    required this.children,
    this.alignment = MainAxisAlignment.spaceEvenly,
    this.spacing = VelloTokensPremium.spaceM,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      intensity: GlassIntensity.medium,
      blur: 12.0,
      padding: const EdgeInsets.symmetric(
        horizontal: VelloTokensPremium.spaceL,
        vertical: VelloTokensPremium.spaceM,
      ),
      borderRadius: BorderRadius.circular(50), // 🔴 Forma de pílula
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        children: children
            .expand((child) => [
                  child,
                  if (child != children.last) SizedBox(width: spacing),
                ])
            .toList(),
      ),
    );
  }
}

/// 📊 Glass container para informações/stats
/// 🔧 Otimizado para exibição de dados importantes
class InfoGlassPanel extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;
  final Color? accentColor;

  const InfoGlassPanel({
    Key? key,
    required this.title,
    required this.value,
    this.icon,
    this.accentColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColor ?? VelloTokensPremium.brandPrimary;

    return GlassContainer(
      intensity: GlassIntensity.light,
      blur: 8.0,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// 🎨 Ícone se fornecido
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.2),
                borderRadius: VelloTokensPremium.radiusSmall,
              ),
              child: Icon(
                icon,
                color: accent,
                size: 20,
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceS),
          ],
          /// 📝 Título
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: VelloTokensPremium.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          /// 💰 Valor principal
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: VelloTokensPremium.white,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}