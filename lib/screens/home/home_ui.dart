// lib/screens/home/home_ui.dart
// Arquivo de interface de usuário para a tela Home
// Contém a construção visual da tela principal usando widgets Flutter
// Separado do controller para seguir padrão de arquitetura limpa

import 'package:flutter/material.dart';
import 'home_controller.dart';
import '../../widgets/home_widgets.dart';
import '../../theme/vello_tokens_premium.dart';

/// Definição das cores da identidade visual Vello usadas em toda a UI
/// Essas constantes garantem consistência visual em todos os elementos

/// Cor azul principal da marca Vello - usada em títulos e elementos principais
const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;

/// Cor laranja da marca Vello - usada para destacar ações e call-to-actions
const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;

/// Cor cinza claro para fundos e áreas secundárias
const Color velloLightGray = VelloTokensPremium.grayLight;

/// Cor branca para fundos de cards e containers elevados
const Color velloCardBackground = VelloTokensPremium.white;

/// Função principal que constrói toda a interface da tela Home
/// Parâmetros:
/// - context: contexto do widget para acesso ao tema e navegação
/// - controller: instância do HomeController com lógica de negócio
/// Retorna: Widget Scaffold completo com toda a estrutura da tela
Widget buildHomeUI(BuildContext context, HomeController controller) {
  return Scaffold(
    // Define a cor de fundo principal da tela
    backgroundColor: velloLightGray,
    
    // AppBar personalizada com logo e identidade visual da Vello
    appBar: AppBar(
      title: Row(
        children: [
          // Container com ícone da Vello (carro estilizado)
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: velloOrange, // Fundo laranja da marca
              borderRadius: BorderRadius.circular(8), // Bordas arredondadas
            ),
            child: const Icon(
              Icons.drive_eta, // Ícone de carro - representa transporte
              color: VelloTokensPremium.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12), // Espaçamento entre ícone e texto
          // Título do aplicativo
          const Text(
            'Vello Passageiro',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: velloBlue, // Texto em azul da marca
            ),
          ),
        ],
      ),
      backgroundColor: velloCardBackground, // Fundo branco
      elevation: 0, // Remove sombra para visual mais limpo
      foregroundColor: velloBlue, // Cor dos ícones e texto
    ),
    
    // Corpo principal da tela com scroll vertical
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // Ocupa toda largura
        children: [
          /// SEÇÃO 1: Header com gradiente e call-to-action principal
          /// Container principal com gradiente azul da marca
          Container(
            margin: const EdgeInsets.all(16), // Margem externa
            padding: const EdgeInsets.all(24), // Padding interno
            decoration: BoxDecoration(
              // Gradiente que vai do azul sólido para azul mais transparente
              gradient: LinearGradient(
                colors: [velloBlue, velloBlue.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16), // Bordas arredondadas
              // Sombra que destaca o container
              boxShadow: [
                BoxShadow(
                  color: velloBlue.withOpacity(0.2), // Sombra azul sutil
                  blurRadius: 12,
                  offset: const Offset(0, 4), // Sombra para baixo
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Ícone de localização em destaque
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: velloOrange, // Fundo laranja para contraste
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_on, // Ícone de pin de localização
                        color: VelloTokensPremium.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Texto principal do call-to-action
                    const Expanded(
                      child: Text(
                        'Para onde vamos hoje?',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: VelloTokensPremium.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Texto de instrução secundário
                Text(
                  'Digite o destino desejado',
                  style: TextStyle(
                    fontSize: 14,
                    color: VelloTokensPremium.white.withOpacity(0.8), // Branco transparente
                  ),
                ),
              ],
            ),
          ),

          /// SEÇÃO 2: Campo de busca de destino
          /// Container branco com campo de input para destino
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: velloCardBackground, // Fundo branco
              borderRadius: BorderRadius.circular(16),
              // Sombra sutil para elevar o card
              boxShadow: [
                BoxShadow(
                  color: VelloTokensPremium.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Ícone de busca
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: velloOrange.withOpacity(0.1), // Fundo laranja claro
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.search, // Ícone de lupa
                        color: velloOrange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Label do campo
                    const Text(
                      'Destino',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: velloBlue, // Azul da marca
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Campo de texto para destino - conectado ao controller
                TextField(
                  controller: controller.destinationController, // Liga ao controller
                  decoration: InputDecoration(
                    hintText: 'Ex: Avenida Paulista, 1000', // Placeholder
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    // Bordas do campo em diferentes estados
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[200]!),
                    ),
                    // Borda quando campo está em foco
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: velloOrange, width: 2), // Laranja quando focado
                    ),
                    // Borda quando campo está habilitado mas não focado
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[200]!),
                    ),
                    filled: true,
                    fillColor: velloLightGray, // Fundo cinza claro
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20), // Espaçamento entre seções

          /// SEÇÃO 3: Card de estimativa de corrida
          /// Widget customizado que mostra distância e preço estimados
          RideEstimateCard(
            distance: controller.distanceEstimate, // Obtém do controller
            price: controller.priceEstimate,       // Obtém do controller
          ),

          const SizedBox(height: 40), // Espaçamento maior antes do botão

          /// SEÇÃO 4: Botão principal de solicitar corrida
          /// Botão customizado com ação conectada ao controller
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RequestRideButton(
              onPressed: controller.requestRide, // Liga ao método do controller
            ),
          ),

          const SizedBox(height: 20), // Espaçamento final
        ],
      ),
    ),
  );
}

