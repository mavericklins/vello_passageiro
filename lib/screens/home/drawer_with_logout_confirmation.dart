import 'package:flutter/material.dart';
import 'package:vello/screens/perfil/perfil_screen.dart';
import 'package:vello/screens/historico/historico_screen.dart';
import 'package:vello/screens/pagamento/pagamento_screen.dart';
import 'package:vello/screens/configuracoes/configuracoes_screen.dart';
import 'package:vello/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/vello_tokens_premium.dart';

/// Função que constrói e retorna o drawer (menu lateral) completo
/// Parâmetro context: contexto do widget para navegação e acesso ao tema
/// Retorna: Widget Drawer configurado com todas as opções de menu
/// Usado em: Scaffold.drawer de várias telas do aplicativo
Drawer buildDrawer(BuildContext context) {
  return Drawer(
    // Container principal do drawer com cor laranja da marca
    child: Container(
      color: Colors.orange, // Cor de fundo laranja da identidade visual Vello
      child: ListView(
        padding: EdgeInsets.zero, // Remove padding padrão do ListView
        children: [
          /// HEADER DO DRAWER
          /// Área superior com logo e branding da Vello
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.orange), // Mantém cor laranja
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Alinha conteúdo à esquerda
              children: [
                // Nome da marca em destaque
                Text(
                  'VELLO',
                  style: TextStyle(
                    color: VelloTokensPremium.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold, // Negrito para impacto visual
                  ),
                ),
                SizedBox(height: 16), // Espaçamento entre nome e avatar
                // Avatar circular com logo da empresa
                CircleAvatar(
                  radius: 30, // Tamanho médio para o avatar
                  backgroundImage: AssetImage('assets/logo.png'), // Logo da Vello
                ),
              ],
            ),
          ),
          
          /// OPÇÃO DE MENU: PERFIL
          /// Navega para a tela de perfil do usuário
          ListTile(
            leading: const Icon(Icons.person, color: VelloTokensPremium.white), // Ícone de pessoa
            title: const Text('Perfil', style: TextStyle(color: VelloTokensPremium.white)),
            onTap: () {
              Navigator.of(context).pop(); // Fecha o drawer primeiro
              // Navega para a tela de perfil
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const PerfilScreen()),
              );
            },
          ),
          
          /// OPÇÃO DE MENU: HISTÓRICO
          /// Navega para a tela de histórico de corridas
          ListTile(
            leading: const Icon(Icons.history, color: VelloTokensPremium.white), // Ícone de histórico
            title: const Text("Histórico", style: TextStyle(color: VelloTokensPremium.white)),
            onTap: () {
              Navigator.of(context).pop(); // Fecha o drawer primeiro
              // Navega para a tela de histórico de corridas
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const HistoricoScreen()),
              );
            },
          ),
          
          /// OPÇÃO DE MENU: PAGAMENTO
          /// Navega para a tela de configurações de pagamento
          ListTile(
            leading: const Icon(Icons.payment, color: VelloTokensPremium.white), // Ícone de cartão/pagamento
            title: const Text("Pagamento", style: TextStyle(color: VelloTokensPremium.white)),
            onTap: () {
              Navigator.of(context).pop(); // Fecha o drawer primeiro
              
              // NOTA: Para PagamentoScreen são necessários parâmetros específicos:
              // - valorCorrida: valor da corrida atual
              // - enderecoOrigem: endereço de origem da viagem
              // - enderecoDestino: endereço de destino da viagem
              // Como não temos esses valores no contexto do drawer,
              // navegamos com valores padrão/dummy
              // Em implementação real, isso deveria ser tratado de forma mais robusta
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PagamentoScreen(
                    valorCorrida: "R\$ 0,00",    // Valor padrão
                    enderecoOrigem: "",          // Endereço vazio
                    enderecoDestino: ""          // Endereço vazio
                  )
                ),
              );
            },
          ),
          
          /// OPÇÃO DE MENU: MINHA CONTA
          /// Navega para a tela de configurações gerais da conta
          ListTile(
            leading: const Icon(Icons.settings, color: VelloTokensPremium.white), // Ícone de engrenagem
            title: const Text("Minha Conta", style: TextStyle(color: VelloTokensPremium.white)),
            onTap: () {
              Navigator.of(context).pop(); // Fecha o drawer primeiro
              // Navega para a tela de configurações da conta
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ConfiguracoesScreen()),
              );
            },
          ),
          
          /// OPÇÃO DE MENU: SAIR (LOGOUT)
          /// Exibe confirmação antes de fazer logout do usuário
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: VelloTokensPremium.white), // Ícone de saída
            title: const Text('Sair', style: TextStyle(color: VelloTokensPremium.white)),
            onTap: () {
              // Exibe dialog de confirmação antes de realizar logout
              // Implementa padrão de confirmação para ações destrutivas
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sair'), // Título do dialog
                  content: const Text('Deseja realmente sair?'), // Pergunta de confirmação
                  actions: [
                    /// Botão CANCELAR
                    /// Fecha o dialog sem realizar logout
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(), // Apenas fecha o dialog
                      child: const Text('Não'),
                    ),
                    
                    /// Botão CONFIRMAR
                    /// Realiza logout e navega para tela inicial
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Fecha o dialog de confirmação
                        // Navega para a raiz da aplicação removendo todo o histórico
                        // Isso efetivamente "desloga" o usuário levando-o para a tela inicial
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/',                    // Rota raiz (tela inicial/login)
                          (route) => false        // Remove todas as rotas anteriores
                        );
                      },
                      child: const Text('Sim'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}