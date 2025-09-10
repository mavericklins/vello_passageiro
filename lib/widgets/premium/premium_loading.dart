import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// ⏳ Indicadores de carregamento premium com animações avançadas
/// 🔧 Diferentes estilos para contextos diversos
/// ⚙️ Animações fluidas e feedback visual elegante
/// ✅ Consistente com design system premium

/// 🌟 Loading principal do Vello com logo animada
/// 🔧 Usado em splash screens e carregamentos importantes
class PremiumLoading extends StatefulWidget {
  /// 📝 Texto de carregamento (opcional)
  final String? message;
  /// 📏 Tamanho do indicador
  final double size;
  /// 🎨 Cor personalizada
  final Color? color;
  /// 🔄 Tipo de animação
  final PremiumLoadingType type;
  /// 🌟 Se deve aplicar efeito de brilho
  final bool glowEffect;

  /// 🔧 Construtor do PremiumLoading
  const PremiumLoading({
    Key? key,
    this.message,
    this.size = 60.0,
    this.color,
    this.type = PremiumLoadingType.velloLogo,
    this.glowEffect = true,
  }) : super(key: key);

  /// 🎨 Factory para loading com logo Vello
  /// 🔧 Estilo padrão da marca
  const PremiumLoading.velloLogo({
    Key? key,
    this.message,
    this.size = 60.0,
    this.glowEffect = true,
  }) : type = PremiumLoadingType.velloLogo,
       color = null,
       super(key: key);

  /// 🔮 Factory para loading holográfico
  /// 🔧 Efeito futurista e premium
  const PremiumLoading.holographic({
    Key? key,
    this.message,
    this.size = 60.0,
  }) : type = PremiumLoadingType.holographic,
       color = null,
       glowEffect = true,
       super(key: key);

  /// 💫 Factory para loading com partículas
  /// 🔧 Efeito de partículas flutuantes
  const PremiumLoading.particles({
    Key? key,
    this.message,
    this.size = 60.0,
    this.color,
  }) : type = PremiumLoadingType.particles,
       glowEffect = true,
       super(key: key);

  @override
  State<PremiumLoading> createState() => _PremiumLoadingState();
}

