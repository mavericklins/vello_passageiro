import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// Tela de notificações do aplicativo Vello Mobilidade
/// Organiza notificações em três categorias: Novas, Lidas e Arquivadas
/// Utiliza TabController para navegação entre as diferentes categorias
class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({super.key});

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

/// Estado da tela de notificações com controle de abas
/// Implementa SingleTickerProviderStateMixin para suporte ao TabController
class _NotificacoesScreenState extends State<NotificacoesScreen> with SingleTickerProviderStateMixin {
  /// Controller para gerenciar as três abas de notificações
  late TabController _tabController;

  /// Cores da identidade visual Vello definidas como constantes estáticas
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// Inicializa o estado do widget e configura o TabController
  @override
  void initState() {
    super.initState();
    // Cria TabController com 3 abas (Novas, Lidas, Arquivadas)
    _tabController = TabController(length: 3, vsync: this);
  }

  /// Limpa recursos quando o widget é removido da árvore
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Constrói a interface da tela de notificações
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // Barra de aplicativo com título e abas
      appBar: AppBar(
        title: const Text(
          'Notificações',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: velloBlue,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
        // Configuração das abas na barra do aplicativo
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: velloOrange, // Cor do indicador da aba ativa
          indicatorWeight: 3, // Espessura do indicador
          labelColor: VelloTokensPremium.white, // Cor do texto da aba ativa
          unselectedLabelColor: VelloTokensPremium.white70, // Cor do texto das abas inativas
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: 'Novas'), // Aba para notificações novas
            Tab(text: 'Lidas'), // Aba para notificações lidas
            Tab(text: 'Arquivadas'), // Aba para notificações arquivadas
          ],
        ),
      ),
      // Corpo principal com visualização das abas
      body: TabBarView(
        controller: _tabController,
        children: [
          // Aba de notificações novas
          _buildNotificationTab(
            icon: Icons.notifications_active,
            title: 'Novas Notificações',
            subtitle: 'Você não tem notificações novas no momento',
            color: velloOrange,
          ),
          // Aba de notificações lidas
          _buildNotificationTab(
            icon: Icons.mark_email_read_outlined,
            title: 'Notificações Lidas',
            subtitle: 'Suas notificações lidas aparecerão aqui',
            color: VelloTokensPremium.infoCyan,
          ),
          // Aba de notificações arquivadas
          _buildNotificationTab(
            icon: Icons.archive_outlined,
            title: 'Notificações Arquivadas',
            subtitle: 'Suas notificações arquivadas aparecerão aqui',
            color: VelloTokensPremium.info,
          ),
        ],
      ),
    );
  }

  /// Constrói o conteúdo de uma aba de notificação
  /// [icon] - Ícone representativo da categoria
  /// [title] - Título da categoria de notificações
  /// [subtitle] - Subtítulo explicativo quando não há notificações
  /// [color] - Cor temática da categoria
  Widget _buildNotificationTab({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Container do ícone principal com cor temática
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 40,
              color: color,
            ),
          ),
          const SizedBox(height: 24),
          // Título da categoria
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: velloBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          // Subtítulo explicativo
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          // Card informativo sobre o propósito das notificações
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: velloCardBackground,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: VelloTokensPremium.black.withOpacity(0.04),
                  spreadRadius: 0,
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Ícone informativo
                Icon(
                  Icons.info_outline,
                  color: color,
                  size: 24,
                ),
                const SizedBox(width: 12),
                // Texto explicativo sobre as notificações
                Expanded(
                  child: Text(
                    'As notificações da Vello ajudam você a ficar por dentro de suas corridas e atualizações importantes.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}