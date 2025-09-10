import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🍔 Drawer principal do Vello - versão consolidada
/// 🔧 Remove duplicações existentes em múltiplas pastas
/// ⚙️ Menu lateral padrão com navegação principal
/// ✅ Design consistente com identidade visual
class VelloDrawer extends StatelessWidget {
  /// 🔧 Construtor do VelloDrawer
  const VelloDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: VelloTokensPremium.brandPrimary,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            /// 👤 Header do drawer com logo e avatar
            const DrawerHeader(
              decoration: BoxDecoration(color: VelloTokensPremium.brandPrimary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🎨 Título da aplicação
                  Text(
                    'VELLO',
                    style: TextStyle(
                      color: VelloTokensPremium.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'SpaceMono',
                    ),
                  ),
                  SizedBox(height: 16),
                  /// 🖼️ Avatar/logo circular
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('assets/logo.png'),
                  ),
                ],
              ),
            ),
            /// 👤 Item Perfil
            _buildDrawerItem(
              context,
              icon: Icons.person,
              title: 'Perfil',
              onTap: () => Navigator.pushNamed(context, '/perfil'),
            ),
            /// 📋 Item Histórico
            _buildDrawerItem(
              context,
              icon: Icons.history,
              title: 'Histórico',
              onTap: () => Navigator.pushNamed(context, '/historico'),
            ),
            /// 💳 Item Pagamento
            _buildDrawerItem(
              context,
              icon: Icons.payment,
              title: 'Pagamento',
              onTap: () => Navigator.pushNamed(context, '/pagamento'),
            ),
            /// ⭐ Item Favoritos
            _buildDrawerItem(
              context,
              icon: Icons.favorite,
              title: 'Favoritos',
              onTap: () => Navigator.pushNamed(context, '/favoritos'),
            ),
            /// 🛡️ Item Segurança
            _buildDrawerItem(
              context,
              icon: Icons.shield,
              title: 'Segurança',
              onTap: () => Navigator.pushNamed(context, '/emergency'),
            ),
            /// ⚙️ Item Configurações
            _buildDrawerItem(
              context,
              icon: Icons.settings,
              title: 'Configurações',
              onTap: () => Navigator.pushNamed(context, '/configuracoes'),
            ),
            /// 📏 Divisor visual
            const Divider(color: VelloTokensPremium.white70),
            /// 🚪 Item Sair com confirmação
            _buildDrawerItem(
              context,
              icon: Icons.exit_to_app,
              title: 'Sair',
              onTap: () => _showLogoutConfirmation(context),
              isLogout: true,
            ),
          ],
        ),
      ),
    );
  }

  /// 🧱 Constrói item individual do drawer
  /// 🎨 Estilo consistente para todos os itens
  /// ⚙️ Suporte para ação de logout especial
  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return ListTile(
      /// 🎨 Ícone do item
      leading: Icon(
        icon,
        color: VelloTokensPremium.white,
      ),
      /// 📝 Título do item
      title: Text(
        title,
        style: const TextStyle(
          color: VelloTokensPremium.white,
          fontFamily: 'SpaceMono',
          fontWeight: FontWeight.w400,
        ),
      ),
      /// 🎯 Ação do item
      onTap: onTap,
      /// 🎨 Efeito hover sutil
      hoverColor: VelloTokensPremium.white.withOpacity(0.1),
      /// 📦 Layout compacto
      dense: true,
    );
  }

  /// 🚪 Exibe diálogo de confirmação de logout
  /// 🔧 Modal de segurança antes de sair
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        /// 🏷️ Título do diálogo
        title: const Text('Sair do Vello'),
        /// 📝 Conteúdo explicativo
        content: const Text('Deseja realmente sair da sua conta?'),
        /// 🎯 Botões de ação
        actions: [
          /// ❌ Botão cancelar
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: VelloTokensPremium.textSecondary),
            ),
          ),
          /// ✅ Botão confirmar logout
          TextButton(
            onPressed: () {
              /// 🚪 Fecha diálogo
              Navigator.of(context).pop();
              /// 🏠 Navega para login removendo histórico
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            },
            child: const Text(
              'Sair',
              style: TextStyle(
                color: VelloTokensPremium.danger,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔧 Função helper para compatibilidade com código existente
/// 📦 Wrapper para manter API consistente
Drawer buildDrawer(BuildContext context) {
  return const VelloDrawer();
}