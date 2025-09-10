import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../services/auth_service.dart';
import '../../core/logger_service.dart';

/// 🎭 Drawer principal com confirmação de logout
/// 🔧 Menu lateral com navegação e segurança de saída
/// ⚙️ Integra com serviço de autenticação
/// ✅ Design consistente com identidade Vello
class DrawerWithLogoutConfirmation extends StatefulWidget {
  /// 👤 Nome do usuário logado
  final String? userName;
  /// 📧 Email do usuário logado
  final String? userEmail;
  /// 🎨 URL do avatar do usuário (opcional)
  final String? avatarUrl;

  /// 🔧 Construtor do DrawerWithLogoutConfirmation
  const DrawerWithLogoutConfirmation({
    Key? key,
    this.userName,
    this.userEmail,
    this.avatarUrl,
  }) : super(key: key);

  @override
  State<DrawerWithLogoutConfirmation> createState() => _DrawerWithLogoutConfirmationState();
}

/// 🔧 Estado interno do drawer com logout
class _DrawerWithLogoutConfirmationState extends State<DrawerWithLogoutConfirmation>
    with SingleTickerProviderStateMixin {
  /// 🎭 Controlador de animação para efeitos
  late AnimationController _animationController;
  /// 📈 Animação de slide para itens do menu
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa animações do drawer
    _animationController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    /// 📈 Animação de entrada dos itens
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    /// ▶️ Inicia animação
    _animationController.forward();
  }

  @override
  void dispose() {
    /// 🧹 Limpeza do controlador
    _animationController.dispose();
    super.dispose();
  }

  /// 🚪 Exibe diálogo de confirmação de logout
  /// 🔧 Modal com opções de cancelar ou confirmar
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: false, // 🔒 Não fecha ao tocar fora
      builder: (context) => AlertDialog(
        /// 🎨 Ícone e título do diálogo
        title: Row(
          children: [
            /// 🚪 Ícone de saída
            Container(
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
            const SizedBox(width: VelloTokensPremium.spaceM),
            const Text('Sair do Vello'),
          ],
        ),
        /// 📝 Conteúdo do diálogo
        content: const Text(
          'Tem certeza que deseja sair da sua conta?\n\nVocê precisará fazer login novamente para usar o aplicativo.',
          style: TextStyle(height: 1.4),
        ),
        /// 🎯 Botões de ação
        actions: [
          /// ❌ Botão cancelar
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: VelloTokensPremium.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          /// ✅ Botão confirmar logout
          ElevatedButton(
            onPressed: () => _performLogout(),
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
        /// 🎨 Estilo do diálogo
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusMedium,
        ),
      ),
    );
  }

  /// 🚪 Executa o logout do usuário
  /// 🔧 Chama serviço de auth e navega para login
  Future<void> _performLogout() async {
    try {
      /// 🔄 Fecha diálogo de confirmação
      Navigator.of(context).pop();
      
      /// 🔄 Fecha drawer
      Navigator.of(context).pop();

      /// 🚪 Executa logout no serviço de autenticação
      await AuthService.logout();

      /// 📝 Log da ação
      LoggerService.info('👤 Usuário realizou logout com sucesso', context: 'DrawerLogout');

      /// 🏠 Navega para tela de login removendo histórico
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false, // 🗑️ Remove todas as rotas anteriores
        );
      }
    } catch (e) {
      /// ❌ Trata erro no logout
      LoggerService.error('🐛 Erro ao realizar logout: $e', context: 'DrawerLogout');
      
      /// 🚨 Exibe mensagem de erro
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

  /// 🧱 Constrói item do menu do drawer
  /// 🎨 Item animado com design consistente
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
    int index = 0,
  }) {
    return SlideTransition(
      position: _slideAnimation,
      child: AnimatedContainer(
        duration: VelloTokensPremium.animationFast,
        margin: const EdgeInsets.symmetric(
          horizontal: VelloTokensPremium.spaceM,
          vertical: 2,
        ),
        child: ListTile(
          /// 🎨 Ícone com container colorido
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isLogout 
                  ? VelloTokensPremium.danger.withOpacity(0.1)
                  : VelloTokensPremium.brandPrimary.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusSmall,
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
    );
  }

  /// 👤 Constrói header do drawer com informações do usuário
  /// 🎨 Design premium com gradiente e avatar
  Widget _buildDrawerHeader() {
    return Container(
      height: 200,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🎨 Avatar do usuário ou ícone padrão
            CircleAvatar(
              radius: 32,
              backgroundColor: VelloTokensPremium.white.withOpacity(0.2),
              backgroundImage: widget.avatarUrl != null 
                  ? NetworkImage(widget.avatarUrl!)
                  : null,
              child: widget.avatarUrl == null
                  ? const Icon(
                      Icons.person,
                      size: 32,
                      color: VelloTokensPremium.white,
                    )
                  : null,
            ),
            const SizedBox(height: VelloTokensPremium.spaceM),
            /// 👤 Nome do usuário
            Text(
              widget.userName ?? 'Usuário Vello',
              style: const TextStyle(
                color: VelloTokensPremium.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            /// 📧 Email do usuário
            Text(
              widget.userEmail ?? 'usuario@vello.com',
              style: TextStyle(
                color: VelloTokensPremium.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      /// 🎨 Container principal com cor de fundo
      child: Container(
        color: VelloTokensPremium.slate900,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            /// 👤 Header com informações do usuário
            _buildDrawerHeader(),

            const SizedBox(height: VelloTokensPremium.spaceM),

            /// 📱 Itens do menu principal
            _buildDrawerItem(
              icon: Icons.person_outline,
              title: 'Meu Perfil',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/profile');
              },
              index: 0,
            ),
            _buildDrawerItem(
              icon: Icons.history,
              title: 'Histórico de Viagens',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/history');
              },
              index: 1,
            ),
            _buildDrawerItem(
              icon: Icons.payment,
              title: 'Formas de Pagamento',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/payment-methods');
              },
              index: 2,
            ),
            _buildDrawerItem(
              icon: Icons.favorite_outline,
              title: 'Endereços Favoritos',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/favorites');
              },
              index: 3,
            ),
            _buildDrawerItem(
              icon: Icons.shield_outlined,
              title: 'Segurança',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/security');
              },
              index: 4,
            ),
            _buildDrawerItem(
              icon: Icons.settings_outlined,
              title: 'Configurações',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              },
              index: 5,
            ),
            _buildDrawerItem(
              icon: Icons.help_outline,
              title: 'Ajuda e Suporte',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/support');
              },
              index: 6,
            ),

            /// 📏 Divisor visual
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: VelloTokensPremium.spaceL,
                vertical: VelloTokensPremium.spaceM,
              ),
              child: Divider(
                color: VelloTokensPremium.white24,
                height: 1,
              ),
            ),

            /// 🚪 Item de logout com confirmação
            _buildDrawerItem(
              icon: Icons.logout,
              title: 'Sair',
              onTap: _showLogoutConfirmation,
              isLogout: true,
              index: 7,
            ),

            const SizedBox(height: VelloTokensPremium.spaceL),
          ],
        ),
      ),
    );
  }
}