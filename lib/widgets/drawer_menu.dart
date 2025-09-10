import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../services/auth_service.dart';
import '../../core/logger_service.dart';

/// 🍔 Menu drawer principal do aplicativo Vello
/// 🔧 Navegação lateral com design premium
/// ⚙️ Integra com sistema de autenticação
/// ✅ Animações e efeitos visuais consistentes
class DrawerMenu extends StatefulWidget {
  /// 👤 Dados do usuário logado
  final Map<String, dynamic>? userData;
  /// 🎯 Callback para navegação personalizada (opcional)
  final Function(String route)? onNavigate;

  /// 🔧 Construtor do DrawerMenu
  const DrawerMenu({
    Key? key,
    this.userData,
    this.onNavigate,
  }) : super(key: key);

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

/// 🔧 Estado interno do menu drawer
class _DrawerMenuState extends State<DrawerMenu>
    with TickerProviderStateMixin {
  /// 🎭 Controlador de animação principal
  late AnimationController _mainAnimationController;
  /// 🎭 Controlador para animação de logout
  late AnimationController _logoutAnimationController;
  
  /// 📈 Animação de fade para entrada dos itens
  late Animation<double> _fadeAnimation;
  /// 📈 Animação de slide para itens do menu
  late Animation<Offset> _slideAnimation;
  /// 🔴 Animação de pulsação para botão de logout
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa controladores de animação
    _mainAnimationController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    _logoutAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    /// 📈 Configura animações
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainAnimationController,
      curve: Curves.elasticOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _logoutAnimationController,
      curve: Curves.elasticInOut,
    ));

    /// ▶️ Inicia animações
    _mainAnimationController.forward();
    _logoutAnimationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    /// 🧹 Limpeza dos controladores
    _mainAnimationController.dispose();
    _logoutAnimationController.dispose();
    super.dispose();
  }

  /// 🎨 Obtém dados do usuário com fallbacks
  /// 🔧 Retorna informações seguras mesmo sem dados
  Map<String, String> get _userInfo {
    return {
      'name': widget.userData?['name'] ?? 'Usuário Vello',
      'email': widget.userData?['email'] ?? 'usuario@vello.com',
      'avatar': widget.userData?['avatar'] ?? '',
      'level': widget.userData?['level'] ?? 'Bronze',
      'points': widget.userData?['points']?.toString() ?? '0',
    };
  }

  /// 🏠 Navega para rota especificada
  /// 🔧 Fecha drawer e executa navegação
  void _navigateToRoute(String route) {
    Navigator.pop(context); // 🚪 Fecha drawer primeiro
    
    if (widget.onNavigate != null) {
      /// 🎯 Usa callback personalizado se fornecido
      widget.onNavigate!(route);
    } else {
      /// 🚀 Navegação padrão
      Navigator.pushNamed(context, route);
    }
    
    /// 📝 Log da navegação
    LoggerService.info('🧭 Navegação para rota: $route', context: 'DrawerMenu');
  }

  /// 🚪 Executa logout com confirmação
  /// 🔧 Exibe diálogo antes de deslogar
  Future<void> _handleLogout() async {
    final confirmed = await _showLogoutConfirmation();
    if (confirmed == true) {
      await _performLogout();
    }
  }

  /// ❓ Exibe diálogo de confirmação de logout
  /// 🎨 Modal estilizado com design Vello
  Future<bool?> _showLogoutConfirmation() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        /// 🎨 Design premium do diálogo
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLarge,
        ),
        title: Row(
          children: [
            /// 🚪 Ícone animado de logout
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: VelloTokensPremium.warning.withOpacity(0.1),
                      borderRadius: VelloTokensPremium.radiusSmall,
                    ),
                    child: const Icon(
                      Icons.logout,
                      color: VelloTokensPremium.warning,
                      size: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: VelloTokensPremium.spaceM),
            const Text(
              'Confirmar Saída',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: const Text(
          'Tem certeza que deseja sair da sua conta?\n\nVocê precisará fazer login novamente para continuar usando o Vello.',
          style: TextStyle(height: 1.4),
        ),
        actions: [
          /// ❌ Botão cancelar
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: VelloTokensPremium.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          /// ✅ Botão confirmar
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: VelloTokensPremium.danger,
              foregroundColor: VelloTokensPremium.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: VelloTokensPremium.radiusSmall,
              ),
            ),
            child: const Text(
              'Sair',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  /// 🚪 Executa o processo de logout
  /// 🔧 Chama serviço e redireciona para login
  Future<void> _performLogout() async {
    try {
      /// 🚪 Fecha drawer
      Navigator.pop(context);

      /// 🔄 Executa logout no serviço
      await AuthService.logout();
      
      /// 📝 Log de sucesso
      LoggerService.info('👤 Logout realizado com sucesso', context: 'DrawerMenu');

      /// 🏠 Redireciona para login
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    } catch (e) {
      /// ❌ Trata erro no logout
      LoggerService.error('🐛 Erro no logout: $e', context: 'DrawerMenu');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Erro ao sair. Tente novamente.'),
            backgroundColor: VelloTokensPremium.danger,
          ),
        );
      }
    }
  }

  /// 🧱 Constrói header premium do drawer
  /// 🎨 Design gradient com informações do usuário
  Widget _buildPremiumHeader() {
    final userInfo = _userInfo;
    
    return Container(
      height: 240,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            VelloTokensPremium.brandPrimary,
            VelloTokensPremium.brandPrimaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: DrawerHeader(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(VelloTokensPremium.spaceL),
        decoration: const BoxDecoration(color: Colors.transparent),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 👤 Avatar e informações básicas
              Row(
                children: [
                  /// 🖼️ Avatar do usuário
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: VelloTokensPremium.white.withOpacity(0.2),
                    backgroundImage: userInfo['avatar']!.isNotEmpty
                        ? NetworkImage(userInfo['avatar']!)
                        : null,
                    child: userInfo['avatar']!.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 28,
                            color: VelloTokensPremium.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: VelloTokensPremium.spaceM),
                  /// 📝 Nome e nível
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userInfo['name']!,
                          style: const TextStyle(
                            color: VelloTokensPremium.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        /// 🏆 Badge de nível
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: VelloTokensPremium.white.withOpacity(0.2),
                            borderRadius: VelloTokensPremium.radiusSmall,
                          ),
                          child: Text(
                            '🏆 ${userInfo['level']}',
                            style: TextStyle(
                              color: VelloTokensPremium.white.withOpacity(0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: VelloTokensPremium.spaceM),
              
              /// 📧 Email do usuário
              Text(
                userInfo['email']!,
                style: TextStyle(
                  color: VelloTokensPremium.white.withOpacity(0.8),
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: VelloTokensPremium.spaceS),
              
              /// 💰 Pontos do usuário
              Row(
                children: [
                  const Icon(
                    Icons.stars,
                    color: VelloTokensPremium.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${userInfo['points']} pontos',
                    style: TextStyle(
                      color: VelloTokensPremium.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🧱 Constrói item animado do menu
  /// 🎨 Item com slide animation e efeitos visuais
  Widget _buildAnimatedMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
    int index = 0,
  }) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: VelloTokensPremium.spaceM,
            vertical: 2,
          ),
          child: ListTile(
            /// 🎨 Ícone com container estilizado
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isLogout
                    ? VelloTokensPremium.danger.withOpacity(0.1)
                    : VelloTokensPremium.brandPrimary.withOpacity(0.1),
                borderRadius: VelloTokensPremium.radiusSmall,
                border: Border.all(
                  color: isLogout
                      ? VelloTokensPremium.danger.withOpacity(0.2)
                      : VelloTokensPremium.brandPrimary.withOpacity(0.2),
                ),
              ),
              child: Icon(
                icon,
                color: isLogout
                    ? VelloTokensPremium.danger
                    : VelloTokensPremium.brandPrimary,
                size: 20,
              ),
            ),
            /// 📝 Título do item
            title: Text(
              title,
              style: TextStyle(
                color: isLogout
                    ? VelloTokensPremium.danger
                    : VelloTokensPremium.white,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            /// 🎯 Seta indicativa (exceto logout)
            trailing: !isLogout
                ? Icon(
                    Icons.chevron_right,
                    color: VelloTokensPremium.white.withOpacity(0.6),
                    size: 20,
                  )
                : null,
            /// 🎯 Ação do item
            onTap: onTap,
            /// 🎨 Efeitos visuais
            shape: RoundedRectangleBorder(
              borderRadius: VelloTokensPremium.radiusSmall,
            ),
            hoverColor: VelloTokensPremium.white.withOpacity(0.1),
            splashColor: VelloTokensPremium.white.withOpacity(0.2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      /// 🎨 Container principal com fundo escuro
      child: Container(
        color: VelloTokensPremium.slate900,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            /// 👤 Header premium do usuário
            _buildPremiumHeader(),

            const SizedBox(height: VelloTokensPremium.spaceM),

            /// 📱 Itens principais do menu
            _buildAnimatedMenuItem(
              icon: Icons.person_outline,
              title: 'Meu Perfil',
              onTap: () => _navigateToRoute('/profile'),
              index: 0,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.history,
              title: 'Histórico de Viagens',
              onTap: () => _navigateToRoute('/trips-history'),
              index: 1,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.stars_outlined,
              title: 'Programa de Pontos',
              onTap: () => _navigateToRoute('/points-program'),
              index: 2,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.payment,
              title: 'Formas de Pagamento',
              onTap: () => _navigateToRoute('/payment-methods'),
              index: 3,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.favorite_outline,
              title: 'Endereços Favoritos',
              onTap: () => _navigateToRoute('/favorite-addresses'),
              index: 4,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.shield_outlined,
              title: 'Segurança',
              onTap: () => _navigateToRoute('/security'),
              index: 5,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.settings_outlined,
              title: 'Configurações',
              onTap: () => _navigateToRoute('/settings'),
              index: 6,
            ),
            _buildAnimatedMenuItem(
              icon: Icons.help_outline,
              title: 'Ajuda e Suporte',
              onTap: () => _navigateToRoute('/help-support'),
              index: 7,
            ),

            /// 📏 Divisor visual elegante
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: VelloTokensPremium.spaceL,
                vertical: VelloTokensPremium.spaceL,
              ),
              child: Divider(
                color: VelloTokensPremium.white24,
                height: 1,
                thickness: 1,
              ),
            ),

            /// 🚪 Item de logout com animação especial
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0, // Remover pulsação constante, usar apenas no diálogo
                  child: _buildAnimatedMenuItem(
                    icon: Icons.logout,
                    title: 'Sair da Conta',
                    onTap: _handleLogout,
                    isLogout: true,
                    index: 8,
                  ),
                );
              },
            ),

            const SizedBox(height: VelloTokensPremium.spaceXL),
          ],
        ),
      ),
    );
  }
}