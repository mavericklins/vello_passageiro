import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/common/vello_card.dart';
import '../../widgets/common/vello_button.dart';
import '../../routes/app_routes.dart';

/// 🆘 TELA DE SUPORTE PRINCIPAL
/// Classe que gerencia central de ajuda e atendimento ao usuário
/// ✅ Funciona com múltiplos canais de contato e FAQ
class SuporteScreen extends StatelessWidget {
  const SuporteScreen({super.key});

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa de suporte com opções de contato
  /// ✅ Retorna interface organizada em seções
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VelloTokensPremium.whiteBackground,
      // 🏠 APP BAR SIMPLES
      appBar: AppBar(
        title: const Text(
          'Central de Ajuda',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: VelloTokensPremium.brandPrimary,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
      ),
      // 📱 CORPO PRINCIPAL COM SCROLL
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📞 SEÇÃO DE CONTATOS RÁPIDOS
            const Text(
              'Contato Rápido',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // 🎛️ ROW COM 3 OPÇÕES DE CONTATO
            Row(
              children: [
                // 💬 CHAT ONLINE
                Expanded(
                  child: VelloCard.standard(
                    padding: const EdgeInsets.all(16),
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.chatbotSupport);
                    },
                    child: const Column(
                      children: [
                        Icon(
                          Icons.chat_bubble,
                          color: VelloTokensPremium.brandPrimary,
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Chat',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Atendimento online',
                          style: TextStyle(
                            fontSize: 12,
                            color: VelloTokensPremium.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // 📞 LIGAÇÃO TELEFÔNICA
                Expanded(
                  child: VelloCard.standard(
                    padding: const EdgeInsets.all(16),
                    onTap: () {
                      _makePhoneCall('08001234567');
                    },
                    child: const Column(
                      children: [
                        Icon(
                          Icons.phone,
                          color: VelloTokensPremium.success,
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Ligar',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '0800 123 4567',
                          style: TextStyle(
                            fontSize: 12,
                            color: VelloTokensPremium.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // 📱 WHATSAPP
                Expanded(
                  child: VelloCard.standard(
                    padding: const EdgeInsets.all(16),
                    onTap: () {
                      _openWhatsApp();
                    },
                    child: const Column(
                      children: [
                        Icon(
                          Icons.message,
                          color: VelloTokensPremium.success,
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'WhatsApp',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Mensagem rápida',
                          style: TextStyle(
                            fontSize: 12,
                            color: VelloTokensPremium.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ❓ SEÇÃO DE FAQ
            const Text(
              'Perguntas Frequentes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // 📋 CARD COM PERGUNTAS FREQUENTES
            VelloCard.standard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ❓ Pergunta 1: Como solicitar corrida
                  _buildFaqItem(
                    question: 'Como solicitar uma corrida?',
                    answer: 'Abra o app, defina seu destino e toque em "Solicitar Corrida".',
                  ),
                  const Divider(),
                  // ❓ Pergunta 2: Como cancelar viagem
                  _buildFaqItem(
                    question: 'Como cancelar uma viagem?',
                    answer: 'Você pode cancelar através do botão "Cancelar" na tela de busca.',
                  ),
                  const Divider(),
                  // ❓ Pergunta 3: Métodos de pagamento
                  _buildFaqItem(
                    question: 'Métodos de pagamento aceitos?',
                    answer: 'Aceitamos cartões de crédito, débito, PIX e dinheiro.',
                  ),
                  const Divider(),
                  // ❓ Pergunta 4: Como avaliar motorista
                  _buildFaqItem(
                    question: 'Como avaliar o motorista?',
                    answer: 'Ao final da viagem, você pode dar uma nota de 1 a 5 estrelas.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 🚨 SEÇÃO DE REPORTAR PROBLEMAS
            const Text(
              'Reportar Problema',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // 📋 CARD COM OPÇÕES DE REPORTE
            VelloCard.standard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🚨 Problema com viagem
                  _buildReportItem(
                    icon: Icons.error,
                    title: 'Problema com a Viagem',
                    subtitle: 'Motorista não chegou, cobrança incorreta, etc.',
                    color: VelloTokensPremium.danger,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.reportIncident);
                    },
                  ),
                  const Divider(),
                  // 🐛 Bug no app
                  _buildReportItem(
                    icon: Icons.bug_report,
                    title: 'Problema no App',
                    subtitle: 'Erro técnico, travamento, funcionalidade',
                    color: VelloTokensPremium.warning,
                    onTap: () {
                      _showBugReportDialog(context);
                    },
                  ),
                  const Divider(),
                  // 💡 Sugestão
                  _buildReportItem(
                    icon: Icons.feedback,
                    title: 'Sugestão',
                    subtitle: 'Envie sua ideia para melhorar o app',
                    color: VelloTokensPremium.info,
                    onTap: () {
                      _showSuggestionDialog(context);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// ❓ CONSTRUÇÃO DE ITEM DE FAQ
  /// Cria ExpansionTile para pergunta e resposta
  /// ✅ Retorna widget expansível com pergunta/resposta
  /// @param question Pergunta da FAQ
  /// @param answer Resposta da pergunta
  Widget _buildFaqItem({
    required String question,
    required String answer,
  }) {
    return ExpansionTile(
      // 📝 Pergunta como título
      title: Text(
        question,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: VelloTokensPremium.textPrimary,
        ),
      ),
      // 📄 Resposta como conteúdo expansível
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            answer,
            style: const TextStyle(
              fontSize: 14,
              color: VelloTokensPremium.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      ],
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
    );
  }

  /// 🚨 CONSTRUÇÃO DE ITEM DE REPORTE
  /// Cria ListTile clicável para diferentes tipos de problema
  /// ✅ Retorna widget com ícone, texto e ação
  /// @param icon Ícone do tipo de problema
  /// @param title Título do problema
  /// @param subtitle Descrição do problema
  /// @param color Cor temática do item
  /// @param onTap Função executada ao tocar
  Widget _buildReportItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      // 🎨 Ícone colorido
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: color,
          size: 20,
        ),
      ),
      // 📝 Título do problema
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: VelloTokensPremium.textPrimary,
        ),
      ),
      // 📄 Subtítulo explicativo
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: VelloTokensPremium.textSecondary,
        ),
      ),
      // ➡️ Seta indicativa
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: VelloTokensPremium.textTertiary,
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  /// 📞 REALIZAÇÃO DE CHAMADA TELEFÔNICA
  /// Abre aplicativo de telefone com número pré-preenchido
  /// ✅ Funciona com url_launcher
  /// @param phoneNumber Número de telefone para ligar
  void _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  /// 📱 ABERTURA DO WHATSAPP
  /// Abre WhatsApp com mensagem pré-definida
  /// ✅ Funciona com deep link do WhatsApp
  void _openWhatsApp() async {
    const String phoneNumber = '5511999999999'; // 📞 Número do WhatsApp da empresa
    const String message = 'Olá! Preciso de ajuda com o app Vello.';
    final Uri whatsappUri = Uri.parse('https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}');
    
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    }
  }

  /// 🐛 EXIBIÇÃO DO DIÁLOGO DE REPORTE DE BUG
  /// Modal para usuário descrever problema técnico
  /// ✅ Funciona com validação e feedback
  /// @param context Contexto da aplicação
  void _showBugReportDialog(BuildContext context) {
    final TextEditingController descriptionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          // 🏷️ Título do diálogo
          title: const Text(
            'Reportar Problema no App',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: VelloTokensPremium.brandPrimary,
            ),
          ),
          // 📄 Conteúdo do diálogo
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Descreva o problema que você encontrou:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              // 📝 Campo de texto para descrição
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Ex: O app trava quando tento solicitar uma corrida...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          // 🎯 Botões de ação
          actions: [
            // ❌ Botão cancelar
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: VelloTokensPremium.textSecondary),
              ),
            ),
            // ✅ Botão enviar
            ElevatedButton(
              onPressed: () {
                if (descriptionController.text.isNotEmpty) {
                  // 📤 Enviar bug report (implementar servidor)
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Problema reportado com sucesso!'),
                      backgroundColor: VelloTokensPremium.success,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VelloTokensPremium.brandPrimary,
                foregroundColor: VelloTokensPremium.white,
              ),
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  /// 💡 EXIBIÇÃO DO DIÁLOGO DE SUGESTÃO
  /// Modal para usuário enviar ideias de melhoria
  /// ✅ Funciona com validação e feedback
  /// @param context Contexto da aplicação
  void _showSuggestionDialog(BuildContext context) {
    final TextEditingController suggestionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          // 🏷️ Título do diálogo
          title: const Text(
            'Enviar Sugestão',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: VelloTokensPremium.brandPrimary,
            ),
          ),
          // 📄 Conteúdo do diálogo
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Compartilhe sua ideia para melhorar o Vello:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              // 📝 Campo de texto para sugestão
              TextField(
                controller: suggestionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Ex: Seria legal ter uma opção de agendar corridas...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          // 🎯 Botões de ação
          actions: [
            // ❌ Botão cancelar
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: VelloTokensPremium.textSecondary),
              ),
            ),
            // ✅ Botão enviar
            ElevatedButton(
              onPressed: () {
                if (suggestionController.text.isNotEmpty) {
                  // 📤 Enviar sugestão (implementar servidor)
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sugestão enviada com sucesso!'),
                      backgroundColor: VelloTokensPremium.success,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VelloTokensPremium.brandPrimary,
                foregroundColor: VelloTokensPremium.white,
              ),
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }
}