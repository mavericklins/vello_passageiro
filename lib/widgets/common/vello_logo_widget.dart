import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🎨 Widget personalizado moderno da logo Vello
/// 🔧 Usa a imagem assets/logo.png com efeitos visuais premium
/// ⚙️ Suporta diferentes tamanhos, animações e estilos
/// ✅ Componente reutilizável para toda a aplicação
class VelloLogoWidget extends StatefulWidget {
  /// 📏 Tamanho da logo em pixels
  final double size;
  /// 📝 Se deve mostrar texto "Vello" abaixo da logo
  final bool showText;
  /// 🎨 Estilo personalizado do texto (opcional)
  final TextStyle? textStyle;
  /// 🌟 Se deve aplicar efeito de brilho/glow
  final bool glowEffect;
  /// 🎭 Se deve animar a entrada da logo
  final bool animated;

  /// 🔧 Construtor do VelloLogoWidget
  const VelloLogoWidget({
    Key? key,
    this.size = 80,
    this.showText = true,
    this.textStyle,
    this.glowEffect = false,
    this.animated = false,
  }) : super(key: key);

  @override
  State<VelloLogoWidget> createState() => _VelloLogoWidgetState();
}

/// 🔧 Estado interno do widget da logo com animações
class _VelloLogoWidgetState extends State<VelloLogoWidget>
    with SingleTickerProviderStateMixin {
  /// 🎭 Controlador principal de animação
  late AnimationController _animationController;
  /// 📈 Animação de escala (zoom in)
  late Animation<double> _scaleAnimation;
  /// 🔄 Animação de rotação sutil
  late Animation<double> _rotateAnimation;
  /// 🌟 Animação do efeito glow
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    /// 🎭 Configura animações apenas se habilitadas
    if (widget.animated) {
      _animationController = AnimationController(
        duration: const Duration(seconds: 3),
        vsync: this,
      );

      /// 📈 Animação de escala com efeito elástico
      _scaleAnimation = Tween<double>(
        begin: 0.8,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ));

      /// 🔄 Animação de rotação sutil para entrada
      _rotateAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
      ));

      /// 🌟 Animação do efeito glow pulsante
      _glowAnimation = Tween<double>(
        begin: 0.3,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));

      /// ▶️ Inicia animação
      _animationController.forward();
    } else {
      /// 🚫 Animações desabilitadas - valores fixos
      _animationController = AnimationController(vsync: this);
      _scaleAnimation = AlwaysStoppedAnimation(1.0);
      _rotateAnimation = AlwaysStoppedAnimation(0.0);
      _glowAnimation = AlwaysStoppedAnimation(1.0);
    }
  }

  @override
  void dispose() {
    /// 🧹 Limpeza do controlador de animação
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🎨 Logo com efeitos visuais
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotateAnimation.value * 0.1, // ↻ Rotação sutil (0.1 rad)
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.size * 0.2),
                    /// 🌟 Sombras para efeito glow se habilitado
                    boxShadow: widget.glowEffect ? [
                      BoxShadow(
                        color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(
                          0.4 * _glowAnimation.value
                        ),
                        blurRadius: 20 * _glowAnimation.value,
                        spreadRadius: 2 * _glowAnimation.value,
                      ),
                      BoxShadow(
                        color: VelloTokensPremium.brandPrimarySecondary.withOpacity(
                          0.2 * _glowAnimation.value
                        ),
                        blurRadius: 40 * _glowAnimation.value,
                        spreadRadius: 4 * _glowAnimation.value,
                      ),
                    ] : [
                      /// 🌫️ Sombra padrão sutil
                      BoxShadow(
                        color: VelloTokensPremium.slate900.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.size * 0.2),
                    child: Container(
                      decoration: BoxDecoration(
                        /// 🎨 Gradiente para efeito premium se glow ativo
                        gradient: widget.glowEffect 
                          ? LinearGradient(
                              colors: [
                                VelloTokensPremium.white,
                                VelloTokensPremium.slate50,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                        color: widget.glowEffect ? null : VelloTokensPremium.white,
                      ),
                      padding: EdgeInsets.all(widget.size * 0.1),
                      child: Image.asset(
                        'assets/logo.png',
                        width: widget.size * 0.8,
                        height: widget.size * 0.8,
                        fit: BoxFit.contain,
                        /// 🚨 Fallback se imagem não carregar
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: VelloTokensPremium.gradientPrimary,
                              borderRadius: BorderRadius.circular(widget.size * 0.15),
                            ),
                            child: Icon(
                              Icons.navigation,
                              color: VelloTokensPremium.white,
                              size: widget.size * 0.5,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            /// 📝 Texto "Vello" se habilitado
            if (widget.showText) ...[
              SizedBox(height: widget.size * 0.15),
              Text(
                'Vello',
                style: widget.textStyle ?? VelloTokensPremium.displayMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VelloTokensPremium.brandPrimarySecondary,
                  letterSpacing: -0.5,  // 📏 Spacing ajustado para elegância
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// 📱 Versão compacta da logo para uso em AppBars
/// 🔧 Layout horizontal otimizado para barras superiores
/// ⚙️ Tamanho reduzido e sem animações por padrão
class VelloLogoCompact extends StatelessWidget {
  /// 📏 Tamanho da logo compacta
  final double size;
  /// 📝 Se deve mostrar texto ao lado
  final bool showText;

  /// 🔧 Construtor do VelloLogoCompact
  const VelloLogoCompact({
    Key? key,
    this.size = 32,
    this.showText = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        /// 🎨 Container da logo compacta
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.2),
            /// 🌟 Sombra sutil para destaque
            boxShadow: [
              BoxShadow(
                color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.2),
            child: Container(
              color: VelloTokensPremium.white,
              padding: EdgeInsets.all(size * 0.15),
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.contain,
                /// 🚨 Fallback com ícone se imagem falhar
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: VelloTokensPremium.gradientPrimary,
                      borderRadius: BorderRadius.circular(size * 0.1),
                    ),
                    child: Icon(
                      Icons.navigation,
                      color: VelloTokensPremium.white,
                      size: size * 0.6,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        /// 📝 Texto "Vello" ao lado se habilitado
        if (showText) ...[
          const SizedBox(width: 8),
          Text(
            'Vello',
            style: VelloTokensPremium.headlineMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: VelloTokensPremium.brandPrimarySecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// 🚀 Logo animada para splash screen
/// 🔧 Versão especial com animações elaboradas
/// ⚙️ Usada em telas de carregamento e inicialização
class VelloLogoSplash extends StatefulWidget {
  /// 📏 Tamanho da logo no splash
  final double size;
  /// 🎯 Callback quando animação completa
  final VoidCallback? onAnimationComplete;

  /// 🔧 Construtor do VelloLogoSplash
  const VelloLogoSplash({
    Key? key,
    this.size = 120,
    this.onAnimationComplete,
  }) : super(key: key);

  @override
  State<VelloLogoSplash> createState() => _VelloLogoSplashState();
}

/// 🔧 Estado da logo splash com animações complexas
class _VelloLogoSplashState extends State<VelloLogoSplash>
    with TickerProviderStateMixin {
  /// 🎭 Controlador principal da animação
  late AnimationController _mainController;
  /// 🎭 Controlador da pulsação contínua
  late AnimationController _pulseController;
  /// 📈 Animação de escala de entrada
  late Animation<double> _scaleAnimation;
  /// 👻 Animação de fade in
  late Animation<double> _fadeAnimation;
  /// 💓 Animação de pulsação
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    /// 🎭 Configura controladores com durações diferentes
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    /// 📈 Animação de entrada com efeito elástico
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    /// 👻 Animação de fade suave
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
    ));

    /// 💓 Animação de pulsação contínua
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    /// ▶️ Inicia sequência de animações
    _startAnimation();
  }

  /// 🎬 Sequência de animações do splash
  /// ⏱️ Coordena timing de diferentes efeitos
  void _startAnimation() async {
    /// ⏳ Delay inicial para suspense
    await Future.delayed(const Duration(milliseconds: 300));
    _mainController.forward();
    
    /// 💓 Inicia pulsação após entrada
    await Future.delayed(const Duration(milliseconds: 800));
    _pulseController.repeat(reverse: true);
    
    /// ✅ Chama callback após animação completa
    await Future.delayed(const Duration(milliseconds: 1000));
    widget.onAnimationComplete?.call();
  }

  @override
  void dispose() {
    /// 🧹 Limpeza dos controladores
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _pulseController]),
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            /// 🔢 Combina escalas de entrada e pulsação
            scale: _scaleAnimation.value * _pulseAnimation.value,
            child: VelloLogoWidget(
              size: widget.size,
              showText: true,
              glowEffect: true,  // 🌟 Ativa efeito glow para splash
              textStyle: VelloTokensPremium.displayLarge.copyWith(
                color: VelloTokensPremium.brandPrimarySecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      },
    );
  }
}