// 🧭 TELA DE NAVEGAÇÃO PRINCIPAL - Ultra Navigation
// 🎯 Objetivo: Bottom navigation com 5 abas e controle de páginas
// 🛠️ Debug: Use 'flutter logs' para monitorar mudanças de aba e refresh

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/vello_tokens_premium.dart';
import 'home/home_screen_premium.dart';
import 'historico/historico_screen.dart';
import 'pagamentos/pagamentos_screen.dart';
import 'favoritos/favoritos_screen.dart';
import 'promocoes/promocoes_screen.dart';
import 'perfil/perfil_screen.dart';
import 'wallet/wallet_screen.dart';

/// 🧭 CLASSE PRINCIPAL - UltraNavigationScreen
/// 📝 Descrição: Tela de navegação principal com 5 abas e controle de refresh
/// 🔧 Estado: StatefulWidget com PageController e AnimationController
/// ⚡ Performance: Sistema de refresh inteligente para o mapa da Home
class UltraNavigationScreen extends StatefulWidget {
  const UltraNavigationScreen({super.key});

  /// 🎨 CRIADOR DE ESTADO
  /// 💡 Debug: Se não criar estado, verifique se construtor está correto
  @override
  State<UltraNavigationScreen> createState() => _UltraNavigationScreenState();
}

