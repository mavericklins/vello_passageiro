import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';

/// 🎯 TELA DE METAS DO USUÁRIO
/// Classe principal que exibe e gerencia as metas/objetivos do usuário
/// ✅ Funciona com animações suaves e interface premium
class MetasScreen extends StatefulWidget {
  const MetasScreen({super.key});

  @override
  State<MetasScreen> createState() => _MetasScreenState();
}

/// 🔧 ESTADO DA TELA DE METAS
/// Gerencia animações, dados das metas e interações do usuário
/// ⚠️ Importante: Controla animações e dispose de resources
class _MetasScreenState extends State<MetasScreen>
    with TickerProviderStateMixin {

  // 🎬 CONTROLADORES DE ANIMAÇÃO
  /// ✅ Controlador principal para fade in da tela
  late AnimationController _fadeController;
  /// ✅ Controlador para animações dos cards de meta
  late AnimationController _cardController;

  // 🎨 ANIMAÇÕES
  /// 📱 Animação de fade para entrada suave da tela
  late Animation<double> _fadeAnimation;
  /// 📱 Animação de escala para os cards das metas
  late Animation<double> _cardScaleAnimation;

  // 💾 DADOS DAS METAS
  /// 📋 Lista de metas do usuário com progresso e dados
  final List<Map<String, dynamic>> _metas = [
    {
      'id': 1,
      'titulo': 'Viagens do Mês',
      'descricao': 'Complete 20 viagens neste mês',
      'progresso': 12,
      'meta': 20,
      'icone': Icons.directions_car,
      'cor': VelloTokensPremium.brandPrimaryPrimary,
      'recompensa': 'R\$ 50 de desconto',
      'tipo': 'mensal',
      'dataLimite': DateTime(2024, 12, 31),
    },
    {
      'id': 2,
      'titulo': 'Economia Verde',
      'descricao': 'Use 10 veículos elétricos',
      'progresso': 6,
      'meta': 10,
      'icone': Icons.electric_car,
      'cor': VelloTokensPremium.brandPrimarySuccess,
      'recompensa': '100 Vello Points',
      'tipo': 'sustentabilidade',
      'dataLimite': DateTime(2024, 12, 31),
    },
    {
      'id': 3,
      'titulo': 'Avaliador Cinco Estrelas',
      'descricao': 'Mantenha avaliação 4.8+ por 30 dias',
      'progresso': 22,
      'meta': 30,
      'icone': Icons.star,
      'cor': VelloTokensPremium.brandPrimaryWarning,
      'recompensa': 'Status Premium+',
      'tipo': 'qualidade',
      'dataLimite': DateTime(2024, 12, 31),
    },
    {
      'id': 4,
      'titulo': 'Explorador da Cidade',
      'descricao': 'Visite 15 bairros diferentes',
      'progresso': 8,
      'meta': 15,
      'icone': Icons.explore,
      'cor': VelloTokensPremium.brandPrimarySecondary,
      'recompensa': 'Badge Especial',
      'tipo': 'descoberta',
      'dataLimite': DateTime(2024, 12, 31),
    },
  ];

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura todos os controladores e animações necessários
  /// ✅ Executa automaticamente ao carregar a tela
  @override
  void initState() {
    super.initState();

    // 🎬 Configuração do controlador de fade principal
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    // 🎬 Configuração do controlador de animações dos cards
    _cardController = AnimationController(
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

    // 🎨 Configuração da animação de escala dos cards (0.8 -> 1.0)
    _cardScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: VelloTokensPremium.curveSpring,
    ));

    // 🚀 Inicia as animações
    _fadeController.forward();
    _cardController.forward();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera todos os controladores para evitar memory leaks
  /// ⚠️ CRÍTICO: Sempre liberar recursos para evitar vazamento de memória
  @override
  void dispose() {
    _fadeController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói toda a interface da tela de metas com animações
  /// ✅ Retorna uma interface premium responsiva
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
                        // 🎯 Ícone da tela com gradiente premium
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientPrimary,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.flag,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📝 Título da tela
                        Text(
                          'Minhas Metas',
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

                // 📊 RESUMO DAS METAS
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                    child: _buildMetasResumo(),
                  ),
                ),

                // 🎯 LISTA DE METAS
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VelloTokensPremium.spaceLG,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final meta = _metas[index];
                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: VelloTokensPremium.spaceLG,
                          ),
                          child: _buildMetaCard(meta, index),
                        );
                      },
                      childCount: _metas.length,
                    ),
                  ),
                ),

                // 📏 Espaçamento final
                const SliverToBoxAdapter(
                  child: SizedBox(height: VelloTokensPremium.space6XL),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 📊 CONSTRUÇÃO DO RESUMO DAS METAS
  /// Cria card com estatísticas gerais das metas do usuário
  /// ✅ Retorna widget com dados resumidos e coloridos
  Widget _buildMetasResumo() {
    // 📊 Cálculos das estatísticas
    final metasConcluidas = _metas.where((meta) => meta['progresso'] >= meta['meta']).length;
    final metasAndamento = _metas.where((meta) => meta['progresso'] < meta['meta']).length;
    // ✅ CORREÇÃO: Converter fold para int explicitamente
    final progressoTotal = (_metas.fold<num>(0, (sum, meta) => sum + meta['progresso']) / 
                           _metas.fold<num>(0, (sum, meta) => sum + meta['meta'])).toInt();

    return GlassContainer(
      intensity: GlassIntensity.strong,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      child: Column(
        children: [
          // 🏆 Cabeçalho do resumo
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSunset,
                  borderRadius: VelloTokensPremium.radiusLG,
                  boxShadow: VelloTokensPremium.shadowBrandPrimary,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: VelloTokensPremium.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progresso Geral',
                      style: VelloTokensPremium.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Continue assim para conquistar todas as suas metas!',
                      style: VelloTokensPremium.bodyMedium.copyWith(
                        color: VelloTokensPremium.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: VelloTokensPremium.spaceXXL),

          // 📊 Estatísticas em grid
          Row(
            children: [
              // ✅ Metas concluídas
              Expanded(
                child: _buildResumoItem(
                  icon: Icons.check_circle,
                  titulo: 'Concluídas',
                  valor: '$metasConcluidas',
                  cor: VelloTokensPremium.brandPrimarySuccess,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // ⏳ Metas em andamento
              Expanded(
                child: _buildResumoItem(
                  icon: Icons.schedule,
                  titulo: 'Em Andamento',
                  valor: '$metasAndamento',
                  cor: VelloTokensPremium.brandPrimaryWarning,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // 📈 Progresso total
              Expanded(
                child: _buildResumoItem(
                  icon: Icons.trending_up,
                  titulo: 'Progresso',
                  valor: '${(progressoTotal * 100)}%',
                  cor: VelloTokensPremium.brandPrimaryPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 📊 CONSTRUÇÃO DE ITEM DO RESUMO
  /// Cria item individual das estatísticas do resumo
  /// ✅ Retorna widget compacto com ícone e dados
  /// @param icon Ícone do item
  /// @param titulo Título do item
  /// @param valor Valor do item
  /// @param cor Cor temática
  Widget _buildResumoItem({
    required IconData icon,
    required String titulo,
    required String valor,
    required Color cor,
  }) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cor.withOpacity(0.1),
            cor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: cor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // 🎨 Ícone colorido
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cor.withOpacity(0.2),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              icon,
              color: cor,
              size: 24,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          // 📊 Valor
          Text(
            valor,
            style: VelloTokensPremium.headlineMedium.copyWith(
              color: cor,
              fontWeight: FontWeight.w800,
            ),
          ),
          // 📝 Título
          Text(
            titulo,
            style: VelloTokensPremium.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 🎯 CONSTRUÇÃO DO CARD DE META
  /// Cria card individual para cada meta com progresso e detalhes
  /// ✅ Retorna widget animado com todas as informações da meta
  /// @param meta Dados da meta
  /// @param index Índice na lista (para animações)
  Widget _buildMetaCard(Map<String, dynamic> meta, int index) {
    // 📊 Cálculo da porcentagem de progresso
    final progressoPercent = (meta['progresso'] / meta['meta']).clamp(0.0, 1.0);
    final isConcluida = meta['progresso'] >= meta['meta'];

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 150)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: VelloTokensPremium.curveSpring,
      builder: (context, animation, child) {
        return Transform.scale(
          scale: animation,
          child: GlassContainer(
            intensity: GlassIntensity.medium,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏆 Cabeçalho da meta
                Row(
                  children: [
                    // 🎨 Ícone da meta com cor específica
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            meta['cor'],
                            meta['cor'].withOpacity(0.8),
                          ],
                        ),
                        borderRadius: VelloTokensPremium.radiusLG,
                        boxShadow: [
                          BoxShadow(
                            color: meta['cor'].withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        meta['icone'],
                        color: VelloTokensPremium.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceLG),
                    // 📝 Título e tipo da meta
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta['titulo'],
                            style: VelloTokensPremium.headlineSmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: VelloTokensPremium.spaceSM,
                              vertical: VelloTokensPremium.spaceXS,
                            ),
                            decoration: BoxDecoration(
                              color: meta['cor'].withOpacity(0.1),
                              borderRadius: VelloTokensPremium.radiusFull,
                              border: Border.all(
                                color: meta['cor'].withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              meta['tipo'].toString().toUpperCase(),
                              style: VelloTokensPremium.labelSmall.copyWith(
                                color: meta['cor'],
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ✅ Badge de conclusão (se aplicável)
                    if (isConcluida)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: VelloTokensPremium.gradientSuccess,
                          borderRadius: VelloTokensPremium.radiusFull,
                          boxShadow: VelloTokensPremium.shadowSM,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: VelloTokensPremium.white,
                          size: 20,
                        ),
                      ),
                  ],
                ),

                // ✅ CORREÇÃO: Usar VelloTokensPremium.spaceLG ao invés de caracteres não-ASCII
                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 📝 Descrição da meta
                Text(
                  meta['descricao'],
                  style: VelloTokensPremium.bodyLarge.copyWith(
                    color: VelloTokensPremium.textSecondary,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 📊 BARRA DE PROGRESSO ANIMADA
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progresso',
                          style: VelloTokensPremium.labelLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${meta['progresso']}/${meta['meta']}',
                          style: VelloTokensPremium.labelLarge.copyWith(
                            color: meta['cor'],
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: VelloTokensPremium.spaceMD),
                    // 📊 Container da barra de progresso
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: meta['cor'].withOpacity(0.1),
                        borderRadius: VelloTokensPremium.radiusFull,
                      ),
                      child: Stack(
                        children: [
                          // 📈 Barra de progresso preenchida
                          TweenAnimationBuilder<double>(
                            duration: Duration(milliseconds: 800 + (index * 200)),
                            tween: Tween(begin: 0.0, end: progressoPercent),
                            curve: VelloTokensPremium.curveDefault,
                            builder: (context, progress, child) {
                              return Container(
                                width: MediaQuery.of(context).size.width * progress,
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      meta['cor'],
                                      meta['cor'].withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: VelloTokensPremium.radiusFull,
                                  boxShadow: [
                                    BoxShadow(
                                      color: meta['cor'].withOpacity(0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VelloTokensPremium.spaceXS),
                    // 📊 Porcentagem
                    Text(
                      '${(progressoPercent * 100).toInt()}% completo',
                      style: VelloTokensPremium.bodySmall.copyWith(
                        color: meta['cor'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 🎁 SEÇÃO DE RECOMPENSA
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        VelloTokensPremium.brandPrimaryAccent.withOpacity(0.1),
                        VelloTokensPremium.brandPrimaryAccent.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: VelloTokensPremium.radiusLG,
                    border: Border.all(
                      color: VelloTokensPremium.brandPrimaryAccent.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // 🎁 Ícone da recompensa
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: VelloTokensPremium.brandPrimaryAccent.withOpacity(0.2),
                          borderRadius: VelloTokensPremium.radiusMD,
                        ),
                        child: const Icon(
                          Icons.card_giftcard,
                          color: VelloTokensPremium.brandPrimaryAccent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: VelloTokensPremium.spaceMD),
                      // 📝 Texto da recompensa
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recompensa',
                              style: VelloTokensPremium.labelMedium.copyWith(
                                color: VelloTokensPremium.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              meta['recompensa'],
                              style: VelloTokensPremium.bodyLarge.copyWith(
                                color: VelloTokensPremium.brandPrimaryAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 🕐 Data limite
                      if (meta['dataLimite'] != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Até',
                              style: VelloTokensPremium.labelSmall.copyWith(
                                color: VelloTokensPremium.textSecondary,
                              ),
                            ),
                            Text(
                              '${meta['dataLimite'].day}/${meta['dataLimite'].month}',
                              style: VelloTokensPremium.labelMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 🎯 BOTÃO DE AÇÃO
                if (isConcluida)
                  // ✅ Meta concluída - botão de reivindicar
                  PremiumButton(
                    text: 'Reivindicar Recompensa',
                    icon: Icons.card_giftcard,
                    variant: ButtonVariant.primary,
                    size: ButtonSize.large,
                    width: double.infinity,
                    onPressed: () {
                      _showRecompensaDialog(context, meta);
                    },
                  )
                else
                  // ⏳ Meta em andamento - botão informativo
                  PremiumButton(
                    text: 'Ver Progresso Detalhado',
                    icon: Icons.insights,
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    width: double.infinity,
                    onPressed: () {
                      _showProgressoDialog(context, meta);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 🎁 EXIBIÇÃO DO DIÁLOGO DE RECOMPENSA
  /// Mostra modal com informações sobre recompensa conquistada
  /// ✅ Funciona para metas concluídas
  /// @param context Contexto da aplicação
  /// @param meta Dados da meta concluída
  void _showRecompensaDialog(BuildContext context, Map<String, dynamic> meta) {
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
                // 🏆 Ícone de conquista
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSunset,
                    borderRadius: VelloTokensPremium.radiusFull,
                    boxShadow: VelloTokensPremium.shadowBrandPrimary,
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: VelloTokensPremium.white,
                    size: 48,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 🎉 Mensagem de parabéns
                Text(
                  'Parabéns!',
                  style: VelloTokensPremium.displaySmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: VelloTokensPremium.brandPrimaryAccent,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceMD),

                // 📝 Nome da meta concluída
                Text(
                  'Meta "${meta['titulo']}" concluída!',
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 🎁 Recompensa
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        VelloTokensPremium.brandPrimarySuccess.withOpacity(0.1),
                        VelloTokensPremium.brandPrimarySuccess.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: VelloTokensPremium.radiusLG,
                    border: Border.all(
                      color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.card_giftcard,
                        color: VelloTokensPremium.brandPrimarySuccess,
                        size: 32,
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceMD),
                      Text(
                        'Sua Recompensa',
                        style: VelloTokensPremium.labelLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        meta['recompensa'],
                        style: VelloTokensPremium.headlineSmall.copyWith(
                          color: VelloTokensPremium.brandPrimarySuccess,
                          fontWeight: FontWeight.w700,
                        ),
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
                        text: 'Fechar',
                        variant: ButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    Expanded(
                      child: PremiumButton(
                        text: 'Reivindicar',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          Navigator.of(context).pop();
                          // 🎉 Mostrar sucesso
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Recompensa reivindicada: ${meta['recompensa']}'),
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

  /// 📊 EXIBIÇÃO DO DIÁLOGO DE PROGRESSO
  /// Mostra modal com detalhes do progresso da meta
  /// ✅ Funciona para metas em andamento
  /// @param context Contexto da aplicação
  /// @param meta Dados da meta em progresso
  void _showProgressoDialog(BuildContext context, Map<String, dynamic> meta) {
    final progressoPercent = (meta['progresso'] / meta['meta']).clamp(0.0, 1.0);
    final restante = meta['meta'] - meta['progresso'];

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
                // 📊 Ícone de progresso
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        meta['cor'],
                        meta['cor'].withOpacity(0.8),
                      ],
                    ),
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: Icon(
                    meta['icone'],
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 📝 Título da meta
                Text(
                  meta['titulo'],
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 📊 Progresso detalhado
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    color: meta['cor'].withOpacity(0.05),
                    borderRadius: VelloTokensPremium.radiusLG,
                    border: Border.all(
                      color: meta['cor'].withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      // 📊 Progresso visual
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progresso Atual',
                            style: VelloTokensPremium.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${(progressoPercent * 100).toInt()}%',
                            style: VelloTokensPremium.labelLarge.copyWith(
                              color: meta['cor'],
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceMD),
                      // 📈 Barra de progresso grande
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: meta['cor'].withOpacity(0.1),
                          borderRadius: VelloTokensPremium.radiusFull,
                        ),
                        child: Stack(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * progressoPercent * 0.7,
                              height: 12,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    meta['cor'],
                                    meta['cor'].withOpacity(0.8),
                                  ],
                                ),
                                borderRadius: VelloTokensPremium.radiusFull,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceLG),
                      // 📊 Estatísticas
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '${meta['progresso']}',
                                  style: VelloTokensPremium.headlineMedium.copyWith(
                                    color: meta['cor'],
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Concluído',
                                  style: VelloTokensPremium.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '$restante',
                                  style: VelloTokensPremium.headlineMedium.copyWith(
                                    color: VelloTokensPremium.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Restante',
                                  style: VelloTokensPremium.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '${meta['meta']}',
                                  style: VelloTokensPremium.headlineMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Meta Total',
                                  style: VelloTokensPremium.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // ❌ Botão fechar
                PremiumButton(
                  text: 'Fechar',
                  variant: ButtonVariant.outline,
                  width: double.infinity,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}