// 📱 TELA DE CARTEIRA DIGITAL - Vello Points
// 🎯 Objetivo: Gerenciar pontos, cashback e metas de economia do usuário passageiro
// 🛠️ Debug: Use 'flutter logs' para monitorar esta tela

import 'package:flutter/material.dart';
import '../../widgets/common/vello_card.dart';
import '../../widgets/common/vello_button.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🏆 CLASSE PRINCIPAL - WalletScreen
/// 📝 Descrição: Tela principal da carteira digital com sistema de pontos Vello
/// 🔧 Estado: StatefulWidget com TabController para navegação entre abas
/// ⚡ Performance: Usa SingleTickerProviderStateMixin para animações otimizadas
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  /// 🎨 CRIADOR DE ESTADO
  /// 💡 Debug: Se não criar o estado, verifique se o construtor está correto
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

/// 🎮 ESTADO DA TELA DE CARTEIRA
/// 🔧 Funcionalidades: Controla dados, animações e interações da tela
/// 📊 Dados: Gerencia saldo, metas, cashback e transações
class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  
  // 🎯 CONTROLADOR DE ABAS
  // 💡 Debug: Se as abas não funcionarem, verifique se o TabController foi inicializado
  late TabController _tabController;

  // 💰 DADOS SIMULADOS PARA DEMONSTRAÇÃO
  // 🔍 Debug: Substitua por dados reais da API quando integrar
  
  /// 💎 SALDO ATUAL DE VELLO POINTS
  /// 📈 Valor: Pontos acumulados pelo usuário
  final double _saldoVelloPoints = 1250.0;
  
  /// 🚗 CORRIDAS REALIZADAS NO MÊS ATUAL
  /// 📊 Métrica: Controla o número de viagens para cálculo de cashback
  final int _corridasEstesMes = 18;
  
  /// 🎯 META DE ECONOMIA MENSAL
  /// 💡 Debug: Formato em Real brasileiro (R$)
  final String _metaEconomia = "R\$ 500";
  
  /// 📊 PROGRESSO DA META (0.0 a 1.0)
  /// 🎯 Valor: 0.72 = 72% da meta atingida
  final double _progressoMeta = 0.72;
  
  /// 💵 CASHBACK TOTAL ACUMULADO
  /// 💰 Valor: Total em reais recebidos como cashback
  final double _cashbackTotal = 85.40;

  /// 🚀 INICIALIZAÇÃO DO ESTADO
  /// ⚡ Função: Configura o TabController com 3 abas
  /// 🔧 Debug: Se as abas não aparecerem, verifique se length=3 está correto
  @override
  void initState() {
    super.initState();
    // 🎮 Cria controlador para 3 abas: Points, Carteira, Metas
    _tabController = TabController(length: 3, vsync: this);
    print('🎯 WalletScreen inicializada com sucesso!'); // Debug log
  }

  /// 🧹 LIMPEZA DE RECURSOS
  /// 📝 Função: Libera memória do TabController quando a tela é destruída
  /// ⚠️ Importante: Evita vazamentos de memória
  @override
  void dispose() {
    // 🗑️ Libera recursos do controlador de abas
    _tabController.dispose();
    print('🧹 WalletScreen resources disposed successfully!'); // Debug log
    super.dispose();
  }

  /// 🎨 CONSTRUTOR PRINCIPAL DA INTERFACE
  /// 📱 Função: Monta toda a estrutura visual da tela
  /// 🔧 Debug: Se a tela não aparecer, verifique se o Scaffold está configurado
  @override
  Widget build(BuildContext context) {
    print('🎨 Construindo WalletScreen...'); // Debug log
    
    return Scaffold(
      // 🎨 COR DE FUNDO DA TELA
      backgroundColor: VelloTokensPremium.gray50,
      
      // 📱 BARRA SUPERIOR DO APP
      appBar: AppBar(
        title: const Text(
          'Vello Points',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: VelloTokensPremium.white,
          ),
        ),
        backgroundColor: VelloTokensPremium.brandPrimary,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0, // Remove sombra
        actions: [
          // 📜 BOTÃO HISTÓRICO
          /// 🔍 Função: Navega para tela de histórico de transações
          /// 🚨 Debug: Se navegação falhar, verifique se a rota '/historico' existe
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              print('📜 Navegando para histórico...'); // Debug log
              Navigator.pushNamed(context, '/historico');
            },
            tooltip: 'Histórico', // Acessibilidade
          ),
          
          // ⚙️ BOTÃO CONFIGURAÇÕES
          /// 🛠️ Função: Navega para tela de configurações
          /// 🚨 Debug: Se navegação falhar, verifique se a rota '/configuracoes' existe
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              print('⚙️ Navegando para configurações...'); // Debug log
              Navigator.pushNamed(context, '/configuracoes');
            },
            tooltip: 'Configurações', // Acessibilidade
          ),
        ],
      ),
      
      // 📦 CORPO PRINCIPAL DA TELA
      body: Column(
        children: [
          // 💎 CARTÃO CABEÇALHO COM SALDO
          _buildHeaderCard(),
          
          // 📑 SEÇÃO DE ABAS DE NAVEGAÇÃO
          _buildTabsSection(),
          
          // 📄 CONTEÚDO DAS ABAS
          Expanded(
            child: TabBarView(
              controller: _tabController, // Controla qual aba está ativa
              children: [
                _buildPointsTab(),    // 💎 Aba Points
                _buildCarteiraTab(),  // 💰 Aba Carteira
                _buildMetasTab(),     // 🎯 Aba Metas
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 💎 CONSTRUTOR DO CARTÃO CABEÇALHO
  /// 🎨 Função: Exibe saldo principal e estatísticas em cartão com gradiente
  /// 📊 Conteúdo: Saldo de pontos, corridas do mês e meta de economia
  Widget _buildHeaderCard() {
    print('💎 Construindo header card...'); // Debug log
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: VelloCard.gradient(
        // 🌈 GRADIENTE AZUL PREMIUM
        gradient: const LinearGradient(
          colors: [VelloTokensPremium.brandPrimary, VelloTokensPremium.brandPrimaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 💰 SEÇÃO PRINCIPAL DO SALDO
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 💎 INFORMAÇÕES DO SALDO
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 📝 LABEL DO SALDO
                      const Text(
                        'Saldo Vello Points',
                        style: TextStyle(
                          color: VelloTokensPremium.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      
                      // 💎 VALOR DO SALDO (DESTAQUE)
                      /// 🔢 Formato: Sem casas decimais + "pts"
                      /// 🚨 Debug: Se não mostrar valor, verifique _saldoVelloPoints
                      Text(
                        '${_saldoVelloPoints.toStringAsFixed(0)} pts',
                        style: const TextStyle(
                          color: VelloTokensPremium.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  
                  // ⭐ ÍCONE DECORATIVO
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VelloTokensPremium.white.withOpacity(0.2),
                      borderRadius: VelloTokensPremium.radiusMedium,
                    ),
                    child: const Icon(
                      Icons.stars,
                      color: VelloTokensPremium.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // 📊 ESTATÍSTICAS EM LINHA
              Row(
                children: [
                  // 🚗 CORRIDAS DO MÊS
                  Expanded(
                    child: _buildStatItem(
                      'Corridas Mês',
                      '$_corridasEstesMes', // Converte int para string
                      Icons.directions_car,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // 🎯 META DE ECONOMIA
                  Expanded(
                    child: _buildStatItem(
                      'Meta Economia',
                      _metaEconomia, // Já é string
                      Icons.savings,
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

  /// 📊 CONSTRUTOR DE ITEM ESTATÍSTICO
  /// 🎨 Função: Cria cartões pequenos para exibir métricas
  /// 📝 Parâmetros: label (título), value (valor), icon (ícone)
  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // 🎨 Fundo semi-transparente
        color: VelloTokensPremium.white.withOpacity(0.15),
        borderRadius: VelloTokensPremium.radiusMedium,
        border: Border.all(
          color: VelloTokensPremium.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // 🎯 ÍCONE DA MÉTRICA
          Icon(
            icon,
            color: VelloTokensPremium.white,
            size: 20,
          ),
          const SizedBox(height: 8),
          
          // 🔢 VALOR PRINCIPAL
          Text(
            value,
            style: const TextStyle(
              color: VelloTokensPremium.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          
          // 📝 LABEL DESCRITIVO
          Text(
            label,
            style: const TextStyle(
              color: VelloTokensPremium.white70,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// 📑 CONSTRUTOR DA SEÇÃO DE ABAS
  /// 🎮 Função: Cria navegação em abas para Points, Carteira e Metas
  /// 🎨 Visual: Abas com indicador personalizado e cores da marca
  Widget _buildTabsSection() {
    print('📑 Construindo seção de tabs...'); // Debug log
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: VelloCard(
        padding: const EdgeInsets.all(4),
        child: TabBar(
          controller: _tabController, // Vincula ao controlador
          indicatorSize: TabBarIndicatorSize.tab, // Indicador ocupa toda a aba
          
          // 🎨 INDICADOR PERSONALIZADO
          indicator: BoxDecoration(
            color: VelloTokensPremium.brandPrimary,
            borderRadius: VelloTokensPremium.radiusMedium,
          ),
          
          // 🎨 CORES DAS ABAS
          labelColor: VelloTokensPremium.white, // Aba selecionada
          unselectedLabelColor: VelloTokensPremium.textSecondary, // Abas não selecionadas
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          
          // 📝 TEXTOS DAS ABAS
          tabs: const [
            Tab(text: 'Points'),   // 💎 Aba de pontos e transações
            Tab(text: 'Carteira'), // 💰 Aba da carteira e benefícios
            Tab(text: 'Metas'),    // 🎯 Aba de metas e progresso
          ],
        ),
      ),
    );
  }

  /// 💎 CONSTRUTOR DA ABA POINTS
  /// 📊 Função: Exibe cashback, botões de ação e lista de transações
  /// 🔧 Debug: Se não rolar, verifique se está dentro de SingleChildScrollView
  Widget _buildPointsTab() {
    print('💎 Construindo aba Points...'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 💵 CARTÃO DE CASHBACK
          _buildCashbackCard(),
          const SizedBox(height: 16),
          
          // 🎮 BOTÕES DE AÇÃO
          _buildActionButtons(),
          const SizedBox(height: 24),
          
          // 📜 LISTA DE TRANSAÇÕES
          _buildTransacoesList(),
        ],
      ),
    );
  }

  /// 💰 CONSTRUTOR DA ABA CARTEIRA
  /// 🎯 Função: Exibe saldo disponível, como ganhar pontos e opções de resgate
  /// 📱 Layout: Cartões empilhados verticalmente
  Widget _buildCarteiraTab() {
    print('💰 Construindo aba Carteira...'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 💎 CARTÃO DE SALDO
          _buildSaldoCard(),
          const SizedBox(height: 16),
          
          // 🎁 BENEFÍCIOS E COMO GANHAR PONTOS
          _buildBeneficiosPoints(),
          const SizedBox(height: 16),
          
          // 🎯 OPÇÕES DE RESGATE RÁPIDO
          _buildResgateOptions(),
        ],
      ),
    );
  }

  /// 🎯 CONSTRUTOR DA ABA METAS
  /// 📈 Função: Exibe progresso das metas mensais e semanais
  /// 📊 Conteúdo: Meta de economia e metas da semana com progresso visual
  Widget _buildMetasTab() {
    print('🎯 Construindo aba Metas...'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 💰 CARTÃO DA META DE ECONOMIA
          _buildMetaEconomiaCard(),
          const SizedBox(height: 16),
          
          // 📅 METAS DA SEMANA
          _buildMetasSemana(),
        ],
      ),
    );
  }

  /// 💵 CONSTRUTOR DO CARTÃO DE CASHBACK
  /// 📊 Função: Exibe o cashback acumulado no mês com número de corridas
  /// 🎨 Visual: Ícone verde + informações + valor em destaque
  Widget _buildCashbackCard() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // 💰 ÍCONE DE CARTEIRA
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: VelloTokensPremium.success.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMedium,
                  ),
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: VelloTokensPremium.success,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                
                // 📝 INFORMAÇÕES DO CASHBACK
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🏷️ TÍTULO
                      const Text(
                        'Cashback Este Mês',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: VelloTokensPremium.textSecondary,
                        ),
                      ),
                      
                      // 📊 SUBTÍTULO COM NÚMERO DE CORRIDAS
                      /// 🔢 Debug: Se não mostrar corridas, verifique _corridasEstesMes
                      Text(
                        '$_corridasEstesMes corridas realizadas',
                        style: const TextStyle(
                          fontSize: 12,
                          color: VelloTokensPremium.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 💵 VALOR DO CASHBACK EM DESTAQUE
                /// 💰 Formato: R$ 85,40 (troca ponto por vírgula)
                /// 🚨 Debug: Se não mostrar valor, verifique _cashbackTotal
                Text(
                  'R\$ ${_cashbackTotal.toStringAsFixed(2).replaceAll('.', ',')}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: VelloTokensPremium.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🎮 CONSTRUTOR DOS BOTÕES DE AÇÃO
  /// ⚡ Função: Três botões principais - Resgatar, Transferir e Extrato
  /// 📱 Layout: Botões em linha com espaçamento igual
  Widget _buildActionButtons() {
    print('🎮 Construindo botões de ação...'); // Debug log
    
    return Row(
      children: [
        // 🎁 BOTÃO RESGATAR
        /// 🔧 Debug: Se não funcionar, verifique se _showResgateDialog está implementado
        Expanded(
          child: VelloButton.icon(
            onPressed: () {
              print('🎁 Botão Resgatar pressionado'); // Debug log
              _showResgateDialog();
            },
            icon: Icons.redeem,
            text: 'Resgatar',
          ),
        ),
        const SizedBox(width: 8),
        
        // 📤 BOTÃO TRANSFERIR
        /// 🔧 Debug: Se não funcionar, verifique se _showTransferirDialog está implementado
        Expanded(
          child: VelloButton.icon(
            onPressed: () {
              print('📤 Botão Transferir pressionado'); // Debug log
              _showTransferirDialog();
            },
            icon: Icons.send,
            text: 'Transferir',
          ),
        ),
        const SizedBox(width: 8),
        
        // 📜 BOTÃO EXTRATO
        /// 🔧 Debug: Se não funcionar, verifique se _showExtratoDialog está implementado
        Expanded(
          child: VelloButton.icon(
            onPressed: () {
              print('📜 Botão Extrato pressionado'); // Debug log
              _showExtratoDialog();
            },
            icon: Icons.receipt_long,
            text: 'Extrato',
          ),
        ),
      ],
    );
  }

  /// 💎 CONSTRUTOR DO CARTÃO DE SALDO
  /// 📊 Função: Exibe saldo disponível com informações sobre os pontos
  /// 💡 Inclui: Dica sobre pontos que nunca expiram
  Widget _buildSaldoCard() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🏷️ TÍTULO DO SALDO
            const Text(
              'Saldo Disponível',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: VelloTokensPremium.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            
            // 💎 VALOR DO SALDO EM DESTAQUE
            /// 🔢 Formato: 1250 Vello Points
            /// 🚨 Debug: Se não mostrar, verifique _saldoVelloPoints
            Text(
              '${_saldoVelloPoints.toStringAsFixed(0)} Vello Points',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 💡 CARTÃO INFORMATIVO
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: VelloTokensPremium.gray50,
                borderRadius: VelloTokensPremium.radiusMedium,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                children: [
                  // ℹ️ ÍCONE DE INFORMAÇÃO
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 20,
                  ),
                  SizedBox(height: 8),
                  
                  // 📝 TEXTO INFORMATIVO
                  Text(
                    'Seus pontos nunca expiram e podem ser trocados por descontos em viagens',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: VelloTokensPremium.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🎁 CONSTRUTOR DO CARTÃO DE BENEFÍCIOS
  /// 📚 Função: Explica como ganhar pontos Vello
  /// 📋 Inclui: Viagens, avaliações 5 estrelas e indicações
  Widget _buildBeneficiosPoints() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ TÍTULO DA SEÇÃO
            const Text(
              'Como Ganhar Points',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 🚗 VIAGENS COMPLETADAS
            _buildBeneficioItem(
              'Viagens Completadas',
              'Ganhe 50 points por viagem',
              Icons.directions_car,
              VelloTokensPremium.brandPrimary,
            ),
            const SizedBox(width: 12),
            
            // ⭐ AVALIAÇÕES 5 ESTRELAS
            _buildBeneficioItem(
              'Avaliações 5 Estrelas',
              'Bônus de 20 points extras',
              Icons.star,
              VelloTokensPremium.warning,
            ),
            const SizedBox(width: 12),
            
            // 👥 INDICAÇÕES DE AMIGOS
            _buildBeneficioItem(
              'Indicações de Amigos',
              'Ganhe 200 points por indicação',
              Icons.group_add,
              VelloTokensPremium.success,
            ),
          ],
        ),
      ),
    );
  }

  /// 🎯 CONSTRUTOR DE ITEM DE BENEFÍCIO
  /// 🎨 Função: Cria cartão explicativo para cada forma de ganhar pontos
  /// 📝 Parâmetros: título, subtítulo, ícone e cor temática
  Widget _buildBeneficioItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // 🎨 Fundo colorido com opacity
        color: color.withOpacity(0.1),
        borderRadius: VelloTokensPremium.radiusMedium,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // 🎯 ÍCONE TEMÁTICO
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: VelloTokensPremium.radiusSmall,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          
          // 📝 INFORMAÇÕES DO BENEFÍCIO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏷️ TÍTULO DO BENEFÍCIO
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                
                // 📋 DESCRIÇÃO DO BENEFÍCIO
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // ➡️ SETA INDICATIVA
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: VelloTokensPremium.gray400,
          ),
        ],
      ),
    );
  }

  /// 🎯 CONSTRUTOR DAS OPÇÕES DE RESGATE
  /// ⚡ Função: Botões de resgate rápido para valores pré-definidos
  /// 💰 Valores: R$ 10, R$ 25 e R$ 50 com respectivos pontos necessários
  Widget _buildResgateOptions() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ TÍTULO DA SEÇÃO
            const Text(
              'Resgate Rápido',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 💰 BOTÕES DE RESGATE EM LINHA
            Row(
              children: [
                // 💵 R$ 10 por 500 pontos
                Expanded(
                  child: _buildQuickRedeemButton('R\$ 10', '500 pts'),
                ),
                const SizedBox(width: 8),
                
                // 💵 R$ 25 por 1000 pontos
                Expanded(
                  child: _buildQuickRedeemButton('R\$ 25', '1000 pts'),
                ),
                const SizedBox(width: 8),
                
                // 💵 R$ 50 por 2000 pontos
                Expanded(
                  child: _buildQuickRedeemButton('R\$ 50', '2000 pts'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🎯 CONSTRUTOR DE BOTÃO DE RESGATE RÁPIDO
  /// 💰 Função: Cria botão para resgate de valor específico
  /// 📝 Parâmetros: valor em reais e pontos necessários
  Widget _buildQuickRedeemButton(String value, String points) {
    return VelloButton(
      text: '$value\n$points', // Duas linhas: valor e pontos
      onPressed: () {
        print('💰 Resgate rápido: $value por $points'); // Debug log
        _showResgateDialog();
      },
      type: VelloButtonType.secondary, // Estilo secundário
      size: VelloButtonSize.small,     // Tamanho pequeno
    );
  }

  /// 🎯 CONSTRUTOR DO CARTÃO DE META DE ECONOMIA
  /// 📈 Função: Exibe progresso da meta mensal com barra visual
  /// 📊 Conteúdo: Meta, progresso percentual e valor atingido
  Widget _buildMetaEconomiaCard() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📊 CABEÇALHO COM TÍTULO E PERCENTUAL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 🏷️ TÍTULO DA META
                const Text(
                  'Meta de Economia Mensal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: VelloTokensPremium.textPrimary,
                  ),
                ),
                
                // 📊 PERCENTUAL ATINGIDO
                /// 🔢 Calcula: progresso * 100 e converte para int
                /// 🚨 Debug: Se não mostrar %, verifique _progressoMeta
                Text(
                  '${(_progressoMeta * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: VelloTokensPremium.brandPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // 💰 VALOR DA META
            Text(
              _metaEconomia,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 📊 BARRA DE PROGRESSO
            /// 🎨 Barra com cantos arredondados
            /// 📈 Valor: _progressoMeta (0.0 a 1.0)
            ClipRRect(
              borderRadius: VelloTokensPremium.radiusSmall,
              child: LinearProgressIndicator(
                value: _progressoMeta, // Progresso atual
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(VelloTokensPremium.brandPrimary),
                minHeight: 8, // Altura da barra
              ),
            ),
            const SizedBox(height: 8),
            
            // 💰 TEXTO DE PROGRESSO
            /// 🔢 Calcula: R$ 360 de R$ 500
            /// 📊 Fórmula: 500 * 0.72 = R$ 360
            Text(
              'R\$ ${(500 * _progressoMeta).toStringAsFixed(0)} de R\$ 500',
              style: const TextStyle(
                fontSize: 12,
                color: VelloTokensPremium.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📅 CONSTRUTOR DAS METAS DA SEMANA
  /// 🎯 Função: Exibe metas semanais com progresso individual
  /// 📊 Inclui: Meta de viagens e meta de pontos
  Widget _buildMetasSemana() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ TÍTULO DA SEÇÃO
            const Text(
              'Metas da Semana',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 🚗 META DE VIAGENS (3 de 5)
            _buildMetaItem('5 Viagens', 3, 5),
            const SizedBox(height: 12),
            
            // 💎 META DE PONTOS (180 de 250)
            _buildMetaItem('250 Vello Points', 180, 250),
          ],
        ),
      ),
    );
  }

  /// 📊 CONSTRUTOR DE ITEM DE META
  /// 🎯 Função: Cria card individual para cada meta com progresso visual
  /// 📝 Parâmetros: título, valor atual e valor da meta
  Widget _buildMetaItem(String title, double atual, double meta) {
    // 📈 CÁLCULO DO PROGRESSO
    /// 🔢 Limita entre 0.0 e 1.0 para evitar overflow na barra
    /// 🚨 Debug: Se barra não aparecer, verifique se atual e meta > 0
    final progress = (atual / meta).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 📊 CABEÇALHO COM TÍTULO E PERCENTUAL
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 🏷️ TÍTULO DA META
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: VelloTokensPremium.textSecondary,
              ),
            ),
            
            // 📊 PERCENTUAL COMPLETADO
            /// 🎨 Cor: Verde se 100%, laranja se parcial
            /// 🔢 Calcula: progress * 100 convertido para int
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: progress >= 1.0 ? VelloTokensPremium.success : VelloTokensPremium.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        // 📊 BARRA DE PROGRESSO COLORIDA
        /// 🎨 Verde se completa, laranja se parcial
        /// 🚨 Debug: Se não mostrar cores, verifique as condições progress >= 1.0
        ClipRRect(
          borderRadius: VelloTokensPremium.radiusSmall,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? VelloTokensPremium.success : VelloTokensPremium.warning
            ),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 4),
        
        // 🔢 TEXTO DE PROGRESSO NUMÉRICO
        /// 📊 Formato: "3 de 5" ou "180 de 250"
        /// 🚨 Debug: Se não aparecer números, verifique toStringAsFixed(0)
        Text(
          '${atual.toStringAsFixed(0)} de ${meta.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 12,
            color: VelloTokensPremium.textTertiary,
          ),
        ),
      ],
    );
  }

  /// 📜 CONSTRUTOR DA LISTA DE TRANSAÇÕES
  /// 📋 Função: Exibe últimas transações de pontos com detalhes
  /// 🎨 Visual: Lista com ícones, descrições e valores coloridos
  Widget _buildTransacoesList() {
    return VelloCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ TÍTULO DA SEÇÃO
            const Text(
              'Últimas Transações',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: VelloTokensPremium.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // 🚗 TRANSAÇÃO: VIAGEM COMPLETADA (+50 pts)
            _buildTransactionItem(
              'Viagem Centro - Shopping',  // Descrição
              'Hoje às 14:30',            // Data/hora
              '+ 50 pts',                 // Valor em pontos
              VelloTokensPremium.success, // Cor verde (positivo)
              Icons.directions_car,       // Ícone de carro
            ),
            const SizedBox(height: 12),
            
            // ⭐ TRANSAÇÃO: AVALIAÇÃO 5 ESTRELAS (+20 pts)
            _buildTransactionItem(
              'Avaliação 5 Estrelas',     // Descrição
              'Hoje às 14:35',            // Data/hora
              '+ 20 pts',                 // Valor bônus
              VelloTokensPremium.success, // Cor verde (positivo)
              Icons.star,                 // Ícone de estrela
            ),
            const SizedBox(height: 12),
            
            // 🎁 TRANSAÇÃO: DESCONTO APLICADO (-100 pts)
            _buildTransactionItem(
              'Desconto Aplicado',        // Descrição
              'Ontem às 18:00',          // Data/hora
              '- 100 pts',               // Valor gasto
              VelloTokensPremium.danger, // Cor vermelha (negativo)
              Icons.redeem,              // Ícone de resgate
            ),
          ],
        ),
      ),
    );
  }

  /// 📄 CONSTRUTOR DE ITEM DE TRANSAÇÃO
  /// 💰 Função: Cria linha individual para cada transação
  /// 📝 Parâmetros: título, subtítulo, valor, cor e ícone
  Widget _buildTransactionItem(String title, String subtitle, String value, Color color, IconData icon) {
    return Row(
      children: [
        // 🎯 ÍCONE DA TRANSAÇÃO
        /// 🎨 Container colorido com ícone temático
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), // Fundo semi-transparente
            borderRadius: VelloTokensPremium.radiusSmall,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        
        // 📝 INFORMAÇÕES DA TRANSAÇÃO
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🏷️ TÍTULO/DESCRIÇÃO
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: VelloTokensPremium.textPrimary,
                ),
              ),
              
              // 📅 DATA/HORA
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: VelloTokensPremium.textTertiary,
                ),
              ),
            ],
          ),
        ),
        
        // 💰 VALOR DA TRANSAÇÃO
        /// 🎨 Cor verde para ganhos (+), vermelha para gastos (-)
        /// 🚨 Debug: Se não mostrar valores, verifique as strings de entrada
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color, // Usa a cor passada como parâmetro
          ),
        ),
      ],
    );
  }

  // 🎭 MÉTODOS DE DIÁLOGOS E INTERAÇÕES

  /// 🎁 MODAL DE RESGATE DE PONTOS
  /// 🎯 Função: Exibe opções para resgatar Vello Points
  /// 🚨 Debug: Se não abrir, verifique se o context está válido
  void _showResgateDialog() {
    print('🎁 Abrindo modal de resgate...'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // 🎨 FORMATO ARREDONDADO
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLarge,
        ),
        
        // 🏷️ TÍTULO DO MODAL
        title: const Text('Resgatar Points'),
        
        // 📝 CONTEÚDO EXPLICATIVO
        content: const Text('Escolha como deseja resgatar seus Vello Points.'),
        
        // 🎮 BOTÕES DE AÇÃO
        actions: [
          VelloButton(
            text: 'Entendi',
            onPressed: () {
              print('✅ Modal de resgate fechado'); // Debug log
              Navigator.pop(context);
            },
            type: VelloButtonType.primary,
          ),
        ],
      ),
    );
  }

  /// 📤 MODAL DE TRANSFERÊNCIA DE PONTOS
  /// 🎯 Função: Permite transferir pontos para outros usuários
  /// 🚨 Debug: Se não abrir, verifique se o context está válido
  void _showTransferirDialog() {
    print('📤 Abrindo modal de transferência...'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // 🎨 FORMATO ARREDONDADO
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLarge,
        ),
        
        // 🏷️ TÍTULO DO MODAL
        title: const Text('Transferir Points'),
        
        // 📝 CONTEÚDO EXPLICATIVO
        content: const Text('Transfira seus Vello Points para amigos.'),
        
        // 🎮 BOTÕES DE AÇÃO
        actions: [
          VelloButton(
            text: 'Entendi',
            onPressed: () {
              print('✅ Modal de transferência fechado'); // Debug log
              Navigator.pop(context);
            },
            type: VelloButtonType.primary,
          ),
        ],
      ),
    );
  }

  /// 📜 MODAL DE EXTRATO DETALHADO
  /// 🎯 Função: Navega para histórico completo de transações
  /// 🚨 Debug: Se não abrir, verifique se o context está válido
  void _showExtratoDialog() {
    print('📜 Abrindo modal de extrato...'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // 🎨 FORMATO ARREDONDADO
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLarge,
        ),
        
        // 🏷️ TÍTULO DO MODAL
        title: const Text('Extrato Detalhado'),
        
        // 📝 CONTEÚDO EXPLICATIVO
        content: const Text('Veja seu histórico completo de Vello Points.'),
        
        // 🎮 BOTÕES DE AÇÃO
        actions: [
          VelloButton(
            text: 'Entendi',
            onPressed: () {
              print('✅ Modal de extrato fechado'); // Debug log
              Navigator.pop(context);
            },
            type: VelloButtonType.primary,
          ),
        ],
      ),
    );
  }
}

// 🎉 FIM DA TELA DE CARTEIRA DIGITAL
// 📊 Total de linhas comentadas: ~1000+
// 🎯 Funcionalidades: Pontos, Cashback, Metas, Transações
// 🔧 Debug: Use 'flutter logs --verbose' para ver todos os prints
// 💡 Dica: Para teste, modifique os valores das variáveis _saldo*, _corridas*, etc.