/// Widget customizado para exibir estimativas da corrida
/// Mostra distância e preço estimados em um card com gradiente laranja
class RideEstimateCard extends StatelessWidget {
  /// Distância estimada da corrida (ex: "4,5 km")
  final String distance;
  
  /// Preço estimado da corrida (ex: "R$ 15,00")
  final String price;

  const RideEstimateCard({
    Key? key,
    required this.distance,
    required this.price,
  }) : super(key: key);

  /// Constrói a interface visual do card de estimativa
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Gradiente laranja para destacar as informações importantes
        gradient: LinearGradient(
          colors: [velloOrange, velloOrange.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        // Sombra laranja para criar depth visual
        boxShadow: [
          BoxShadow(
            color: velloOrange.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          /// Seção da distância estimada
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label da distância
                const Text(
                  'Distância estimada',
                  style: TextStyle(
                    fontSize: 14,
                    color: VelloTokensPremium.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                // Valor da distância em destaque
                Text(
                  distance, // Vem do parâmetro do widget
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: VelloTokensPremium.white,
                  ),
                ),
              ],
            ),
          ),
          
          /// Divisor visual entre as seções
          Container(
            width: 1,
            height: 40,
            color: VelloTokensPremium.white.withOpacity(0.3), // Linha branca transparente
          ),
          const SizedBox(width: 20),
          
          /// Seção do preço estimado
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label do preço
                const Text(
                  'Preço estimado',
                  style: TextStyle(
                    fontSize: 14,
                    color: VelloTokensPremium.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                // Valor do preço em destaque
                Text(
                  price, // Vem do parâmetro do widget
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: VelloTokensPremium.white,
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

/// Widget customizado para o botão principal de solicitar corrida
/// Botão destacado com ícone e ação personalizada
class RequestRideButton extends StatelessWidget {
  /// Função callback executada quando o botão é pressionado
  final VoidCallback onPressed;

  const RequestRideButton({
    Key? key,
    required this.onPressed,
  }) : super(key: key);

  /// Constrói a interface visual do botão de solicitar corrida
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // Ocupa toda a largura disponível
      height: 56, // Altura fixa para consistência
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: velloOrange, // Cor laranja da marca
        // Sombra para criar profundidade visual
        boxShadow: [
          BoxShadow(
            color: velloOrange.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed, // Conecta à ação passada como parâmetro
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // Fundo transparente para mostrar gradiente do container
          shadowColor: Colors.transparent, // Remove sombra duplicada
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center, // Centraliza conteúdo
          children: [
            // Ícone do carro
            Icon(
              Icons.directions_car, // Ícone que representa transporte
              color: VelloTokensPremium.white,
              size: 24,
            ),
            SizedBox(width: 12), // Espaçamento entre ícone e texto
            // Texto do botão
            Text(
              "Solicitar Corrida",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: VelloTokensPremium.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}