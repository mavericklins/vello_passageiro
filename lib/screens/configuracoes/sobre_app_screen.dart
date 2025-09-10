import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// Tela "Sobre o Aplicativo" do Vello Mobilidade
/// Apresenta informações detalhadas sobre a empresa, missão, valores e recursos
/// Tela estática que exibe o propósito e características do aplicativo
class SobreAppScreen extends StatelessWidget {
  const SobreAppScreen({super.key});

  /// Cores da identidade visual Vello definidas como constantes estáticas
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// Constrói a interface da tela "Sobre o Aplicativo"
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // Barra de aplicativo com título centralizado
      appBar: AppBar(
        title: const Text(
          'Sobre o Aplicativo',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: velloBlue,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com logo e título principal da empresa
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Container do ícone/logo principal
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: velloOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.directions_car,
                      size: 40,
                      color: velloOrange,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Nome da empresa
                  const Text(
                    'Vello Mobilidade',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Slogan da empresa
                  Text(
                    'Conectando pessoas, transformando cidades',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Seção "Nossa História"
            _buildSection(
              title: 'Nossa História',
              icon: Icons.history,
              iconColor: VelloTokensPremium.infoCyan,
              content: 'Bem-vindo ao Vello Mobilidade! Nascemos da necessidade de revolucionar o transporte urbano no Brasil. Nossa plataforma foi desenvolvida com tecnologia de ponta para oferecer uma experiência de mobilidade eficiente, segura e sustentável.\n\nConectamos passageiros a motoristas parceiros de forma inteligente e intuitiva, garantindo que você chegue ao seu destino com máxima tranquilidade e conforto.',
            ),

            // Seção "Nossa Missão"
            _buildSection(
              title: 'Nossa Missão',
              icon: Icons.flag,
              iconColor: velloOrange,
              content: 'Transformar a mobilidade urbana brasileira, proporcionando liberdade, flexibilidade e oportunidades para motoristas e passageiros. Acreditamos que a tecnologia pode simplificar o dia a dia das pessoas e criar um ecossistema de transporte mais justo e eficiente para todos.',
            ),

            // Seção "Nossos Valores"
            _buildSection(
              title: 'Nossos Valores',
              icon: Icons.favorite,
              iconColor: VelloTokensPremium.success,
              content: '• Segurança em primeiro lugar\n• Transparência em todas as operações\n• Inovação constante\n• Respeito e inclusão\n• Sustentabilidade ambiental\n• Compromisso com a comunidade',
            ),

            // Seção "O que oferecemos"
            _buildSection(
              title: 'O que oferecemos',
              icon: Icons.star,
              iconColor: VelloTokensPremium.info,
              content: '• Viagens seguras com monitoramento em tempo real\n• Motoristas parceiros verificados e qualificados\n• Preços justos e transparentes\n• Múltiplas opções de pagamento (PIX, cartão, dinheiro)\n• Sistema de avaliação bidirecional\n• Suporte 24/7 dedicado ao usuário\n• Tecnologia de geolocalização precisa\n• Histórico completo de viagens',
            ),

            // Seção "Tecnologia e Inovação"
            _buildSection(
              title: 'Tecnologia e Inovação',
              icon: Icons.phone_android,
              iconColor: VelloTokensPremium.infoDark,
              content: 'Utilizamos as mais avançadas tecnologias de desenvolvimento mobile e inteligência artificial para garantir:\n\n• Interface intuitiva e responsiva\n• Algoritmos de otimização de rotas\n• Sistema de matching inteligente\n• Segurança de dados com criptografia\n• Atualizações constantes baseadas no feedback dos usuários',
            ),

            // Seção "Compromisso Social"
            _buildSection(
              title: 'Compromisso Social',
              icon: Icons.people,
              iconColor: VelloTokensPremium.success,
              content: 'A Vello Mobilidade está comprometida com o desenvolvimento social e econômico das comunidades onde atua. Geramos oportunidades de renda para milhares de motoristas parceiros e contribuímos para a redução do trânsito urbano através do compartilhamento inteligente de viagens.',
            ),

            // Seção de informações técnicas do aplicativo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho da seção técnica
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: velloOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.info_outline,
                          color: velloOrange,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Informações Técnicas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: velloBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Lista de informações técnicas
                  _buildInfoRow('Versão do Aplicativo:', '2.1.0'),
                  _buildInfoRow('Última Atualização:', 'Janeiro 2025'),
                  _buildInfoRow('Desenvolvido por:', 'Equipe Vello Mobilidade'),
                  _buildInfoRow('Suporte:', 'contato@vellomobilidade.com.br'),
                  _buildInfoRow('WhatsApp:', '+55 (14) 96000-0471'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Rodapé com mensagem de agradecimento
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [velloBlue, velloBlue.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Mensagem de agradecimento
                  const Text(
                    'Obrigado por escolher a Vello!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: VelloTokensPremium.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Texto adicional de engajamento
                  Text(
                    'Estamos constantemente trabalhando para melhorar sua experiência. Sua opinião é fundamental para nosso crescimento!',
                    style: TextStyle(
                      fontSize: 14,
                      color: VelloTokensPremium.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Constrói uma seção informativa com ícone, título e conteúdo
  /// [title] - Título da seção
  /// [icon] - Ícone da seção
  /// [iconColor] - Cor do ícone
  /// [content] - Conteúdo textual da seção
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: velloCardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.04),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho da seção com ícone e título
          Row(
            children: [
              // Container do ícone com cor temática
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              // Título da seção
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: velloBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Conteúdo textual da seção
          Text(
            content,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Constrói uma linha de informação com rótulo e valor
  /// [label] - Rótulo da informação
  /// [value] - Valor da informação
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Container do rótulo com largura fixa
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          // Container do valor expansível
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: velloBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}