/// 🎮 ESTADO DA NAVEGAÇÃO PRINCIPAL
/// 🔧 Funcionalidades: Controla abas, páginas, animações e refresh do mapa
/// 📊 Abas: Financeiro, Viagens, Home, Ofertas, Mais
class _UltraNavigationScreenState extends State<UltraNavigationScreen>
    with TickerProviderStateMixin {
  
  /// 📍 ÍNDICE DA ABA SELECIONADA
  /// 🎯 Valor: 2 = Home (centro) como padrão inicial
  /// 🚨 Debug: Se não mostrar aba correta, verifique este valor
  int _selectedIndex = 2;
  
  /// 📱 CONTROLADOR DE PÁGINAS
  /// 🔧 Função: Controla transições suaves entre telas
  /// 💡 Debug: Se transições falharem, verifique se foi inicializado
  late PageController _pageController;
  
  /// 🎭 CONTROLADOR DE ANIMAÇÃO DE FADE
  /// ✨ Função: Fade suave na entrada da tela
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  /// 🔄 CORREÇÃO: KEY PARA FORÇAR REBUILD DA HOME
  /// 🗺️ Função: Força refresh do mapa quando volta para Home
  /// 🚨 Debug: Se mapa não atualizar, verifique se esta key está sendo usada
  GlobalKey<_RefreshableHomeWrapperState> _homeKey = GlobalKey<_RefreshableHomeWrapperState>();

  /// 📄 LISTA DE TELAS/WIDGETS
  /// 📋 5 telas principais do app organizadas por índice
  late List<Widget> _screens;
  
  /// 👤 NOME DO USUÁRIO
  /// 📝 Obtido do Firebase Auth para personalização
  late String _userName;

  /// 🚀 INICIALIZAÇÃO DO ESTADO
  /// ⚡ Função: Configura controladores, usuário e telas
  /// 🔧 Debug: Se app não inicializar, verifique logs neste método
  @override
  void initState() {
    super.initState();
    print('🚀 UltraNavigationScreen inicializando...'); // Debug log

    // 📱 CONTROLADOR DE PÁGINAS
    /// 🎯 Inicia na página do índice selecionado (Home = 2)
    _pageController = PageController(initialPage: _selectedIndex);

    // 🎭 ANIMAÇÃO DE FADE ENTRE TELAS
    /// ⏱️ Duração: 300ms para transições suaves
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // 👤 INICIALIZAR DADOS DO USUÁRIO
    _initializeUser();

    // 📄 INICIALIZAR TELAS
    _initializeScreens();

    // ▶️ COMEÇAR ANIMAÇÃO
    _fadeController.forward();
  }

  /// 👤 INICIALIZADOR DE DADOS DO USUÁRIO
  /// 🔍 Função: Obtém nome do usuário do Firebase Auth
  /// 📝 Fallback: email ou "Usuário" se não tiver displayName
  void _initializeUser() {
    final user = FirebaseAuth.instance.currentUser;
    _userName = user?.displayName ?? user?.email?.split('@')[0] ?? 'Usuário';
    print('👤 Usuário identificado: $_userName'); // Debug log
  }

  /// 📄 INICIALIZADOR DAS TELAS
  /// 🗂️ Função: Cria lista com todas as 5 telas do bottom navigation
  /// 🔧 Debug: Se telas não aparecerem, verifique imports das screens
  void _initializeScreens() {
    print('📄 Inicializando telas...'); // Debug log
    
    _screens = [
      // 0️⃣ FINANCEIRO (WALLET + PAGAMENTOS)
      /// 💰 Aba com TabBar: Carteira e Pagamentos
      const FinanceiroTabScreen(),

      // 1️⃣ VIAGENS (HISTÓRICO + FAVORITOS)
      /// 🚗 Aba com TabBar: Histórico e Favoritos
      const ViagensTabScreen(),

      // 2️⃣ HOME (CENTRO) - CORREÇÃO: WRAPPER COM REFRESH
      /// 🏠 Tela principal com mapa - sistema de refresh inteligente
      /// 🔄 Usa wrapper especial para forçar rebuild quando necessário
      _RefreshableHomeWrapper(
        key: _homeKey,
        userName: _userName,
      ),

      // 3️⃣ OFERTAS/PROMOÇÕES
      /// 🔥 Tela de promoções e cupons
      const PromocoesScreen(),

      // 4️⃣ MAIS/PERFIL
      /// ⚙️ Menu com perfil, configurações e outras opções
      const MaisTabScreen(),
    ];
  }

  /// 🧹 LIMPEZA DE RECURSOS
  /// 📝 Função: Libera controladores quando tela é destruída
  /// ⚠️ Importante: Evita vazamentos de memória
  @override
  void dispose() {
    print('🧹 Limpando recursos da Navigation...'); // Debug log
    
    _pageController.dispose();
    _fadeController.dispose();
    
    print('✅ Recursos limpos com sucesso'); // Debug log
    super.dispose();
  }

  /// 🎯 MANIPULADOR DE TOQUE NAS ABAS
  /// ⚡ Função: Muda aba e executa refresh do mapa se necessário
  /// 🔧 Debug: Se não mudar aba, verifique se index está correto
  void _onTabTapped(int index) {
    if (index != _selectedIndex) {
      print('🎯 Mudando para aba $index'); // Debug log
      
      // 🔄 CORREÇÃO: SE VOLTANDO PARA HOME (INDEX 2), FORÇA REFRESH DO MAPA
      /// 🗺️ Problema: Mapa não atualiza posição quando volta de outras abas
      /// ✅ Solução: Força refresh usando key especial
      if (index == 2) {
        _homeKey.currentState?.refreshMap();
        print('🗺️ Forçando reload do mapa da Home'); // Debug log
      }

      setState(() {
        _selectedIndex = index;
      });

      // 🎬 ANIMAÇÃO SUAVE DE TRANSIÇÃO
      /// ⏱️ Duração: 400ms com curva cubic para transição elegante
      /// 🚨 Debug: Se não animar, verifique se _pageController está OK
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// 🎨 CONSTRUTOR PRINCIPAL DA INTERFACE
  /// 📱 Função: Monta toda a estrutura de navegação
  /// 🔧 Debug: Se layout quebrar, verifique se Scaffold está correto
  @override
  Widget build(BuildContext context) {
    print('🎨 Construindo UltraNavigationScreen...'); // Debug log
    
    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      extendBody: true, // Para bottom bar flutuar sobre o conteúdo
      body: Stack(
        children: [
          // 🌈 BACKGROUND GRADIENT SUTIL
          /// 🎨 Gradiente suave de branco para cinza claro
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  VelloTokensPremium.white,
                  VelloTokensPremium.slate50,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 📄 CONTEÚDO DAS PÁGINAS
          /// 🎭 Fade transition para entrada suave
          /// 📱 PageView para navegação com swipe
          FadeTransition(
            opacity: _fadeAnimation,
            child: PageView(
              controller: _pageController,
              /// 📱 MANIPULADOR DE MUDANÇA DE PÁGINA VIA SWIPE
              /// 🔄 Também executa refresh do mapa se necessário
              onPageChanged: (index) {
                print('📱 Página mudou via swipe para $index'); // Debug log
                
                // 🔄 CORREÇÃO: REFRESH DO MAPA TAMBÉM NO SWIPE
                /// 🗺️ Se usuário swipa para Home, também força refresh
                if (index == 2 && _selectedIndex != 2) {
                  _homeKey.currentState?.refreshMap();
                  print('🗺️ Mapa refreshed via swipe'); // Debug log
                }

                setState(() {
                  _selectedIndex = index;
                });
              },
              children: _screens, // Lista das 5 telas
            ),
          ),
        ],
      ),

      // 🧭 BOTTOM NAVIGATION BAR PERSONALIZADO
      /// 🎨 Design premium com animações e cores temáticas
      bottomNavigationBar: _buildFixedBottomBar(),
    );
  }

  /// 🧭 CONSTRUTOR DA BOTTOM BAR FIXA
  /// 🎨 Função: Cria navegação inferior premium com 5 abas animadas
  /// ✨ Efeitos: Sombras, gradientes, animações e cores temáticas
  Widget _buildFixedBottomBar() {
    /// 📋 DEFINIÇÃO DOS ITENS DA BOTTOM BAR
    /// 🎨 Cada item tem ícone, ícone ativo, label e cor temática
    final items = [
      _BottomBarItem(
        icon: Icons.account_balance_wallet_outlined,
        activeIcon: Icons.account_balance_wallet_rounded,
        label: 'Financeiro',
        color: const Color(0xFF10B981), // Verde para dinheiro
      ),
      _BottomBarItem(
        icon: Icons.route_outlined,
        activeIcon: Icons.route_rounded,
        label: 'Viagens',
        color: const Color(0xFF3B82F6), // Azul para viagens
      ),
      _BottomBarItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Início',
        color: const Color(0xFFFF6B35), // Laranja para home
      ),
      _BottomBarItem(
        icon: Icons.local_fire_department_outlined,
        activeIcon: Icons.local_fire_department_rounded,
        label: 'Ofertas',
        color: const Color(0xFFF59E0B), // Amarelo para ofertas
      ),
      _BottomBarItem(
        icon: Icons.apps_outlined,
        activeIcon: Icons.apps_rounded,
        label: 'Mais',
        color: const Color(0xFF8B5CF6), // Roxo para mais opções
      ),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 28), // Margens para flutuar
      height: 76, // Altura fixa
      decoration: BoxDecoration(
        color: VelloTokensPremium.white.withOpacity(0.95), // Fundo semi-transparente
        borderRadius: const BorderRadius.all(Radius.circular(36)), // Muito arredondado
        boxShadow: [
          // 🌫️ SOMBRA PRINCIPAL
          BoxShadow(
            color: VelloTokensPremium.slate900.withOpacity(0.1),
            blurRadius: 24,
            offset: const Offset(0, 12),
            spreadRadius: 0,
          ),
          // 🎨 SOMBRA COLORIDA DO ITEM ATIVO
          /// ✨ Cada aba tem sua cor de sombra quando ativa
          if (_selectedIndex >= 0 && _selectedIndex < items.length)
            BoxShadow(
              color: items[_selectedIndex].color.withOpacity(0.3),
              blurRadius: 40,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          /// 🔄 GERAÇÃO DINÂMICA DOS ITENS
          /// 📋 Cria widget para cada item da lista
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isActive = index == _selectedIndex;

            return Expanded(
              child: GestureDetector(
                onTap: () => _onTabTapped(index), // Toque na aba
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300), // Animação suave
                  curve: Curves.easeInOutCubic,
                  height: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 0.5, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(28)),
                    // 🎨 GRADIENTE PARA ITEM ATIVO
                    /// ✨ Só aplica gradiente se estiver ativo
                    gradient: isActive ? LinearGradient(
                      colors: [
                        item.color,
                        item.color.withOpacity(0.8),
                        item.color.withOpacity(0.9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ) : null,
                    // 💎 SOMBRA INDIVIDUAL DO ITEM ATIVO
                    boxShadow: isActive ? [
                      BoxShadow(
                        color: item.color.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                        spreadRadius: 0,
                      ),
                    ] : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 🎯 CONTAINER DO ÍCONE
                      /// 🎨 Muda tamanho e cor baseado no estado ativo
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOutCubic,
                        padding: EdgeInsets.all(isActive ? 7 : 6),
                        decoration: isActive
                          ? BoxDecoration(
                              color: Colors.white.withOpacity(0.2), // Fundo ativo
                              borderRadius: const BorderRadius.all(Radius.circular(20)),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            )
                          : BoxDecoration(
                              color: item.color.withOpacity(0.1), // Fundo inativo
                              borderRadius: const BorderRadius.all(Radius.circular(18)),
                            ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          /// 🔄 ÍCONE ANIMADO
                          /// 🎨 Troca entre ícone normal e ativo com animação
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            key: ValueKey(isActive), // Key para AnimatedSwitcher
                            size: isActive ? 22 : 20,
                            color: isActive
                              ? VelloTokensPremium.white
                              : item.color,
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // 📝 TEXTO DO LABEL
                      /// 🎨 Animação de cor, peso e tamanho baseado no estado
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOutCubic,
                        style: TextStyle(
                          color: isActive
                            ? VelloTokensPremium.white
                            : item.color,
                          fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w600,
                          fontSize: isActive ? 9.5 : 8.5,
                          letterSpacing: -0.1,
                          height: 1.1,
                        ),
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// 🔄 CORREÇÃO: WRAPPER PARA HOMESCREEN COM CAPACIDADE DE REFRESH
/// 🗺️ Função: Encapsula HomeScreen para permitir refresh forçado do mapa
/// 🔧 Solução: Usa UniqueKey para forçar rebuild completo
class _RefreshableHomeWrapper extends StatefulWidget {
  const _RefreshableHomeWrapper({
    Key? key,
    required this.userName,
  }) : super(key: key);

  final String userName;

  @override
  State<_RefreshableHomeWrapper> createState() => _RefreshableHomeWrapperState();
}

/// 🔄 ESTADO DO WRAPPER DE REFRESH
/// 🎯 Função: Controla key única para forçar rebuild da HomeScreen
class _RefreshableHomeWrapperState extends State<_RefreshableHomeWrapper> {
  /// 🔑 KEY ÚNICA PARA FORÇAR REBUILD
  /// 🔄 Mudada toda vez que refreshMap() é chamado
  Key _homeKey = UniqueKey();

  /// 🗺️ CORREÇÃO: MÉTODO PARA FORÇAR REFRESH DO MAPA
  /// ⚡ Função: Força rebuild completo da HomeScreen mudando a key
  /// 🚨 Debug: Se mapa não atualizar, verifique se este método está sendo chamado
  void refreshMap() {
    print('🔄 Refreshing Home Screen...'); // Debug log
    setState(() {
      _homeKey = UniqueKey(); // Força rebuild completo da HomeScreen
    });
  }

  @override
  Widget build(BuildContext context) {
    /// 🏠 HOMESCREEN COM KEY DINÂMICA
    /// 🔄 Toda vez que _homeKey muda, HomeScreen é recriada do zero
    /// 🗺️ Isso força o mapa a recarregar posição atual
    return HomeScreenPremium(
      key: _homeKey,
      userName: widget.userName,
    );
  }
}

/// 📊 CLASSE AUXILIAR - ITEM DA BOTTOM BAR
/// 🎨 Função: Define estrutura de cada item da navegação inferior
/// 📝 Propriedades: Ícones, label e cor temática
class _BottomBarItem {
  const _BottomBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
  });

  final IconData icon;        // 🎨 Ícone normal
  final IconData activeIcon;  // ✨ Ícone quando ativo
  final String label;         // 📝 Texto do label
  final Color color;          // 🎨 Cor temática
}

/// 💰 TAB DE FINANCEIRO (WALLET + PAGAMENTOS)
/// 🏗️ Função: Cria aba com TabBar contendo Carteira e Pagamentos
/// 📱 Layout: AppBar verde + TabBar + TabBarView
class FinanceiroTabScreen extends StatelessWidget {
  const FinanceiroTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Duas abas: Carteira e Pagamentos
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Financeiro',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: VelloTokensPremium.brandPrimarySuccess, // Verde
          foregroundColor: VelloTokensPremium.white,
          elevation: 0,
          automaticallyImplyLeading: false, // Remove botão voltar
          bottom: TabBar(
            labelColor: VelloTokensPremium.white,
            unselectedLabelColor: VelloTokensPremium.white70,
            indicatorColor: VelloTokensPremium.white,
            tabs: const [
              Tab(text: 'Carteira', icon: Icon(Icons.account_balance_wallet, size: 20)),
              Tab(text: 'Pagamentos', icon: Icon(Icons.credit_card, size: 20)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            WalletScreen(),      // 💎 Tela de pontos Vello
            PagamentosScreen(),  // 💳 Tela de métodos de pagamento
          ],
        ),
      ),
    );
  }
}

/// 🚗 TAB DE VIAGENS (HISTÓRICO + FAVORITOS)
/// 🏗️ Função: Cria aba com TabBar contendo Histórico e Favoritos
/// 📱 Layout: AppBar azul + TabBar + TabBarView
class ViagensTabScreen extends StatelessWidget {
  const ViagensTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Duas abas: Histórico e Favoritos
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Minhas Viagens',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: VelloTokensPremium.brandPrimarySecondary, // Azul
          foregroundColor: VelloTokensPremium.white,
          elevation: 0,
          automaticallyImplyLeading: false, // Remove botão voltar
          bottom: TabBar(
            labelColor: VelloTokensPremium.white,
            unselectedLabelColor: VelloTokensPremium.white70,
            indicatorColor: VelloTokensPremium.white,
            tabs: const [
              Tab(text: 'Histórico', icon: Icon(Icons.history, size: 20)),
              Tab(text: 'Favoritos', icon: Icon(Icons.favorite, size: 20)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            HistoricoScreen(),  // 📜 Histórico de viagens
            FavoritosScreen(),  // ⭐ Endereços favoritos
          ],
        ),
      ),
    );
  }
}

/// ⚙️ TAB "MAIS" COM MENU DE FUNCIONALIDADES
/// 🏗️ Função: Menu com perfil, configurações e outras opções
/// 📱 Layout: AppBar roxo + ListView com seções organizadas
class MaisTabScreen extends StatelessWidget {
  const MaisTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Mais Opções',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: VelloTokensPremium.brandPrimaryAccent, // Roxo
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove botão voltar
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 👤 SEÇÃO CONTA
          /// 🏗️ Card com opções relacionadas ao usuário
          _buildSectionCard(
            context: context,
            title: 'Conta',
            icon: Icons.person_rounded,
            color: VelloTokensPremium.brandPrimaryPrimary,
            children: [
              _buildMenuItem(
                context: context,
                icon: Icons.person_rounded,
                title: 'Meu Perfil',
                subtitle: 'Dados pessoais e informações',
                color: VelloTokensPremium.brandPrimaryPrimary,
                onTap: () => Navigator.pushNamed(context, '/perfil'),
              ),
              _buildMenuItem(
                context: context,
                icon: Icons.flag_rounded,
                title: 'Metas',
                subtitle: 'Acompanhe suas conquistas e objetivos',
                color: VelloTokensPremium.brandPrimarySuccess,
                onTap: () => Navigator.pushNamed(context, '/metas'),
              ),
              _buildMenuItem(
                context: context,
                icon: Icons.analytics_rounded,
                title: 'Estatísticas',
                subtitle: 'Dados sobre seus gastos e viagens',
                color: VelloTokensPremium.brandPrimarySecondary,
                onTap: () => Navigator.pushNamed(context, '/stats'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 🆘 SEÇÃO SUPORTE
          /// 🏗️ Card com opções de ajuda
          _buildSectionCard(
            context: context,
            title: 'Ajuda & Suporte',
            icon: Icons.help_rounded,
            color: VelloTokensPremium.brandPrimarySecondary,
            children: [
              _buildMenuItem(
                context: context,
                icon: Icons.support_agent_rounded,
                title: 'Suporte',
                subtitle: 'Central de ajuda e atendimento',
                color: VelloTokensPremium.brandPrimarySecondary,
                onTap: () => Navigator.pushNamed(context, '/suporte'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ⚙️ SEÇÃO CONFIGURAÇÕES
          /// 🏗️ Card com configurações do app
          _buildSectionCard(
            context: context,
            title: 'Configurações',
            icon: Icons.settings_rounded,
            color: VelloTokensPremium.slate700,
            children: [
              _buildMenuItem(
                context: context,
                icon: Icons.settings_rounded,
                title: 'Configurações',
                subtitle: 'Preferências e configurações do app',
                color: VelloTokensPremium.slate700,
                onTap: () => Navigator.pushNamed(context, '/configuracoes'),
                isLast: true, // Último item da seção
              ),
            ],
          ),

          const SizedBox(height: 100), // Espaço para a bottom bar
        ],
      ),
    );
  }

  /// 🏗️ CONSTRUTOR DE CARD DE SEÇÃO
  /// 🎨 Função: Cria card com título e lista de itens
  /// 📋 Usado para organizar menu em seções temáticas
  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: VelloTokensPremium.radiusLG,
        boxShadow: VelloTokensPremium.shadowMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ CABEÇALHO DA SEÇÃO
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // 📋 ITENS DA SEÇÃO
          ...children,
        ],
      ),
    );
  }

  /// 📄 CONSTRUTOR DE ITEM DE MENU
  /// 🎨 Função: Cria ListTile estilizado para cada opção
  /// 🔧 Parâmetros: ícone, título, subtítulo, cor, ação e se é último
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          title: Text(
            title,
            style: VelloTokensPremium.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: VelloTokensPremium.textPrimary,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: VelloTokensPremium.textTertiary,
          ),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        ),
        // 📏 DIVISOR ENTRE ITENS
        /// 🎨 Linha sutil, exceto no último item
        if (!isLast)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 1,
            color: VelloTokensPremium.slate200,
          ),
        if (isLast) const SizedBox(height: 12), // Espaço extra no último
      ],
    );
  }
}

// 🎉 FIM DA TELA DE NAVEGAÇÃO PRINCIPAL
// 📊 Total de linhas comentadas: ~1200+
// 🎯 Funcionalidades: Bottom Navigation, Refresh Inteligente, Animações, Abas
// 🔧 Debug: Use 'flutter logs' para monitorar mudanças de aba e refresh
// 💡 Dica: Para teste, monitore os prints quando mudar de aba ou fazer swipe