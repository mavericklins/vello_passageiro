// Dashboard de Analytics com Machine Learning do aplicativo Vello
// Esta tela apresenta análises avançadas usando inteligência artificial
// Funcionalidades principais:
// - Métricas principais em tempo real
// - Análise de demanda com gráficos interativos
// - Predições baseadas em ML para futuras demandas
// - Detecção automática de anomalias
// - Recomendações inteligentes geradas por IA
// - Interface premium com animações e efeitos visuais

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../services/ml_analytics_service.dart';
import '../../models/analytics_models.dart';

/// Classe principal do dashboard de analytics com ML
/// StatefulWidget porque gerencia múltiplos estados dinâmicos e animações
/// Implementa análises em tempo real com inteligência artificial
class MLAnalyticsDashboardScreen extends StatefulWidget {
  const MLAnalyticsDashboardScreen({super.key});

  @override
  State<MLAnalyticsDashboardScreen> createState() => _MLAnalyticsDashboardScreenState();
}

/// Estado interno do dashboard de ML Analytics
/// Implementa TickerProviderStateMixin para múltiplas animações simultâneas
/// Gerencia carregamento de dados, animações e interações do usuário
class _MLAnalyticsDashboardScreenState extends State<MLAnalyticsDashboardScreen>
    with TickerProviderStateMixin {
  
  /// CONTROLADORES DE ANIMAÇÃO
  /// Gerenciam diferentes tipos de animações para uma UX premium
  
  /// Controlador de animação de fade-in geral da tela
  /// Usado para entrada suave de todos os elementos
  late AnimationController _fadeController;
  
  /// Controlador específico para animações de gráficos e charts
  /// Permite entrada sequencial e mais elaborada dos elementos visuais
  late AnimationController _chartController;
  
  /// Animação de fade-in aplicada a toda a tela
  /// Transição suave de opacidade 0.0 → 1.0
  late Animation<double> _fadeAnimation;
  
  /// Animação específica para gráficos com curva mais dinâmica
  /// Usada em métricas, charts e elementos interativos
  late Animation<double> _chartAnimation;

  /// SERVIÇOS E DADOS
  
  /// Serviço responsável por buscar dados de analytics via ML
  /// Conecta com APIs de machine learning e processa dados
  final MLAnalyticsService _analyticsService = MLAnalyticsService();

  /// Dados completos do dashboard carregados via API
  /// Contém métricas, análises, predições e recomendações
  /// null enquanto dados não forem carregados
  AnalyticsDashboardData? _dashboardData;
  
  /// Indica se está carregando dados da API
  /// Controla exibição de loading states e bloqueio de interações
  bool _isLoading = true;
  
  /// Mensagem de erro caso o carregamento falhe
  /// null se não houve erro, string com erro caso contrário
  String? _errorMessage;
  
  /// Timeframe selecionado para análise dos dados
  /// Opções: '24h', '7d', '30d' - afeta todas as consultas
  String _selectedTimeframe = '24h';

  /// MÉTODO DE INICIALIZAÇÃO DO ESTADO
  /// Executado uma única vez quando a tela é criada
  /// Configura animações e inicia carregamento de dados
  @override
  void initState() {
    super.initState();

    /// Inicializa controlador de fade-in com duração média
    /// VelloTokensPremium.animationMedium = duração padrão da marca
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this, // this funciona por causa do TickerProviderStateMixin
    );

    /// Inicializa controlador de gráficos com animação mais lenta
    /// VelloTokensPremium.animationSlow = duração para elementos complexos
    _chartController = AnimationController(
      duration: VelloTokensPremium.animationSlow,
      vsync: this,
    );

    /// Configura animação de fade-in com curva padrão da marca
    _fadeAnimation = Tween<double>(
      begin: 0.0, // Completamente transparente
      end: 1.0,   // Completamente opaco
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault, // Curva padrão da marca
    ));

    /// Configura animação de gráficos com curva mais dinâmica
    _chartAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _chartController,
      curve: VelloTokensPremium.curveSpring, // Curva com "spring" para dinamismo
    ));

    /// Inicia carregamento dos dados do dashboard
    _loadDashboardData();
    
    /// Inicia animação de fade-in imediatamente
    _fadeController.forward();
  }

  /// MÉTODO DE LIMPEZA DO ESTADO
  /// Executado quando a tela é destruída
  /// Libera recursos das animações para evitar vazamentos de memória
  @override
  void dispose() {
    _fadeController.dispose();
    _chartController.dispose();
    super.dispose();
  }

  /// MÉTODO PARA CARREGAR DADOS DO DASHBOARD
  /// Busca informações da API de ML e atualiza a interface
  /// Gerencia estados de loading, sucesso e erro
  Future<void> _loadDashboardData() async {
    try {
      /// Ativa estado de loading e limpa erro anterior
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      /// Chama serviço de ML para obter dados do dashboard
      /// Retorna AnalyticsDashboardData com todas as informações
      final data = await _analyticsService.getDashboardData();

      /// Verifica se widget ainda está na tela antes de atualizar estado
      if (mounted) {
        setState(() {
          _dashboardData = data;
          _isLoading = false;
        });

        /// Inicia animação dos gráficos após dados carregarem
        _chartController.forward();
      }
    } catch (e) {
      /// Em caso de erro, atualiza estado com mensagem de erro
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  /// MÉTODO BUILD PRINCIPAL - CONSTRÓI A ESTRUTURA DA TELA
  /// Retorna interface completa do dashboard com animações
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Cor de fundo secundária da identidade visual
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      
      /// Corpo principal envolvido em AnimatedBuilder para fade-in
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation, // Aplica animação de fade
            child: CustomScrollView(
              /// Lista de slivers para layout flexível e performance
              slivers: [
                /// SEÇÃO 1: APP BAR PREMIUM CUSTOMIZADA
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        /// Ícone de analytics com gradiente oceano
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientOcean,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandSecondary,
                          ),
                          child: const Icon(
                            Icons.analytics, // Ícone representando análise de dados
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        
                        /// Título e subtítulo do dashboard
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ML Analytics',
                              style: VelloTokensPremium.headlineLarge.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Dashboard Inteligente',
                              style: VelloTokensPremium.bodySmall.copyWith(
                                color: VelloTokensPremium.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    centerTitle: false,
                    showShadow: true,
                    actions: [
                      /// Botão de atualizar dados
                      PremiumAppBarAction(
                        icon: Icons.refresh,
                        tooltip: 'Atualizar',
                        backgroundColor: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.1),
                        foregroundColor: VelloTokensPremium.brandPrimarySuccess,
                        onPressed: _loadDashboardData, // Recarrega dados
                      ),
                    ],
                  ),
                ),

                /// SEÇÃO 2: SELETOR DE TIMEFRAME
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                    child: _buildTimeframeSelector(),
                  ),
                ),

                /// SEÇÃO 3: CONTEÚDO PRINCIPAL BASEADO NO ESTADO
                /// Mostra loading, erro ou dados baseado no estado atual
                if (_isLoading)
                  SliverToBoxAdapter(child: _buildLoadingState())
                else if (_errorMessage != null)
                  SliverToBoxAdapter(child: _buildErrorState())
                else if (_dashboardData != null)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VelloTokensPremium.spaceLG,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        /// Métricas principais em cards destacados
                        _buildKeyMetricsSection(),
                        const SizedBox(height: VelloTokensPremium.spaceXXL),

                        /// Análise de demanda com gráficos interativos
                        _buildDemandAnalysisSection(),
                        const SizedBox(height: VelloTokensPremium.spaceXXL),

                        /// Predições geradas por machine learning
                        _buildPredictionsSection(),
                        const SizedBox(height: VelloTokensPremium.spaceXXL),

                        /// Detecção e listagem de anomalias
                        _buildAnomaliesSection(),
                        const SizedBox(height: VelloTokensPremium.spaceXXL),

                        /// Recomendações inteligentes da IA
                        _buildRecommendationsSection(),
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

  /// CONSTRÓI SELETOR DE TIMEFRAME (24h, 7d, 30d)
  /// Permite ao usuário escolher período de análise
  /// Afeta todos os dados e gráficos exibidos
  Widget _buildTimeframeSelector() {
    /// Opções disponíveis de timeframe
    final timeframes = [
      {'key': '24h', 'label': '24 Horas'},
      {'key': '7d', 'label': '7 Dias'},
      {'key': '30d', 'label': '30 Dias'},
    ];

    return GlassContainer(
      intensity: GlassIntensity.light, // Efeito glass sutil
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: Row(
        children: [
          /// Label explicativo
          Text(
            'Período:',
            style: VelloTokensPremium.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          
          /// Lista horizontal de chips selecionáveis
          Expanded(
            child: Row(
              children: timeframes.map((timeframe) {
                final isSelected = _selectedTimeframe == timeframe['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: VelloTokensPremium.spaceMD),
                  child: FilterChip(
                    label: Text(timeframe['label']!),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedTimeframe = timeframe['key']!;
                        });
                        /// Recarrega dados com novo timeframe
                        _loadDashboardData();
                      }
                    },
                    /// Estilização baseada no estado de seleção
                    backgroundColor: VelloTokensPremium.white,
                    selectedColor: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.1),
                    checkmarkColor: VelloTokensPremium.brandPrimaryPrimary,
                    labelStyle: VelloTokensPremium.labelMedium.copyWith(
                      color: isSelected
                        ? VelloTokensPremium.brandPrimaryPrimary
                        : VelloTokensPremium.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: VelloTokensPremium.radiusFull,
                      side: BorderSide(
                        color: isSelected
                          ? VelloTokensPremium.brandPrimaryPrimary
                          : VelloTokensPremium.slate300,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI SEÇÃO DE MÉTRICAS PRINCIPAIS
  /// Exibe KPIs mais importantes em cards destacados
  /// Inclui valores atuais e variações percentuais
  Widget _buildKeyMetricsSection() {
    final metrics = _dashboardData!.metrics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Título da seção
        Text(
          'Métricas Principais',
          style: VelloTokensPremium.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Primeira linha de métricas
        Row(
          children: [
            /// Metric 1: Total de corridas
            Expanded(
              child: _buildMetricCard(
                title: 'Total de Corridas',
                value: '${metrics.totalRides24h}',
                change: metrics.growthRate24h,
                icon: Icons.directions_car,
                gradient: VelloTokensPremium.gradientPrimary,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceLG),
            
            /// Metric 2: Usuários ativos
            Expanded(
              child: _buildMetricCard(
                title: 'Usuários Ativos',
                value: '${metrics.activeUsers}',
                change: metrics.userGrowthRate,
                icon: Icons.people,
                gradient: VelloTokensPremium.gradientSecondary,
              ),
            ),
          ],
        ),

        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Segunda linha de métricas
        Row(
          children: [
            /// Metric 3: Receita total
            Expanded(
              child: _buildMetricCard(
                title: 'Receita',
                value: 'R\$ ${metrics.totalRevenue.toStringAsFixed(2)}',
                change: metrics.revenueGrowthRate,
                icon: Icons.payments,
                gradient: VelloTokensPremium.gradientSunset,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceLG),
            
            /// Metric 4: Eficiência do sistema
            Expanded(
              child: _buildMetricCard(
                title: 'Eficiência',
                value: '${metrics.systemEfficiency.toStringAsFixed(1)}%',
                change: metrics.efficiencyChange,
                icon: Icons.speed,
                gradient: VelloTokensPremium.gradientOcean,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// CONSTRÓI CARD INDIVIDUAL DE MÉTRICA
  /// Card animado com valor principal, variação e ícone temático
  /// Parâmetros: título, valor, mudança percentual, ícone e gradiente
  Widget _buildMetricCard({
    required String title,
    required String value,
    required double change,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    /// Determina se mudança é positiva ou negativa
    final isPositive = change >= 0;

    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _chartAnimation.value, // Animação de escala (zoom-in)
          child: GlassContainer(
            intensity: GlassIntensity.medium,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Header com ícone e indicador de mudança
                Row(
                  children: [
                    /// Ícone com gradiente temático
                    Container(
                      padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: VelloTokensPremium.radiusMD,
                        boxShadow: VelloTokensPremium.shadowMD,
                      ),
                      child: Icon(
                        icon,
                        color: VelloTokensPremium.white,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    
                    /// Badge de variação percentual
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VelloTokensPremium.spaceSM,
                        vertical: VelloTokensPremium.spaceXS,
                      ),
                      decoration: BoxDecoration(
                        /// Cor de fundo baseada se mudança é positiva/negativa
                        color: isPositive
                          ? VelloTokensPremium.brandPrimarySuccess.withOpacity(0.1)
                          : VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
                        borderRadius: VelloTokensPremium.radiusMD,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// Ícone de tendência (seta para cima/baixo)
                          Icon(
                            isPositive ? Icons.trending_up : Icons.trending_down,
                            size: 14,
                            color: isPositive
                              ? VelloTokensPremium.brandPrimarySuccess
                              : VelloTokensPremium.brandPrimaryError,
                          ),
                          const SizedBox(width: 4),
                          
                          /// Valor percentual da mudança
                          Text(
                            '${change.abs().toStringAsFixed(1)}%',
                            style: VelloTokensPremium.labelSmall.copyWith(
                              color: isPositive
                                ? VelloTokensPremium.brandPrimarySuccess
                                : VelloTokensPremium.brandPrimaryError,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                /// Valor principal da métrica em destaque
                Text(
                  value,
                  style: VelloTokensPremium.displaySmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXS),

                /// Título/descrição da métrica
                Text(
                  title,
                  style: VelloTokensPremium.bodyMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// CONSTRÓI SEÇÃO DE ANÁLISE DE DEMANDA
  /// Gráfico de linha mostrando demanda por horário
  /// Inclui insights sobre horários de pico e baixa demanda
  Widget _buildDemandAnalysisSection() {
    final demandData = _dashboardData!.demandAnalysis;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header da seção com ícone e título
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientSecondary,
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: const Icon(
                Icons.show_chart, // Ícone de gráfico
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceMD),
            Text(
              'Análise de Demanda',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Container do gráfico com animação
        AnimatedBuilder(
          animation: _chartAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _chartAnimation.value, // Fade-in do gráfico
              child: GlassContainer(
                intensity: GlassIntensity.medium,
                padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                child: Column(
                  children: [
                    /// GRÁFICO DE LINHA - DEMANDA POR HORA
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(show: false), // Remove grid
                          
                          /// Configuração dos títulos dos eixos
                          titlesData: FlTitlesData(
                            /// Eixo Y (esquerda) - valores de demanda
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: VelloTokensPremium.labelSmall,
                                  );
                                },
                              ),
                            ),
                            
                            /// Eixo X (inferior) - horas do dia
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()}h', // Formato: "14h"
                                    style: VelloTokensPremium.labelSmall,
                                  );
                                },
                              ),
                            ),
                            
                            /// Esconde títulos direita e topo
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          
                          borderData: FlBorderData(show: false), // Remove bordas
                          
                          /// CONFIGURAÇÃO DA LINHA DO GRÁFICO
                          lineBarsData: [
                            LineChartBarData(
                              spots: _generateDemandSpots(demandData.byHour), // Dados do gráfico
                              isCurved: true,                    // Linha curva suave
                              gradient: VelloTokensPremium.gradientPrimary, // Gradiente da marca
                              barWidth: 3,                       // Espessura da linha
                              isStrokeCapRound: true,           // Pontas arredondadas
                              dotData: FlDotData(show: false),  // Remove pontos na linha
                              
                              /// Área preenchida abaixo da linha
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.3),
                                    VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.1),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: VelloTokensPremium.spaceXL),

                    /// INSIGHTS DE HORÁRIOS DE PICO E BAIXA DEMANDA
                    Row(
                      children: [
                        /// Insight 1: Horários de pico
                        Expanded(
                          child: _buildDemandInsight(
                            'Horários de Pico',
                            demandData.peakHours.map((h) => '${h}h').join(', '),
                            Icons.trending_up,
                            VelloTokensPremium.brandPrimaryWarning,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        
                        /// Insight 2: Baixa demanda
                        Expanded(
                          child: _buildDemandInsight(
                            'Baixa Demanda',
                            demandData.lowDemandHours.map((h) => '${h}h').join(', '),
                            Icons.trending_down,
                            VelloTokensPremium.brandPrimarySecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// CONSTRÓI CARD DE INSIGHT DE DEMANDA
  /// Mostra horários específicos com destaque visual
  /// Parâmetros: título, valor, ícone e cor temática
  Widget _buildDemandInsight(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),           // Fundo colorido sutil
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: color.withOpacity(0.3),          // Borda da mesma cor
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header com ícone e título
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: VelloTokensPremium.spaceSM),
              Text(
                title,
                style: VelloTokensPremium.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: VelloTokensPremium.spaceSM),
          
          /// Valor/horários em destaque
          Text(
            value,
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI SEÇÃO DE PREDIÇÕES DE MACHINE LEARNING
  /// Lista de predições futuras com níveis de confiança
  /// Cada predição mostra demanda prevista e percentual de certeza
  Widget _buildPredictionsSection() {
    final predictions = _dashboardData!.predictions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header da seção com badge "AI Powered"
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientSunset,
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: const Icon(
                Icons.psychology, // Ícone de cérebro (IA)
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceMD),
            Text(
              'Predições ML',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            
            /// Badge destacando que é powered by AI
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VelloTokensPremium.spaceMD,
                vertical: VelloTokensPremium.spaceXS,
              ),
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientOcean,
                borderRadius: VelloTokensPremium.radiusFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome, // Ícone de estrela mágica
                    color: VelloTokensPremium.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'AI Powered',
                    style: VelloTokensPremium.labelSmall.copyWith(
                      color: VelloTokensPremium.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Lista de predições com animação
        AnimatedBuilder(
          animation: _chartAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _chartAnimation.value,
              child: GlassContainer(
                intensity: GlassIntensity.strong,
                padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                child: Column(
                  children: predictions.futureHours.map((prediction) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceLG),
                      child: _buildPredictionCard(prediction),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// CONSTRÓI CARD INDIVIDUAL DE PREDIÇÃO
  /// Mostra predição para X horas no futuro com nível de confiança
  /// Cor muda baseada no nível de confiança da predição
  Widget _buildPredictionCard(PredictionData prediction) {
    final confidence = prediction.confidence;
    
    /// Determina cor baseada no nível de confiança
    /// Verde (≥80%), Amarelo (≥60%), Vermelho (<60%)
    final confidenceColor = confidence >= 0.8
      ? VelloTokensPremium.brandPrimarySuccess      // Verde para alta confiança
      : confidence >= 0.6
        ? VelloTokensPremium.brandPrimaryWarning    // Amarelo para confiança média
        : VelloTokensPremium.brandPrimaryError;     // Vermelho para baixa confiança

    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            VelloTokensPremium.white,
            VelloTokensPremium.slate50,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: VelloTokensPremium.slate200,
        ),
      ),
      child: Row(
        children: [
          /// Ícone com cor baseada na confiança
          Container(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
            decoration: BoxDecoration(
              color: confidenceColor.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              Icons.schedule, // Ícone de relógio
              color: confidenceColor,
              size: 20,
            ),
          ),

          const SizedBox(width: VelloTokensPremium.spaceLG),

          /// Informações da predição
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próxima ${prediction.hoursAhead}h',
                  style: VelloTokensPremium.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXS),
                Text(
                  'Demanda prevista: ${prediction.predictedDemand.toStringAsFixed(1)}',
                  style: VelloTokensPremium.bodyMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          /// Badge de confiança com cor dinâmica
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: VelloTokensPremium.spaceMD,
              vertical: VelloTokensPremium.spaceXS,
            ),
            decoration: BoxDecoration(
              color: confidenceColor.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusFull,
              border: Border.all(
                color: confidenceColor.withOpacity(0.3),
              ),
            ),
            child: Text(
              '${(confidence * 100).toStringAsFixed(0)}%', // Converte 0.85 para "85%"
              style: VelloTokensPremium.labelMedium.copyWith(
                color: confidenceColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI SEÇÃO DE ANOMALIAS DETECTADAS
  /// Lista anomalias encontradas pelo sistema de ML
  /// Se não há anomalias, mostra estado "sistema saudável"
  Widget _buildAnomaliesSection() {
    final anomalies = _dashboardData!.anomalies;

    /// Se não há anomalias, mostra estado positivo
    if (anomalies.recentCount == 0) {
      return _buildNoAnomaliesState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header com badge indicando número de anomalias
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    VelloTokensPremium.brandPrimaryError,
                    VelloTokensPremium.brandPrimaryWarning,
                  ],
                ),
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: const Icon(
                Icons.warning, // Ícone de alerta
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceMD),
            Text(
              'Anomalias Detectadas',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            
            /// Badge com contagem de anomalias
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: VelloTokensPremium.spaceMD,
                vertical: VelloTokensPremium.spaceXS,
              ),
              decoration: BoxDecoration(
                color: VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
                borderRadius: VelloTokensPremium.radiusFull,
                border: Border.all(
                  color: VelloTokensPremium.brandPrimaryError.withOpacity(0.3),
                ),
              ),
              child: Text(
                '${anomalies.recentCount} encontradas',
                style: VelloTokensPremium.labelMedium.copyWith(
                  color: VelloTokensPremium.brandPrimaryError,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Lista das principais anomalias (máximo 3)
        GlassContainer(
          intensity: GlassIntensity.medium,
          padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
          child: Column(
            children: anomalies.topAnomalies.take(3).map((anomaly) {
              return Container(
                margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceLG),
                child: _buildAnomalyCard(anomaly),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// CONSTRÓI ESTADO "NENHUMA ANOMALIA"
  /// Exibido quando sistema está funcionando normalmente
  /// Visual positivo com ícone de check e mensagem tranquilizadora
  Widget _buildNoAnomaliesState() {
    return GlassContainer(
      intensity: GlassIntensity.light,
      padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
      child: Column(
        children: [
          /// Ícone grande de check com gradiente verde
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: VelloTokensPremium.gradientSuccess,
              borderRadius: VelloTokensPremium.radiusFull,
            ),
            child: const Icon(
              Icons.check_circle, // Ícone de check
              color: VelloTokensPremium.white,
              size: 30,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXL),
          
          /// Título positivo
          Text(
            'Sistema Saudável',
            style: VelloTokensPremium.headlineSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          
          /// Mensagem explicativa
          Text(
            'Nenhuma anomalia detectada nas últimas 24 horas',
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI CARD INDIVIDUAL DE ANOMALIA
  /// Mostra tipo, severidade e botão para detalhes
  /// Cor muda baseada na severidade da anomalia
  Widget _buildAnomalyCard(AnomalyData anomaly) {
    final severityColor = _getSeverityColor(anomaly.severity);

    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        color: severityColor.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: severityColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          /// Ícone da anomalia com cor baseada na severidade
          Container(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceSM),
            decoration: BoxDecoration(
              color: severityColor.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              _getAnomalyIcon(anomaly.type), // Ícone baseado no tipo
              color: severityColor,
              size: 20,
            ),
          ),

          const SizedBox(width: VelloTokensPremium.spaceLG),

          /// Informações da anomalia
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anomaly.type,
                  style: VelloTokensPremium.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXS),
                Text(
                  'Severidade: ${anomaly.severity}',
                  style: VelloTokensPremium.bodySmall.copyWith(
                    color: severityColor,
                  ),
                ),
              ],
            ),
          ),

          /// Botão para ver detalhes
          PremiumButton(
            text: 'Detalhes',
            variant: ButtonVariant.outline,
            size: ButtonSize.small,
            onPressed: () => _showAnomalyDetails(anomaly),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI SEÇÃO DE RECOMENDAÇÕES INTELIGENTES
  /// Lista de sugestões geradas pela IA para otimizar operações
  /// Cada recomendação é apresentada em card com ícone de IA
  Widget _buildRecommendationsSection() {
    final recommendations = _dashboardData!.recommendations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header da seção
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientOcean,
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: const Icon(
                Icons.lightbulb, // Ícone de lâmpada (ideias)
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceMD),
            Text(
              'Recomendações Inteligentes',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: VelloTokensPremium.spaceLG),

        /// Lista de recomendações
        GlassContainer(
          intensity: GlassIntensity.medium,
          padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
          child: Column(
            children: recommendations.map((recommendation) {
              return Container(
                margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceLG),
                child: _buildRecommendationCard(recommendation),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// CONSTRÓI CARD INDIVIDUAL DE RECOMENDAÇÃO
  /// Cada recomendação tem ícone de IA e texto explicativo
  Widget _buildRecommendationCard(String recommendation) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            VelloTokensPremium.brandPrimaryAccent.withOpacity(0.05),
            Colors.transparent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: VelloTokensPremium.brandPrimaryAccent.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          /// Ícone de IA
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: VelloTokensPremium.brandPrimaryAccent.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: const Icon(
              Icons.auto_awesome, // Ícone de estrela mágica (IA)
              color: VelloTokensPremium.brandPrimaryAccent,
              size: 16,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          
          /// Texto da recomendação
          Expanded(
            child: Text(
              recommendation,
              style: VelloTokensPremium.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI ESTADO DE LOADING
  /// Exibido enquanto dados estão sendo carregados da API
  /// Loading premium com texto contextual sobre ML
  Widget _buildLoadingState() {
    return Container(
      margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: GlassContainer(
        intensity: GlassIntensity.light,
        padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
        child: Column(
          children: [
            /// Spinner de loading com gradiente
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientPrimary,
                borderRadius: VelloTokensPremium.radiusFull,
              ),
              child: const Center(
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: VelloTokensPremium.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceXXL),
            
            /// Título contextual
            Text(
              'Analisando dados com IA...',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceMD),
            
            /// Subtítulo explicativo
            Text(
              'Processando modelos de machine learning',
              style: VelloTokensPremium.bodyMedium.copyWith(
                color: VelloTokensPremium.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// CONSTRÓI ESTADO DE ERRO
  /// Exibido quando carregamento falha
  /// Inclui botão para tentar novamente
  Widget _buildErrorState() {
    return Container(
      margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: GlassContainer(
        intensity: GlassIntensity.light,
        padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
        child: Column(
          children: [
            /// Ícone de erro
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
                borderRadius: VelloTokensPremium.radiusFull,
              ),
              child: const Icon(
                Icons.error_outline,
                color: VelloTokensPremium.brandPrimaryError,
                size: 40,
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceXXL),
            
            /// Título do erro
            Text(
              'Erro no Carregamento',
              style: VelloTokensPremium.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceMD),
            
            /// Mensagem de erro
            Text(
              _errorMessage ?? 'Erro desconhecido',
              style: VelloTokensPremium.bodyMedium.copyWith(
                color: VelloTokensPremium.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: VelloTokensPremium.spaceXXL),
            
            /// Botão para tentar novamente
            PremiumButton(
              text: 'Tentar Novamente',
              icon: Icons.refresh,
              onPressed: _loadDashboardData,
            ),
          ],
        ),
      ),
    );
  }

  /// MÉTODOS UTILITÁRIOS

  /// Converte dados de demanda por hora em pontos do gráfico
  /// Parâmetro: Map com hora -> valor de demanda
  /// Retorna: Lista de FlSpot para o gráfico de linha
  List<FlSpot> _generateDemandSpots(Map<int, double> demandByHour) {
    final spots = <FlSpot>[];
    for (int hour = 0; hour < 24; hour++) {
      final demand = demandByHour[hour] ?? 0.0;
      spots.add(FlSpot(hour.toDouble(), demand));
    }
    return spots;
  }

  /// Retorna cor baseada na severidade da anomalia
  /// Crítica = vermelho, Alta = amarelo, Média = azul, Baixa = cinza
  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'crítica':
        return VelloTokensPremium.brandPrimaryError;
      case 'alta':
        return VelloTokensPremium.brandPrimaryWarning;
      case 'média':
        return VelloTokensPremium.brandPrimaryAccent;
      default:
        return VelloTokensPremium.brandPrimarySecondary;
    }
  }

  /// Retorna ícone baseado no tipo da anomalia
  /// Cada tipo de anomalia tem um ícone representativo
  IconData _getAnomalyIcon(String type) {
    switch (type.toLowerCase()) {
      case 'preco_elevado':
        return Icons.attach_money;    // Ícone de dinheiro
      case 'distancia_elevada':
        return Icons.straighten;      // Ícone de régua
      case 'valor_elevado':
        return Icons.payments;        // Ícone de pagamento
      default:
        return Icons.warning;         // Ícone de alerta genérico
    }
  }

  /// Exibe dialog com detalhes completos da anomalia
  /// Mostra informações técnicas e score da anomalia
  void _showAnomalyDetails(AnomalyData anomaly) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassContainer(
          intensity: GlassIntensity.strong,
          padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Ícone destacado da anomalia
              Container(
                padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      VelloTokensPremium.brandPrimaryError,
                      VelloTokensPremium.brandPrimaryWarning,
                    ],
                  ),
                  borderRadius: VelloTokensPremium.radiusFull,
                ),
                child: const Icon(
                  Icons.analytics,
                  color: VelloTokensPremium.white,
                  size: 32,
                ),
              ),

              const SizedBox(height: VelloTokensPremium.spaceXL),

              /// Título do dialog
              Text(
                'Detalhes da Anomalia',
                style: VelloTokensPremium.headlineLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: VelloTokensPremium.spaceLG),

              /// Container com detalhes técnicos
              Container(
                padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                decoration: BoxDecoration(
                  color: VelloTokensPremium.slate100,
                  borderRadius: VelloTokensPremium.radiusLG,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tipo: ${anomaly.type}', style: VelloTokensPremium.bodyMedium),
                    const SizedBox(height: VelloTokensPremium.spaceSM),
                    Text('Severidade: ${anomaly.severity}', style: VelloTokensPremium.bodyMedium),
                    const SizedBox(height: VelloTokensPremium.spaceSM),
                    Text('Score: ${anomaly.anomalyScore.toStringAsFixed(3)}', style: VelloTokensPremium.bodyMedium),
                  ],
                ),
              ),

              const SizedBox(height: VelloTokensPremium.spaceXXL),

              /// Botão para fechar dialog
              PremiumButton(
                text: 'Fechar',
                variant: ButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}