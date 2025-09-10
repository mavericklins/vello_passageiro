import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/passenger_gamification_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/achievement_card.dart';

/// 🏆 Tela de Conquistas e Gamificação do Aplicativo Vello Mobilidade
/// 
/// Esta tela exibe o sistema de conquistas e gamificação para passageiros
/// ✅ FUNCIONALIDADES:
/// - Visualizar nível atual e XP do usuário
/// - Listar conquistas desbloqueadas e bloqueadas
/// - Ranking de usuários por XP
/// - Desafios diários e semanais
/// - Animações premium com efeitos de vidro
/// 
/// 🚨 DEBUG: Use esta tela para testar sistema de gamificação
/// 📱 CONSOLE: Procure por mensagens com [DEBUG] para acompanhar carregamento
class ConquistasScreen extends StatefulWidget {
  const ConquistasScreen({Key? key}) : super(key: key);

  @override
  _ConquistasScreenState createState() => _ConquistasScreenState();
}

/// 🎯 Estado da tela de conquistas com tabs e animações complexas
/// 
/// 📋 RESPONSABILIDADES:
/// - Gerenciar TabController para navegar entre seções
/// - Controlar animações de entrada e transições
/// - Gerenciar estado de carregamento dos dados
/// - Integrar com serviço de gamificação
/// 
/// 🐛 DEBUG TIP: Monitore logs de carregamento e mudanças de tabs
class _ConquistasScreenState extends State<ConquistasScreen>
    with TickerProviderStateMixin {
  
  /// 📑 Controller para as 3 abas: Conquistas, Ranking, Desafios
  late TabController _tabController;
  
  /// 🎮 Serviço de gamificação para gerenciar dados do usuário
  late PassengerGamificationService _gamificationService;
  
  /// 🎬 Controller para animações de fade da interface
  late AnimationController _fadeController;
  
  /// 🎪 Controller para animações do cabeçalho
  late AnimationController _headerController;
  
  /// ✨ Animação de transição suave para elementos da tela
  late Animation<double> _fadeAnimation;
  
  /// 📏 Animação de escala para o cabeçalho
  late Animation<double> _headerScaleAnimation;
  
  /// 📐 Animação de deslizamento para o cabeçalho
  late Animation<Offset> _headerSlideAnimation;

  /// 🔄 Estado de carregamento dos dados
  bool _isLoading = false;

  /// 🚀 Inicializa o estado do widget e configura animações e serviços
  /// 
  /// 📌 CONFIGURAÇÕES:
  /// - TabController com 3 abas
  /// - Serviço de gamificação
  /// - Múltiplas animações coordenadas
  /// - Carregamento inicial dos dados
  /// 
  /// 🎬 DEBUG: Monitore logs de inicialização completa
  @override
  void initState() {
    super.initState();
    print('🚀 [DEBUG] Inicializando tela de conquistas...'); // Debug log
    
    // 📑 Configura TabController com 3 abas
    _tabController = TabController(length: 3, vsync: this);
    print('✅ [DEBUG] TabController criado com 3 abas'); // Debug log
    
    // 🎮 Inicializa serviço de gamificação
    _gamificationService = PassengerGamificationService();
    print('✅ [DEBUG] Serviço de gamificação inicializado'); // Debug log

    // 🎬 Controladores de animação
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );
    print('✅ [DEBUG] Controller de fade criado'); // Debug log

    _headerController = AnimationController(
      duration: VelloTokensPremium.animationSlow,
      vsync: this,
    );
    print('✅ [DEBUG] Controller de header criado'); // Debug log

    // ✨ Configuração das animações
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));
    print('✅ [DEBUG] Animação de fade configurada'); // Debug log

    _headerScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: VelloTokensPremium.curveSpring,
    ));
    print('✅ [DEBUG] Animação de escala do header configurada'); // Debug log

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: VelloTokensPremium.curveDefault,
    ));
    print('✅ [DEBUG] Animação de slide do header configurada'); // Debug log

    // 📊 Carrega dados iniciais
    _loadData();
  }

  /// 🧹 Limpa recursos quando o widget é removido da árvore
  /// 
  /// 🔄 LIMPEZA:
  /// - Disposa TabController
  /// - Disposa controllers de animação
  /// 
  /// 🐛 DEBUG: Monitore se a limpeza está sendo executada corretamente
  @override
  void dispose() {
    print('🧹 [DEBUG] Limpando recursos da tela de conquistas...'); // Debug log
    _tabController.dispose();
    _fadeController.dispose();
    _headerController.dispose();
    super.dispose();
    print('✅ [DEBUG] Recursos limpos com sucesso'); // Debug log
  }

  /// 📊 Carrega dados do serviço de gamificação
  /// 
  /// 🔄 PROCESSO:
  /// 1. Ativa estado de loading
  /// 2. Inicializa serviço de gamificação
  /// 3. Inicia animações de entrada
  /// 4. Desativa loading
  /// 
  /// 🐛 DEBUG: Monitore tempo de carregamento e possíveis erros
  Future<void> _loadData() async {
    print('📊 [DEBUG] Iniciando carregamento de dados...'); // Debug log
    
    setState(() {
      _isLoading = true;
    });
    print('🔄 [DEBUG] Estado de loading ativado'); // Debug log

    try {
      // 🎮 Inicializa serviço de gamificação
      await _gamificationService.initialize();
      print('✅ [DEBUG] Serviço de gamificação inicializado com sucesso'); // Debug log

      // 🎪 Inicia animações coordenadas
      _fadeController.forward();
      _headerController.forward();
      print('🎬 [DEBUG] Animações de entrada iniciadas'); // Debug log

      setState(() {
        _isLoading = false;
      });
      print('✅ [DEBUG] Carregamento concluído com sucesso'); // Debug log
      
    } catch (e) {
      print('❌ [DEBUG] Erro durante carregamento: $e'); // Debug log
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 🎨 Constrói a interface da tela de conquistas
  /// 
  /// 📱 ESTRUTURA DA UI:
  /// - AppBar premium com ações
  /// - Estado de loading quando necessário
  /// - Header com estatísticas do usuário
  /// - TabBar premium
  /// - TabBarView com 3 seções
  /// 
  /// 🎯 DEBUG: Use esta build para verificar renderização de componentes
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo interface da tela de conquistas'); // Debug log
    
    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // 🏆 Barra de aplicativo premium com ações
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        // 🏆 Container do ícone com gradiente sunset
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientSunset,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.emoji_events,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 🏆 Título da tela
                        Text(
                          'Conquistas',
                          style: VelloTokensPremium.headlineLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    centerTitle: false,
                    showShadow: true,
                    actions: [
                      // 🔄 Botão de atualizar conquistas
                      PremiumAppBarAction(
                        icon: Icons.refresh,
                        tooltip: 'Atualizar conquistas',
                        backgroundColor: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
                        foregroundColor: VelloTokensPremium.brandPrimarySecondary,
                        onPressed: () {
                          print('🔄 [DEBUG] Botão atualizar pressionado'); // Debug log
                          _loadData();
                        },
                      ),
                    ],
                  ),
                ),

                // 📊 Conteúdo principal condicionado pelo estado de loading
                SliverToBoxAdapter(
                  child: _isLoading
                      ? _buildLoadingState()
                      : ChangeNotifierProvider.value(
                          value: _gamificationService,
                          child: Consumer<PassengerGamificationService>(
                            builder: (context, service, child) {
                              print('🔄 [DEBUG] Consumindo dados do serviço de gamificação'); // Debug log
                              return Column(
                                children: [
                                  // 📈 Header com estatísticas premium
                                  _buildPremiumStatsHeader(service),
                                  // 📑 TabBar premium
                                  _buildPremiumTabBar(),
                                  const SizedBox(height: VelloTokensPremium.spaceLG),
                                  // 📱 Conteúdo das tabs
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.6,
                                    child: TabBarView(
                                      controller: _tabController,
                                      children: [
                                        _buildAchievementsTab(service), // 🏆 Aba de conquistas
                                        _buildRankingTab(service),      // 📊 Aba de ranking
                                        _buildChallengesTab(service),   // 🎯 Aba de desafios
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🔄 Constrói o estado de carregamento com animação
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Container com efeito glass
  /// - Indicador circular animado
  /// - Mensagem de feedback
  /// 
  /// ⏳ DEBUG: Monitore se o loading aparece corretamente
  Widget _buildLoadingState() {
    print('🔄 [DEBUG] Construindo estado de loading'); // Debug log
    
    return Container(
      height: 300,
      margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: GlassContainer(
        intensity: GlassIntensity.medium,
        padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🎯 Container do loading com gradiente
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientPrimary,
                borderRadius: VelloTokensPremium.radiusFull,
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: VelloTokensPremium.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceXL),
            // 💬 Mensagem de loading
            Text(
              '⏳ Carregando suas conquistas...',
              style: VelloTokensPremium.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📈 Constrói o cabeçalho premium com estatísticas do usuário
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Animações coordenadas de entrada
  /// - Design premium com gradientes
  /// - Informações de nível, XP e progresso
  /// - Barra de progresso animada
  /// 
  /// 📊 DEBUG: Monitore dados do serviço e renderização das estatísticas
  Widget _buildPremiumStatsHeader(PassengerGamificationService service) {
    final completedCount = service.achievements.where((c) => c['unlocked'] == true).length;
    final totalCount = service.achievements.length;
    print('📈 [DEBUG] Construindo header de stats: $completedCount/$totalCount conquistas'); // Debug log

    return AnimatedBuilder(
      animation: _headerController,
      builder: (context, child) {
        return SlideTransition(
          position: _headerSlideAnimation,
          child: Transform.scale(
            scale: _headerScaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
              child: GlassContainer(
                intensity: GlassIntensity.strong,
                padding: EdgeInsets.zero,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientPrimary,
                    borderRadius: VelloTokensPremium.radiusXL,
                    boxShadow: VelloTokensPremium.shadowBrandPrimary,
                  ),
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL * 1.5),
                  child: Row(
                    children: [
                      // 🎯 Container do nível com design premium
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: VelloTokensPremium.white.withOpacity(0.2),
                          borderRadius: VelloTokensPremium.radiusXL,
                          border: Border.all(
                            color: VelloTokensPremium.white.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: VelloTokensPremium.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 🏆 Número do nível
                            Text(
                              '${service.currentLevel}',
                              style: VelloTokensPremium.displayLarge.copyWith(
                                color: VelloTokensPremium.white,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            // 🏷️ Label do nível
                            Text(
                              'NÍVEL',
                              style: VelloTokensPremium.labelSmall.copyWith(
                                color: VelloTokensPremium.white.withOpacity(0.8),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: VelloTokensPremium.spaceXXL),
                      
                      // 📊 Coluna com informações detalhadas
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🏆 Título das conquistas
                            Text(
                              'Suas Conquistas',
                              style: VelloTokensPremium.headlineLarge.copyWith(
                                color: VelloTokensPremium.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: VelloTokensPremium.spaceMD),
                            // 📈 Informações de XP e conquistas
                            Text(
                              '⭐ ${service.currentXP} XP • 🏆 ${completedCount}/$totalCount conquistas',
                              style: VelloTokensPremium.bodyLarge.copyWith(
                                color: VelloTokensPremium.white.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: VelloTokensPremium.spaceXL),
                            
                            // 📊 Barra de progresso do nível
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: VelloTokensPremium.white.withOpacity(0.2),
                                borderRadius: VelloTokensPremium.radiusFull,
                              ),
                              child: ClipRRect(
                                borderRadius: VelloTokensPremium.radiusFull,
                                child: LinearProgressIndicator(
                                  value: service.levelProgress,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    VelloTokensPremium.white,
                                  ),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(height: VelloTokensPremium.spaceMD),
                            // 🎯 Informação de XP para próximo nível
                            Text(
                              '🎯 Faltam ${service.xpToNextLevel} XP para o próximo nível',
                              style: VelloTokensPremium.bodyMedium.copyWith(
                                color: VelloTokensPremium.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// 📑 Constrói o TabBar premium com efeito glass
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Design premium com efeito glass
  /// - Indicador personalizado com gradiente
  /// - Ícones e textos nas abas
  /// - Animações de transição suaves
  /// 
  /// 📱 DEBUG: Monitore mudanças de abas e estilos aplicados
  Widget _buildPremiumTabBar() {
    print('📑 [DEBUG] Construindo TabBar premium'); // Debug log
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceLG),
      child: GlassContainer(
        intensity: GlassIntensity.medium,
        padding: const EdgeInsets.all(VelloTokensPremium.spaceXS),
        child: TabBar(
          controller: _tabController,
          labelColor: VelloTokensPremium.brandPrimaryPrimary,
          unselectedLabelColor: VelloTokensPremium.textSecondary,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            gradient: VelloTokensPremium.gradientPrimary,
            borderRadius: VelloTokensPremium.radiusLG,
            boxShadow: VelloTokensPremium.shadowSM,
          ),
          labelStyle: VelloTokensPremium.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: VelloTokensPremium.labelLarge.copyWith(
            fontWeight: FontWeight.w400,
          ),
          onTap: (index) {
            print('📑 [DEBUG] Tab selecionada: $index'); // Debug log
          },
          tabs: const [
            // 🏆 Aba de conquistas
            Tab(
              icon: Icon(Icons.emoji_events, size: 20),
              text: '🏆 Conquistas',
            ),
            // 📊 Aba de ranking
            Tab(
              icon: Icon(Icons.leaderboard, size: 20),
              text: '📊 Ranking',
            ),
            // 🎯 Aba de desafios
            Tab(
              icon: Icon(Icons.flag, size: 20),
              text: '🎯 Desafios',
            ),
          ],
        ),
      ),
    );
  }

  /// 🏆 Constrói a aba de conquistas com lista animada
  /// 
  /// 📋 CARACTERÍSTICAS:
  /// - Lista de conquistas com animação escalonada
  /// - Cards personalizados para cada conquista
  /// - Integração com AchievementCard widget
  /// - Ação de tap para mostrar detalhes
  /// 
  /// 🎯 DEBUG: Monitore carregamento das conquistas e animações
  Widget _buildAchievementsTab(PassengerGamificationService service) {
    print('🏆 [DEBUG] Construindo aba de conquistas: ${service.achievements.length} itens'); // Debug log
    
    return ListView.builder(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      itemCount: service.achievements.length,
      itemBuilder: (context, index) {
        final achievement = service.achievements[index];
        print('🏆 [DEBUG] Renderizando conquista $index: ${achievement['titulo']}'); // Debug log
        
        // 🎬 Animação escalonada para cada conquista
        return TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: 200 + (index * 100)),
          tween: Tween(begin: 0.0, end: 1.0),
          curve: VelloTokensPremium.curveDefault,
          builder: (context, animation, child) {
            return Transform.scale(
              scale: animation,
              child: Container(
                margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceLG),
                child: AchievementCard(
                  achievement: achievement,
                  onTap: () {
                    print('🏆 [DEBUG] Conquista tocada: ${achievement['titulo']}'); // Debug log
                    _showAchievementDetails(achievement);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// 📊 Constrói a aba de ranking com posição atual e top 10
  /// 
  /// 📈 CARACTERÍSTICAS:
  /// - Card de posição atual do usuário
  /// - Lista do top 10 passageiros
  /// - Cards premium com cores e ícones personalizados
  /// - Animações escalonadas para entrada
  /// 
  /// 🏅 DEBUG: Monitore dados de ranking e renderização dos cards
  Widget _buildRankingTab(PassengerGamificationService service) {
    print('📊 [DEBUG] Construindo aba de ranking: posição ${service.currentRank}'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: Column(
        children: [
          // 🎯 Posição atual premium
          GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              children: [
                // 🏆 Ícone do troféu
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSecondary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.emoji_events, // 🏆 Ícone de troféu
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXL),
                // 📍 Título da seção
                Text(
                  '📍 Sua Posição',
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceLG),
                // 🏅 Número da posição
                Text(
                  service.currentRank > 0 ? '#${service.currentRank}' : '➖',
                  style: VelloTokensPremium.displayLarge.copyWith(
                    fontWeight: FontWeight.w900,
                    color: VelloTokensPremium.brandPrimaryPrimary,
                  ),
                ),
                // 👥 Total de passageiros
                Text(
                  'de ${service.totalPassengers} passageiros',
                  style: VelloTokensPremium.bodyMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXXL),

          // 🏅 Top 10 premium
          Text(
            '🏅 Top 10 Passageiros',
            style: VelloTokensPremium.headlineLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),

          // 🔄 Lista dos top passageiros com animação
          ...List.generate(service.topPassengers.length, (index) {
            final passenger = service.topPassengers[index];
            print('🏅 [DEBUG] Renderizando passageiro $index: ${passenger['nome']}'); // Debug log
            
            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 300 + (index * 100)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: VelloTokensPremium.curveDefault,
              builder: (context, animation, child) {
                return Transform.scale(
                  scale: animation,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceMD),
                    child: _buildPremiumRankingCard(passenger),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  /// 🏅 Constrói card premium de ranking para cada passageiro
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Cores e ícones especiais para top 3
  /// - Gradientes personalizados para posições especiais
  /// - Informações de nome, viagens e XP
  /// - Design responsivo e elegante
  /// 
  /// 🏆 DEBUG: Monitore atribuição de cores e ícones por posição
  Widget _buildPremiumRankingCard(Map<String, dynamic> passenger) {
    final position = passenger['rank'] ?? 0;
    print('🏅 [DEBUG] Construindo card para posição $position: ${passenger['nome']}'); // Debug log
    
    Color? rankColor;
    IconData? rankIcon;
    Gradient? rankGradient;

    // 🎨 Define cores e ícones baseados na posição
    switch (position) {
      case 1:
        rankColor = VelloTokensPremium.brandPrimaryWarning; // 🥇 Ouro
        rankIcon = Icons.emoji_events;
        rankGradient = LinearGradient(
          colors: [Colors.amber, Colors.orange],
        );
        print('🥇 [DEBUG] Aplicando estilo de ouro para 1º lugar'); // Debug log
        break;
      case 2:
        rankColor = VelloTokensPremium.slate400; // 🥈 Prata
        rankIcon = Icons.workspace_premium;
        rankGradient = LinearGradient(
          colors: [VelloTokensPremium.slate400, VelloTokensPremium.slate500],
        );
        print('🥈 [DEBUG] Aplicando estilo de prata para 2º lugar'); // Debug log
        break;
      case 3:
        rankColor = VelloTokensPremium.brandPrimaryError; // 🥉 Bronze
        rankIcon = Icons.military_tech;
        rankGradient = LinearGradient(
          colors: [Colors.orange.shade300, Colors.deepOrange],
        );
        print('🥉 [DEBUG] Aplicando estilo de bronze para 3º lugar'); // Debug log
        break;
      default:
        rankColor = VelloTokensPremium.brandPrimaryPrimary; // 🏅 Padrão
        print('🏅 [DEBUG] Aplicando estilo padrão para posição $position'); // Debug log
    }

    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
      child: Row(
        children: [
          // 🎯 Avatar da posição com design especial
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: rankGradient,
              color: rankGradient == null ? rankColor : null,
              borderRadius: VelloTokensPremium.radiusFull,
              boxShadow: [
                BoxShadow(
                  color: rankColor!.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: rankIcon != null
                  ? Icon(rankIcon, color: VelloTokensPremium.white, size: 22)
                  : Text(
                      '$position',
                      style: VelloTokensPremium.headlineSmall.copyWith(
                        color: VelloTokensPremium.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceXL),
          
          // 👤 Informações do passageiro
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 👤 Nome do passageiro
                Text(
                  passenger['nome'] ?? 'Passageiro',
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXS),
                // 🚗 Número de viagens
                Text(
                  '🚗 ${passenger['trips'] ?? 0} viagens',
                  style: VelloTokensPremium.bodyMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // ⭐ Badge de XP
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: VelloTokensPremium.spaceMD,
              vertical: VelloTokensPremium.spaceXS,
            ),
            decoration: BoxDecoration(
              gradient: VelloTokensPremium.gradientSuccess,
              borderRadius: VelloTokensPremium.radiusFull,
              boxShadow: VelloTokensPremium.shadowSM,
            ),
            child: Text(
              '⭐ ${passenger['xp'] ?? 0} XP',
              style: VelloTokensPremium.labelMedium.copyWith(
                color: VelloTokensPremium.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🎯 Constrói a aba de desafios com desafio diário e semanais
  /// 
  /// 📋 CARACTERÍSTICAS:
  /// - Card premium do desafio diário
  /// - Lista de desafios semanais
  /// - Barras de progresso animadas
  /// - Informações de recompensas
  /// 
  /// 🚀 DEBUG: Monitore progresso dos desafios e recompensas
  Widget _buildChallengesTab(PassengerGamificationService service) {
    print('🎯 [DEBUG] Construindo aba de desafios'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: Column(
        children: [
          // 📅 Desafio diário premium
          GlassContainer(
            intensity: GlassIntensity.strong,
            padding: EdgeInsets.zero,
            child: Container(
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientSunset,
                borderRadius: VelloTokensPremium.radiusXL,
                boxShadow: VelloTokensPremium.shadowBrandPrimary,
              ),
              padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏷️ Header do desafio diário
                  Row(
                    children: [
                      // 📅 Ícone do calendário
                      Container(
                        padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                        decoration: BoxDecoration(
                          color: VelloTokensPremium.white.withOpacity(0.2),
                          borderRadius: VelloTokensPremium.radiusMD,
                        ),
                        child: const Icon(
                          Icons.today,
                          color: VelloTokensPremium.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: VelloTokensPremium.spaceLG),
                      // 📅 Título do desafio diário
                      Text(
                        '📅 Desafio Diário',
                        style: VelloTokensPremium.headlineLarge.copyWith(
                          color: VelloTokensPremium.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VelloTokensPremium.spaceXL),
                  
                  // 🎯 Título do desafio
                  Text(
                    service.dailyChallenge['title'] ?? '❌ Nenhum desafio ativo',
                    style: VelloTokensPremium.headlineSmall.copyWith(
                      color: VelloTokensPremium.white,
                    ),
                  ),
                  const SizedBox(height: VelloTokensPremium.spaceLG),
                  
                  // 📊 Barra de progresso do desafio
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: VelloTokensPremium.white.withOpacity(0.2),
                      borderRadius: VelloTokensPremium.radiusFull,
                    ),
                    child: ClipRRect(
                      borderRadius: VelloTokensPremium.radiusFull,
                      child: LinearProgressIndicator(
                        value: service.dailyChallenge['progress'] ?? 0.0,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          VelloTokensPremium.white,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: VelloTokensPremium.spaceLG),
                  
                  // 📈 Informações de progresso e recompensa
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 📊 Progresso atual
                      Text(
                        '📊 ${service.dailyChallenge['current'] ?? 0}/${service.dailyChallenge['target'] ?? 1}',
                        style: VelloTokensPremium.bodyMedium.copyWith(
                          color: VelloTokensPremium.white.withOpacity(0.8),
                        ),
                      ),
                      // 🎁 Recompensa em XP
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
                          '🎁 +${service.dailyChallenge['reward'] ?? 0} XP',
                          style: VelloTokensPremium.labelMedium.copyWith(
                            color: VelloTokensPremium.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXXL),

          // 📅 Desafios semanais premium
          Text(
            '📅 Desafios Semanais',
            style: VelloTokensPremium.headlineLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),

          // 🔄 Lista de desafios semanais com animação
          ...List.generate(service.weeklyChallenges.length, (index) {
            final challenge = service.weeklyChallenges[index];
            print('🎯 [DEBUG] Renderizando desafio semanal $index: ${challenge['title']}'); // Debug log
            
            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 400 + (index * 150)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: VelloTokensPremium.curveDefault,
              builder: (context, animation, child) {
                return Transform.scale(
                  scale: animation,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceLG),
                    child: _buildPremiumChallengeCard(challenge),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  /// 🎯 Constrói card premium para desafio semanal
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Design consistente com tema premium
  /// - Barra de progresso visual
  /// - Informações de recompensa
  /// - Percentual de completude
  /// 
  /// 📊 DEBUG: Monitore dados de progresso e cálculos de percentual
  Widget _buildPremiumChallengeCard(Map<String, dynamic> challenge) {
    print('🎯 [DEBUG] Construindo card de desafio: ${challenge['title']}'); // Debug log
    
    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ Header do desafio
          Row(
            children: [
              // 🚩 Ícone da bandeira
              Container(
                padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSecondary,
                  borderRadius: VelloTokensPremium.radiusMD,
                  boxShadow: VelloTokensPremium.shadowSM,
                ),
                child: const Icon(
                  Icons.flag,
                  color: VelloTokensPremium.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // 📝 Título do desafio
              Expanded(
                child: Text(
                  challenge['title'] ?? 'Desafio',
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // 🎁 Badge de recompensa
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VelloTokensPremium.spaceMD,
                  vertical: VelloTokensPremium.spaceXS,
                ),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSuccess,
                  borderRadius: VelloTokensPremium.radiusFull,
                ),
                child: Text(
                  '🎁 +${challenge['reward'] ?? 0} XP',
                  style: VelloTokensPremium.labelMedium.copyWith(
                    color: VelloTokensPremium.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VelloTokensPremium.spaceXL),
          
          // 📊 Barra de progresso do desafio
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: VelloTokensPremium.slate200,
              borderRadius: VelloTokensPremium.radiusFull,
            ),
            child: ClipRRect(
              borderRadius: VelloTokensPremium.radiusFull,
              child: LinearProgressIndicator(
                value: challenge['progress'] ?? 0.0,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(
                  VelloTokensPremium.brandPrimaryPrimary,
                ),
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 📈 Informações de progresso
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 📊 Progresso numérico
              Text(
                '📊 ${challenge['current'] ?? 0}/${challenge['target'] ?? 1}',
                style: VelloTokensPremium.bodyMedium.copyWith(
                  color: VelloTokensPremium.textSecondary,
                ),
              ),
              // 📈 Percentual completo
              Text(
                '📈 ${((challenge['progress'] ?? 0.0) * 100).toInt()}% completo',
                style: VelloTokensPremium.bodyMedium.copyWith(
                  color: VelloTokensPremium.brandPrimaryPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 🏆 Exibe diálogo modal com detalhes da conquista
  /// 
  /// 💎 CARACTERÍSTICAS:
  /// - Design premium com efeito glass
  /// - Informações completas da conquista
  /// - Ícone grande e chamativo
  /// - Pontuação em XP destacada
  /// 
  /// 🎯 DEBUG: Monitore dados da conquista exibidos no modal
  void _showAchievementDetails(Map<String, dynamic> achievement) {
    print('🏆 [DEBUG] Exibindo detalhes da conquista: ${achievement['titulo']}'); // Debug log
    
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
              // 🎯 Ícone da conquista com fundo gradiente
              Container(
                padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientPrimary,
                  borderRadius: VelloTokensPremium.radiusFull,
                ),
                child: Text(
                  achievement['icone'] ?? '🏆',
                  style: const TextStyle(fontSize: 32),
                ),
              ),

              const SizedBox(height: VelloTokensPremium.spaceXL),

              // 🏷️ Título da conquista
              Text(
                achievement['titulo'] ?? 'Conquista',
                style: VelloTokensPremium.headlineLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: VelloTokensPremium.spaceLG),

              // 📝 Descrição da conquista
              Text(
                achievement['descricao'] ?? 'Descrição não disponível',
                style: VelloTokensPremium.bodyMedium,
                textAlign: TextAlign.center,
              ),

              // 🎁 Pontuação em XP (se disponível)
              if (achievement['pontos'] != null) ...[
                const SizedBox(height: VelloTokensPremium.spaceXL),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VelloTokensPremium.spaceLG,
                    vertical: VelloTokensPremium.spaceMD,
                  ),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSuccess,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: Text(
                    '🎁 +${achievement['pontos']} XP',
                    style: VelloTokensPremium.headlineSmall.copyWith(
                      color: VelloTokensPremium.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: VelloTokensPremium.spaceXXL),

              // ✅ Botão fechar
              PremiumButton(
                text: '✅ Fechar',
                variant: ButtonVariant.outline,
                width: double.infinity,
                onPressed: () {
                  print('✅ [DEBUG] Fechando detalhes da conquista'); // Debug log
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}