import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';

/// 🎁 TELA DE PROMOÇÕES E CUPONS
/// Classe principal que gerencia ofertas especiais e cupons de desconto
/// ✅ Funciona com animações premium, cupons ativos e ofertas personalizadas
class PromocoesScreen extends StatefulWidget {
  const PromocoesScreen({super.key});

  @override
  State<PromocoesScreen> createState() => _PromocoesScreenState();
}

/// 🔧 ESTADO DA TELA DE PROMOÇÕES
/// Gerencia animações e interações da interface de ofertas
/// ⚠️ Importante: Controla múltiplos controllers de animação
class _PromocoesScreenState extends State<PromocoesScreen>
    with TickerProviderStateMixin {
  
  // 🎬 CONTROLADORES DE ANIMAÇÃO
  /// ✅ Controlador para fade in geral da tela
  late AnimationController _fadeController;
  /// ✅ Controlador para slide das promoções principais
  late AnimationController _slideController;
  
  // 🎨 ANIMAÇÕES
  /// 📱 Animação de fade para entrada suave
  late Animation<double> _fadeAnimation;
  /// 📱 Animação de slide para cards de promoção
  late Animation<Offset> _slideAnimation;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura todos os controladores e animações necessários
  /// ✅ Executa automaticamente ao carregar a tela
  @override
  void initState() {
    super.initState();
    
    // 🎬 Configuração do controlador de fade
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );
    
    // 🎬 Configuração do controlador de slide
    _slideController = AnimationController(
      duration: VelloTokensPremium.animationSlow,
      vsync: this,
    );
    
    // 🎨 Configuração da animação de fade (0.0 -> 1.0)
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));
    
    // 🎨 Configuração da animação de slide (vertical)
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: VelloTokensPremium.curveSpring,
    ));
    
    // 🚀 Iniciar todas as animações
    _fadeController.forward();
    _slideController.forward();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera todos os controladores de animação
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa de promoções com animações
  /// ✅ Retorna interface premium com ofertas e cupons
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // 🏠 APP BAR PREMIUM
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        // 🎁 Ícone da tela com gradiente sunset
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientSunset,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.local_offer,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📝 Título da tela
                        Text(
                          'Promoções Ativas',
                          style: VelloTokensPremium.headlineLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    centerTitle: false,
                    showShadow: true,
                  ),
                ),
                
                // 📱 CONTEÚDO PRINCIPAL DA TELA
                SliverPadding(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 🎁 PROMOÇÃO PRINCIPAL PREMIUM COM ANIMAÇÃO
                      SlideTransition(
                        position: _slideAnimation,
                        child: GlassContainer(
                          intensity: GlassIntensity.strong,
                          padding: EdgeInsets.zero,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: VelloTokensPremium.gradientSuccess,
                              borderRadius: VelloTokensPremium.radiusXL,
                              boxShadow: VelloTokensPremium.shadowBrandSecondary,
                            ),
                            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 🏷️ CABEÇALHO DA OFERTA
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(VelloTokensPremium.spaceSM),
                                      decoration: BoxDecoration(
                                        color: VelloTokensPremium.white.withOpacity(0.2),
                                        borderRadius: VelloTokensPremium.radiusMD,
                                      ),
                                      child: const Icon(
                                        Icons.local_offer,
                                        color: VelloTokensPremium.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: VelloTokensPremium.spaceMD),
                                    Text(
                                      'OFERTA ESPECIAL',
                                      style: VelloTokensPremium.labelLarge.copyWith(
                                        color: VelloTokensPremium.white,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: VelloTokensPremium.spaceXL),
                                // 🎯 DESTAQUE DA OFERTA
                                Text(
                                  '50% OFF',
                                  style: VelloTokensPremium.displayLarge.copyWith(
                                    color: VelloTokensPremium.white,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                  ),
                                ),
                                Text(
                                  'na sua próxima viagem',
                                  style: VelloTokensPremium.headlineSmall.copyWith(
                                    color: VelloTokensPremium.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: VelloTokensPremium.spaceXXL),
                                // 📅 INFORMAÇÕES E AÇÃO
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // 📅 Data de validade
                                          Text(
                                            'Válido até 31/01/2024',
                                            style: VelloTokensPremium.bodyMedium.copyWith(
                                              color: VelloTokensPremium.white.withOpacity(0.8),
                                            ),
                                          ),
                                          const SizedBox(height: VelloTokensPremium.spaceXS),
                                          // 🎟️ Código da promoção
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: VelloTokensPremium.spaceMD,
                                              vertical: VelloTokensPremium.spaceXS,
                                            ),
                                            decoration: BoxDecoration(
                                              color: VelloTokensPremium.white.withOpacity(0.2),
                                              borderRadius: VelloTokensPremium.radiusFull,
                                            ),
                                            child: Text(
                                              'Código: PREMIUM50',
                                              style: VelloTokensPremium.labelSmall.copyWith(
                                                color: VelloTokensPremium.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // ✅ Botão usar promoção
                                    PremiumButton(
                                      text: 'Usar Agora',
                                      variant: ButtonVariant.outline,
                                      size: ButtonSize.medium,
                                      onPressed: () {
                                        _showUsePromoDialog(context, '50% OFF');
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // 🎟️ SEÇÃO DE CUPONS PREMIUM
                      Text(
                        'Meus Cupons',
                        style: VelloTokensPremium.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceLG),

                      // 📋 LISTA DE CUPONS DINÂMICA
                      ...List.generate(4, (index) {
                        // 🎟️ DADOS DOS CUPONS
                        final List<Map<String, dynamic>> cupons = [
                          {
                            'code': 'PRIMEIRA10',
                            'title': '10% de desconto',
                            'subtitle': 'Para primeira viagem',
                            'expiry': 'Expira em 15 dias',
                            'color': VelloTokensPremium.brandPrimaryPrimary,
                            'isActive': true,
                          },
                          {
                            'code': 'FIDELIDADE20',
                            'title': '20% de desconto',
                            'subtitle': 'Cliente fidelidade',
                            'expiry': 'Expira em 30 dias',
                            'color': VelloTokensPremium.brandPrimaryWarning,
                            'isActive': true,
                          },
                          {
                            'code': 'WEEKEND15',
                            'title': '15% de desconto',
                            'subtitle': 'Viagens de fim de semana',
                            'expiry': 'Expira em 7 dias',
                            'color': VelloTokensPremium.brandPrimarySecondary,
                            'isActive': true,
                          },
                          {
                            'code': 'PROMO5',
                            'title': 'R\$ 5,00 OFF',
                            'subtitle': 'Viagem mínima R\$ 20,00',
                            'expiry': 'Expirado',
                            'color': VelloTokensPremium.slate400,
                            'isActive': false,
                          },
                        ];

                        final cupom = cupons[index];

                        // 🎯 CARD DE CUPOM ANIMADO
                        return TweenAnimationBuilder<double>(
                          duration: Duration(milliseconds: 400 + (index * 150)),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: VelloTokensPremium.curveDefault,
                          builder: (context, animation, child) {
                            return Transform.scale(
                              scale: animation,
                              child: Container(
                                margin: const EdgeInsets.only(
                                  bottom: VelloTokensPremium.spaceLG,
                                ),
                                child: GlassContainer(
                                  intensity: cupom['isActive'] 
                                    ? GlassIntensity.medium 
                                    : GlassIntensity.light,
                                  padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
                                  child: Row(
                                    children: [
                                      // 🎨 ÍCONE DO CUPOM
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          gradient: cupom['isActive']
                                            ? LinearGradient(
                                                colors: [
                                                  (cupom['color'] as Color).withOpacity(0.2),
                                                  (cupom['color'] as Color).withOpacity(0.05),
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              )
                                            : null,
                                          color: cupom['isActive'] 
                                            ? null 
                                            : VelloTokensPremium.slate100,
                                          borderRadius: VelloTokensPremium.radiusLG,
                                          border: Border.all(
                                            color: (cupom['color'] as Color).withOpacity(
                                              cupom['isActive'] ? 0.3 : 0.1,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          cupom['isActive'] 
                                            ? Icons.local_offer 
                                            : Icons.local_offer_outlined,
                                          color: cupom['color'] as Color,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: VelloTokensPremium.spaceXL),
                                      // 📝 INFORMAÇÕES DO CUPOM
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // 🎟️ Código do cupom
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: VelloTokensPremium.spaceMD,
                                                vertical: VelloTokensPremium.spaceXS,
                                              ),
                                              decoration: BoxDecoration(
                                                color: (cupom['color'] as Color).withOpacity(
                                                  cupom['isActive'] ? 0.1 : 0.05,
                                                ),
                                                borderRadius: VelloTokensPremium.radiusMD,
                                                border: Border.all(
                                                  color: (cupom['color'] as Color).withOpacity(
                                                    cupom['isActive'] ? 0.3 : 0.1,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                cupom['code'] as String,
                                                style: VelloTokensPremium.labelSmall.copyWith(
                                                  color: cupom['color'] as Color,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: VelloTokensPremium.spaceMD),
                                            // 📝 Título do cupom
                                            Text(
                                              cupom['title'] as String,
                                              style: VelloTokensPremium.headlineSmall.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: cupom['isActive'] 
                                                  ? VelloTokensPremium.textPrimary 
                                                  : VelloTokensPremium.textTertiary,
                                              ),
                                            ),
                                            const SizedBox(height: VelloTokensPremium.spaceXS),
                                            // 📄 Subtítulo do cupom
                                            Text(
                                              cupom['subtitle'] as String,
                                              style: VelloTokensPremium.bodyMedium.copyWith(
                                                color: cupom['isActive'] 
                                                  ? VelloTokensPremium.textSecondary 
                                                  : VelloTokensPremium.slate400,
                                              ),
                                            ),
                                            const SizedBox(height: VelloTokensPremium.spaceMD),
                                            // 📅 Data de expiração
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: VelloTokensPremium.spaceSM,
                                                vertical: VelloTokensPremium.spaceXS,
                                              ),
                                              decoration: BoxDecoration(
                                                color: cupom['isActive']
                                                  ? VelloTokensPremium.brandPrimaryWarning.withOpacity(0.1)
                                                  : VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
                                                borderRadius: VelloTokensPremium.radiusFull,
                                              ),
                                              child: Text(
                                                cupom['expiry'] as String,
                                                style: VelloTokensPremium.labelSmall.copyWith(
                                                  color: cupom['isActive'] 
                                                    ? VelloTokensPremium.brandPrimaryWarning 
                                                    : VelloTokensPremium.brandPrimaryError,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // ✅ BOTÃO USAR (APENAS SE ATIVO)
                                      if (cupom['isActive'])
                                        PremiumButton(
                                          text: 'Usar',
                                          variant: ButtonVariant.outline,
                                          size: ButtonSize.small,
                                          onPressed: () {
                                            _showUsePromoDialog(context, cupom['title'] as String);
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      const SizedBox(height: VelloTokensPremium.space6XL),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🎁 EXIBIÇÃO DO DIÁLOGO USAR PROMOÇÃO
  /// Mostra modal com confirmação de uso de cupom/promoção
  /// ✅ Funciona com feedback visual e instruções
  /// @param context Contexto da aplicação
  /// @param promoTitle Título da promoção/cupom
  void _showUsePromoDialog(BuildContext context, String promoTitle) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🎁 Ícone da promoção
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSuccess,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.local_offer,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXL),
                
                // 📝 Título da promoção
                Text(
                  'Usar Promoção',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // 🎯 Nome da promoção específica
                Text(
                  promoTitle,
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    color: VelloTokensPremium.brandPrimarySuccess,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // ℹ️ Instruções de uso
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusLG,
                    border: Border.all(
                      color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.info,
                        color: VelloTokensPremium.brandPrimarySecondary,
                        size: 24,
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceMD),
                      Text(
                        'Esta promoção será aplicada automaticamente na sua próxima corrida.',
                        style: VelloTokensPremium.bodyMedium.copyWith(
                          color: VelloTokensPremium.brandPrimarySecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXXL),
                
                // 🎯 Botões de ação
                Row(
                  children: [
                    Expanded(
                      child: PremiumButton(
                        text: 'Cancelar',
                        variant: ButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    Expanded(
                      child: PremiumButton(
                        text: 'Confirmar',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          Navigator.of(context).pop();
                          // ✅ Confirmação de ativação
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Promoção "$promoTitle" ativada!'),
                              backgroundColor: VelloTokensPremium.brandPrimarySuccess,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: VelloTokensPremium.radiusLG,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}