/// 🔧 Estado interno do loading premium
class _PremiumLoadingState extends State<PremiumLoading>
    with TickerProviderStateMixin {
  /// 🎭 Controladores de animação
  late AnimationController _rotationController;
  late AnimationController _scaleController;
  late AnimationController _glowController;
  late AnimationController _particleController;

  /// 📈 Animações
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _particleAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa controladores
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    /// 📈 Configura animações
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particleController,
      curve: Curves.linear,
    ));

    /// ▶️ Inicia animações
    _rotationController.repeat();
    _scaleController.repeat(reverse: true);
    if (widget.glowEffect) {
      _glowController.repeat(reverse: true);
    }
    if (widget.type == PremiumLoadingType.particles) {
      _particleController.repeat();
    }
  }

  @override
  void dispose() {
    /// 🧹 Limpeza dos controladores
    _rotationController.dispose();
    _scaleController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// ⏳ Indicador principal
          AnimatedBuilder(
            animation: Listenable.merge([
              _rotationAnimation,
              _scaleAnimation,
              _glowAnimation,
              _particleAnimation,
            ]),
            builder: (context, child) {
              return _buildLoadingIndicator();
            },
          ),
          
          /// 📝 Mensagem se fornecida
          if (widget.message != null) ...[
            const SizedBox(height: VelloTokensPremium.spaceL),
            Text(
              widget.message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: VelloTokensPremium.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  /// 🏗️ Constrói indicador baseado no tipo
  /// 🎨 Diferentes estilos de loading
  Widget _buildLoadingIndicator() {
    switch (widget.type) {
      case PremiumLoadingType.velloLogo:
        return _buildVelloLogoLoading();
      case PremiumLoadingType.holographic:
        return _buildHolographicLoading();
      case PremiumLoadingType.particles:
        return _buildParticlesLoading();
      case PremiumLoadingType.pulse:
        return _buildPulseLoading();
      case PremiumLoadingType.orbit:
        return _buildOrbitLoading();
    }
  }

  /// 🎨 Loading com logo Vello animada
  /// 🔧 Rotação suave com efeito de brilho
  Widget _buildVelloLogoLoading() {
    return Transform.rotate(
      angle: _rotationAnimation.value * 2 * 3.14159,
      child: Transform.scale(
        scale: _scaleAnimation.value * 0.2 + 0.9, // Scale sutil
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.size * 0.3),
            /// 🌟 Sombra de brilho se habilitado
            boxShadow: widget.glowEffect ? [
              BoxShadow(
                color: (widget.color ?? VelloTokensPremium.brandPrimary)
                    .withOpacity(0.4 * _glowAnimation.value),
                blurRadius: 20 * _glowAnimation.value,
                spreadRadius: 3 * _glowAnimation.value,
              ),
            ] : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.size * 0.3),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color ?? VelloTokensPremium.brandPrimary,
                    (widget.color ?? VelloTokensPremium.brandPrimary).withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.navigation,
                color: VelloTokensPremium.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔮 Loading holográfico com cores animadas
  /// 🌈 Gradiente que muda de cor continuamente
  Widget _buildHolographicLoading() {
    return Transform.rotate(
      angle: _rotationAnimation.value * 2 * 3.14159,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [
              HSVColor.fromAHSV(1.0, (_rotationAnimation.value * 360) % 360, 1.0, 1.0).toColor(),
              HSVColor.fromAHSV(1.0, ((_rotationAnimation.value * 360) + 120) % 360, 1.0, 1.0).toColor(),
              HSVColor.fromAHSV(1.0, ((_rotationAnimation.value * 360) + 240) % 360, 1.0, 1.0).toColor(),
              HSVColor.fromAHSV(1.0, (_rotationAnimation.value * 360) % 360, 1.0, 1.0).toColor(),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: VelloTokensPremium.brandPrimary.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: VelloTokensPremium.white,
          ),
          child: const Icon(
            Icons.auto_awesome,
            color: VelloTokensPremium.brandPrimary,
          ),
        ),
      ),
    );
  }

  /// 💫 Loading com partículas flutuantes
  /// ⭐ Múltiplos pontos orbitando o centro
  Widget _buildParticlesLoading() {
    return SizedBox(
      width: widget.size * 1.5,
      height: widget.size * 1.5,
      child: Stack(
        children: List.generate(6, (index) {
          final angle = (index * 60.0 + _particleAnimation.value * 360) * 3.14159 / 180;
          final radius = widget.size * 0.4;
          final x = radius * math.cos(angle);
          final y = radius * math.sin(angle);
          
          return Transform.translate(
            offset: Offset(x, y),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (widget.color ?? VelloTokensPremium.brandPrimary)
                    .withOpacity(0.8),
                boxShadow: [
                  BoxShadow(
                    color: (widget.color ?? VelloTokensPremium.brandPrimary)
                        .withOpacity(0.4),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  /// 💓 Loading com pulsação
  /// 📈 Escala que cresce e diminui suavemente
  Widget _buildPulseLoading() {
    return Transform.scale(
      scale: _scaleAnimation.value,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color ?? VelloTokensPremium.brandPrimary,
          boxShadow: widget.glowEffect ? [
            BoxShadow(
              color: (widget.color ?? VelloTokensPremium.brandPrimary)
                  .withOpacity(0.4 * _glowAnimation.value),
              blurRadius: 15 * _glowAnimation.value,
              spreadRadius: 3 * _glowAnimation.value,
            ),
          ] : null,
        ),
        child: const Icon(
          Icons.favorite,
          color: VelloTokensPremium.white,
        ),
      ),
    );
  }

  /// 🌍 Loading orbital com múltiplos anéis
  /// 🔄 Anéis concêntricos rotacionando
  Widget _buildOrbitLoading() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          /// 🔄 Anel externo
          Transform.rotate(
            angle: _rotationAnimation.value * 2 * 3.14159,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (widget.color ?? VelloTokensPremium.brandPrimary)
                      .withOpacity(0.3),
                  width: 2,
                ),
              ),
            ),
          ),
          /// 🔄 Anel interno (rotação oposta)
          Transform.rotate(
            angle: -_rotationAnimation.value * 3 * 3.14159,
            child: Container(
              width: widget.size * 0.7,
              height: widget.size * 0.7,
              margin: EdgeInsets.all(widget.size * 0.15),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.color ?? VelloTokensPremium.brandPrimary,
                  width: 3,
                ),
              ),
            ),
          ),
          /// 🎯 Centro
          Container(
            width: widget.size * 0.3,
            height: widget.size * 0.3,
            margin: EdgeInsets.all(widget.size * 0.35),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color ?? VelloTokensPremium.brandPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 🎨 Tipos de loading premium disponíveis
/// 🔧 Diferentes estilos de animação
enum PremiumLoadingType {
  /// 🎨 Logo Vello rotacionando
  velloLogo,
  /// 🔮 Efeito holográfico
  holographic,
  /// 💫 Partículas orbitais
  particles,
  /// 💓 Pulsação suave
  pulse,
  /// 🌍 Anéis orbitais
  orbit,
}

/// 📱 Loading overlay para tela cheia
/// 🔧 Sobreposição premium com blur de fundo
class PremiumLoadingOverlay extends StatelessWidget {
  final String? message;
  final PremiumLoadingType type;
  final Color? backgroundColor;

  const PremiumLoadingOverlay({
    Key? key,
    this.message,
    this.type = PremiumLoadingType.velloLogo,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: (backgroundColor ?? VelloTokensPremium.black).withOpacity(0.7),
      child: PremiumLoading(
        message: message,
        type: type,
        size: 80,
      ),
    );
  }
}

/// 📐 Import para cálculos matemáticos
import 'dart:math' as math;