// Dashboard de Analytics para Passageiros do aplicativo Vello
// Esta tela apresenta análises personalizadas dos dados de viagem do usuário
// Funcionalidades principais:
// - Métricas pessoais (gastos, viagens, avaliações)
// - Gráficos de gastos ao longo do tempo
// - Análise de padrões de uso por horário
// - Análise de performance e estatísticas pessoais
// - Simulador de economia com cenários "E se..."
// - Interface intuitiva com filtros de período

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/passenger_analytics_service.dart';
import '../../widgets/common/vello_card.dart';
import '../../widgets/common/vello_button.dart';
import '../../theme/vello_tokens_premium.dart';

/// Classe principal do dashboard de analytics para passageiros
/// StatefulWidget porque gerencia estados dinâmicos como dados, período selecionado e loading
/// Focado na experiência individual do usuário com insights personalizados
class PassengerAnalyticsDashboardScreen extends StatefulWidget {
  const PassengerAnalyticsDashboardScreen({super.key});

  @override
  State<PassengerAnalyticsDashboardScreen> createState() => _PassengerAnalyticsDashboardScreenState();
}

/// Estado interno do dashboard de analytics do passageiro
/// Implementa TickerProviderStateMixin para controle de animações de tabs
/// Gerencia dados pessoais, filtros de período e estados de carregamento
class _PassengerAnalyticsDashboardScreenState extends State<PassengerAnalyticsDashboardScreen>
    with TickerProviderStateMixin {
  
  /// CONTROLADORES E ESTADOS
  
  /// Controlador para navegação entre diferentes abas/seções
  /// Usado para organizar diferentes tipos de análises
  late TabController _tabController;
  
  /// Período selecionado para análise dos dados
  /// Opções: 'semana', 'mes', 'ano' - afeta todos os gráficos e métricas
  String _selectedPeriod = 'semana';
  
  /// Indica se está carregando dados da API
  /// Controla exibição de spinner e bloqueio de interações
  bool _isLoading = true;
  
  /// Dados completos de analytics do passageiro
  /// Contém métricas, gráficos e análises personalizadas
  /// Declarado como var para flexibilidade de tipos
  var _analyticsData;

  /// MÉTODO DE INICIALIZAÇÃO DO ESTADO
  /// Executado uma única vez quando a tela é criada
  /// Configura TabController e inicia carregamento de dados
  @override
  void initState() {
    super.initState();
    
    /// Inicializa controlador de tabs com 3 abas
    /// vsync: this funciona por causa do TickerProviderStateMixin
    _tabController = TabController(length: 3, vsync: this);
    
    /// Inicia carregamento dos dados de analytics do usuário
    _loadAnalytics();
  }

  /// MÉTODO PARA CARREGAR DADOS DE ANALYTICS
  /// Simula busca de dados da API com delay de 2 segundos
  /// Em implementação real, faria requisição HTTP para backend
  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true; // Ativa estado de loading
    });
    
    /// Simula delay de API (2 segundos)
    /// Em produção, seria: await _analyticsService.getPassengerData()
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      /// DADOS SIMULADOS DO PASSAGEIRO
      /// Em implementação real, estes dados viriam da API
      _analyticsData = {
        /// MÉTRICAS PRINCIPAIS DO USUÁRIO
        
        /// Total gasto pelo usuário no período selecionado
        'totalSpending': 'R\$ 456,30',
        'totalSpendingChange': '+8%',          // Variação percentual dos gastos
        
        /// Número de viagens realizadas no período
        'totalTrips': '23',
        'totalTripsChange': '+12%',            // Variação percentual das viagens
        
        /// Avaliação média dada pelo usuário aos motoristas
        'averageRating': '4.9',
        'averageRatingChange': '+0.1',         // Variação na avaliação média
        
        /// DADOS PARA GRÁFICO DE GASTOS AO LONGO DO TEMPO
        /// Lista de pontos FlSpot para gráfico de linha
        /// Representa gastos diários durante uma semana
        'spendingChartData': [
          FlSpot(0, 25),  // Segunda: R$ 25
          FlSpot(1, 38),  // Terça: R$ 38
          FlSpot(2, 45),  // Quarta: R$ 45
          FlSpot(3, 32),  // Quinta: R$ 32
          FlSpot(4, 67),  // Sexta: R$ 67
          FlSpot(5, 78),  // Sábado: R$ 78
          FlSpot(6, 52),  // Domingo: R$ 52
        ],
        
        /// DADOS PARA GRÁFICO DE VIAGENS POR HORÁRIO
        /// Lista de BarChartGroupData para gráfico de barras
        /// Representa número de viagens em cada hora do dia (0-23h)
        'hourlyTripsData': List.generate(24, (index) {
          /// Padrão típico de uso: picos na manhã (7-9h) e final da tarde (17-19h)
          final values = [0, 0, 0, 0, 0, 1, 3, 5, 6, 4, 3, 2,
                          1, 2, 3, 4, 6, 8, 7, 5, 4, 2, 1, 0];
          return BarChartGroupData(
            x: index,                          // Hora do dia (0-23)
            barRods: [
              BarChartRodData(
                toY: values[index].toDouble(),    // Altura da barra (número de viagens)
                color: VelloTokensPremium.brandPrimary, // Cor laranja da marca
                width: 8,                         // Largura da barra
                borderRadius: BorderRadius.circular(4), // Bordas arredondadas
              ),
            ],
          );
        }),
        
        /// ANÁLISE DE PERFORMANCE E PADRÕES PESSOAIS
        /// Lista de métricas detalhadas sobre o comportamento do usuário
        'performance': [
          {
            'title': 'Tempo médio por viagem',    // Duração típica das viagens
            'value': '22 min',
            'icon': Icons.access_time,
            'color': Colors.blue
          },
          {
            'title': 'Economia vs Uber/99',       // Comparação com concorrentes
            'value': 'R\$ 87,20',
            'icon': Icons.savings,
            'color': VelloTokensPremium.success   // Verde para economia
          },
          {
            'title': 'Distância média',           // Quilometragem típica por viagem
            'value': '8.3 km',
            'icon': Icons.route,
            'color': Colors.green
          },
          {
            'title': 'Horário preferido',         // Horário que mais usa o app
            'value': '17:00 - 18:00',
            'icon': Icons.schedule,
            'color': VelloTokensPremium.brandPrimary
          },
        ],
        
        /// SIMULADOR DE CENÁRIOS "E SE..."
        /// Lista de simulações para ajudar usuário a entender impacto de mudanças
        'scenarios': [
          {
            'title': 'E se eu usasse +1 viagem por dia?',           // Cenário de aumento de uso
            'daily': '+R\$ 18,50/dia',
            'monthly': '+R\$ 555/mês',
            'icon': Icons.add_circle,
            'color': Colors.blue
          },
          {
            'title': 'E se eu sempre usasse nos horários de desconto?', // Cenário de otimização
            'daily': '-15% por viagem',
            'monthly': '-R\$ 68/mês',
            'icon': Icons.discount,
            'color': Colors.green
          },
          {
            'title': 'E se eu compartilhasse mais viagens?',        // Cenário de sharing
            'daily': '-25% custo médio',
            'monthly': '-R\$ 114/mês',
            'icon': Icons.group,
            'color': VelloTokensPremium.brandPrimaryOrange
          },
          {
            'title': 'E se eu usasse apenas nos fins de semana?',   // Cenário de uso esporádico
            'daily': '+Conforto nos finais',
            'monthly': 'R\$ 180/mês',
            'icon': Icons.weekend,
            'color': Colors.purple
          },
        ],
      };
      _isLoading = false; // Desativa estado de loading
    });
  }

  /// MÉTODO DE LIMPEZA DO ESTADO
  /// Executado quando a tela é destruída
  /// Libera recursos do TabController para evitar vazamentos de memória
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// MÉTODO BUILD PRINCIPAL - CONSTRÓI A ESTRUTURA DA TELA
  /// Retorna interface completa do dashboard baseada no estado de loading
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Cor de fundo cinza claro da identidade visual
      backgroundColor: VelloTokensPremium.gray50,
      
      /// APP BAR CUSTOMIZADA COM TÍTULO E AÇÃO DE REFRESH
      appBar: AppBar(
        title: const Text(
          'Meus Dados de Viagem',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: VelloTokensPremium.white,
          ),
        ),
        backgroundColor: VelloTokensPremium.brandPrimary, // Laranja da marca
        foregroundColor: VelloTokensPremium.white,        // Ícones brancos
        elevation: 0, // Remove sombra para visual mais limpo
        actions: [
          /// Botão para recarregar dados
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics, // Recarrega dados quando tocado
            tooltip: 'Atualizar dados',
          ),
        ],
      ),
      
      /// CORPO PRINCIPAL - CONDICIONAL BASEADO NO ESTADO DE LOADING
      body: _isLoading
          ? const Center(
              /// Estado de loading com spinner customizado
              child: CircularProgressIndicator(
                color: VelloTokensPremium.brandPrimary,
              ),
            )
          : SingleChildScrollView(
              /// Estado com dados carregados - interface scrollável
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Seção 1: Cards de overview com métricas principais
                  _buildOverviewCards(),
                  const SizedBox(height: 20),
                  
                  /// Seção 2: Gráficos e análises detalhadas
                  _buildInsightsSection(),
                ],
              ),
            ),
    );
  }

  /// CONSTRÓI CARDS DE OVERVIEW COM MÉTRICAS PRINCIPAIS
  /// Linha horizontal com 3 cards: Gastos, Viagens e Avaliação
  /// Cada card mostra valor atual e variação percentual
  Widget _buildOverviewCards() {
    return Row(
      children: [
        /// Card 1: Total de gastos do usuário
        Expanded(
          child: VelloCard(
            padding: const EdgeInsets.all(16),
            child: _buildSummaryCard(
              'Total Gastos',                                   // Título
              _analyticsData?['totalSpending'] ?? 'R\$ ---',   // Valor principal
              Icons.attach_money,                               // Ícone de dinheiro
              VelloTokensPremium.red500,                        // Cor vermelha (gastos)
              _analyticsData?['totalSpendingChange'] ?? '+0%',  // Variação percentual
            ),
          ),
        ),
        const SizedBox(width: 12),
        
        /// Card 2: Número de viagens realizadas
        Expanded(
          child: VelloCard(
            padding: const EdgeInsets.all(16),
            child: _buildSummaryCard(
              'Viagens',                                        // Título
              _analyticsData?['totalTrips'] ?? '0',            // Número de viagens
              Icons.directions_car,                            // Ícone de carro
              VelloTokensPremium.brandPrimaryOrange,           // Cor laranja da marca
              _analyticsData?['totalTripsChange'] ?? '+0%',    // Variação percentual
            ),
          ),
        ),
        const SizedBox(width: 12),
        
        /// Card 3: Avaliação média dada pelo usuário
        Expanded(
          child: VelloCard(
            padding: const EdgeInsets.all(16),
            child: _buildSummaryCard(
              'Avaliação',                                      // Título
              _analyticsData?['averageRating'] ?? '0.0',       // Nota média
              Icons.star,                                       // Ícone de estrela
              Colors.amber,                                     // Cor amarela (estrelas)
              _analyticsData?['averageRatingChange'] ?? '+0.0', // Variação na nota
            ),
          ),
        ),
      ],
    );
  }

  /// CONSTRÓI CARD INDIVIDUAL DE RESUMO
  /// Usado nos cards de overview para exibir métricas de forma consistente
  /// Parâmetros: título, valor principal, ícone, cor e mudança percentual
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color, String change) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header com ícone e indicador de mudança
        Row(
          children: [
            Icon(icon, color: color, size: 20), // Ícone temático colorido
            const Spacer(),                     // Empurra mudança para direita
            
            /// Indicador de mudança percentual com cor dinâmica
            Text(
              change,
              style: TextStyle(
                /// Verde para mudanças positivas (+), vermelho para negativas (-)
                color: change.startsWith('+') 
                  ? VelloTokensPremium.green500 
                  : VelloTokensPremium.red500,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        /// Valor principal em destaque
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: VelloTokensPremium.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        
        /// Título explicativo menor
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: VelloTokensPremium.textSecondary,
          ),
        ),
      ],
    );
  }

  /// CONSTRÓI SELETOR DE PERÍODO (SEMANA/MÊS/ANO)
  /// Permite ao usuário escolher timeframe para análise
  /// Afeta todos os gráficos e métricas exibidos
  Widget _buildPeriodSelector() {
    return VelloCard(
      padding: const EdgeInsets.all(4), // Padding mínimo para efeito de botões
      child: Row(
        children: [
          _buildPeriodButton('Semana', 'semana'),  // Botão para vista semanal
          _buildPeriodButton('Mês', 'mes'),        // Botão para vista mensal
          _buildPeriodButton('Ano', 'ano'),        // Botão para vista anual
        ],
      ),
    );
  }

  /// CONSTRÓI BOTÃO INDIVIDUAL DE PERÍODO
  /// Usado no seletor de período com visual de tab
  /// Parâmetros: label (texto) e period (valor interno)
  Widget _buildPeriodButton(String label, String period) {
    final isSelected = _selectedPeriod == period; // Verifica se está selecionado
    
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = period), // Atualiza período selecionado
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            /// Fundo laranja se selecionado, transparente se não
            color: isSelected ? VelloTokensPremium.brandPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              /// Texto mais bold se selecionado
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              /// Texto branco se selecionado, cinza se não
              color: isSelected ? VelloTokensPremium.white : VelloTokensPremium.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  /// CONSTRÓI GRÁFICO DE GASTOS AO LONGO DO TEMPO
  /// Gráfico de linha mostrando evolução dos gastos no período
  /// Inclui área preenchida abaixo da linha para melhor visualização
  Widget _buildSpendingChart() {
    return VelloCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Título do gráfico
          const Text(
            'Gastos ao Longo do Tempo',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          /// Container do gráfico de linha
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false), // Remove grid para visual mais limpo
                
                /// CONFIGURAÇÃO DOS EIXOS
                titlesData: FlTitlesData(
                  /// Eixo Y (esquerda) - valores em reais
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50, // Espaço reservado para labels
                      getTitlesWidget: (value, meta) {
                        return Text(
                          'R\$ ${value.toInt()}', // Formato: "R$ 25"
                          style: TextStyle(
                            fontSize: 10, 
                            color: VelloTokensPremium.textSecondary
                          )
                        );
                      },
                    ),
                  ),
                  
                  /// Eixo X (inferior) - dias da semana
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final days = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab', 'Dom'];
                        if (value.toInt() >= 0 && value.toInt() < days.length) {
                          return Text(
                            days[value.toInt()],
                            style: TextStyle(
                              fontSize: 10, 
                              color: VelloTokensPremium.textSecondary
                            )
                          );
                        }
                        return const Text('');  // Retorna vazio se índice inválido
                      },
                    ),
                  ),
                  
                  /// Esconde títulos dos outros lados
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                
                borderData: FlBorderData(show: false), // Remove bordas
                
                /// CONFIGURAÇÃO DA LINHA DE DADOS
                lineBarsData: [
                  LineChartBarData(
                    spots: _analyticsData?['spendingChartData'] ?? [], // Dados do gráfico
                    isCurved: true,                                    // Linha curva suave
                    color: VelloTokensPremium.brandPrimary,            // Cor laranja da marca
                    barWidth: 3,                                       // Espessura da linha
                    dotData: FlDotData(show: false),                   // Remove pontos na linha
                    
                    /// Área preenchida abaixo da linha
                    belowBarData: BarAreaData(
                      show: true,
                      color: VelloTokensPremium.brandPrimary.withOpacity(0.1), // Laranja claro
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI GRÁFICO DE VIAGENS POR HORÁRIO
  /// Gráfico de barras mostrando distribuição de viagens ao longo do dia
  /// Ajuda usuário a entender seus padrões de uso
  Widget _buildHourlyTripsChart() {
    return VelloCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Título do gráfico
          const Text(
            'Viagens por Horário',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          /// Container do gráfico de barras
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: false), // Remove grid
                
                /// CONFIGURAÇÃO DOS EIXOS
                titlesData: FlTitlesData(
                  /// Eixo Y (esquerda) - número de viagens
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}', // Número simples
                          style: TextStyle(
                            fontSize: 10, 
                            color: VelloTokensPremium.textSecondary
                          )
                        );
                      },
                    ),
                  ),
                  
                  /// Eixo X (inferior) - horas do dia
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}h', // Formato: "14h"
                          style: TextStyle(
                            fontSize: 10, 
                            color: VelloTokensPremium.textSecondary
                          )
                        );
                      },
                    ),
                  ),
                  
                  /// Esconde títulos dos outros lados
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                
                borderData: FlBorderData(show: false), // Remove bordas
                /// Dados das barras (24 horas)
                barGroups: _analyticsData?['hourlyTripsData'] ?? [],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// CONSTRÓI SEÇÃO COMPLETA DE INSIGHTS
  /// Inclui seletor de período, gráficos e análises
  /// Seção principal da tela com todas as informações detalhadas
  Widget _buildInsightsSection() {
    return Column(
      children: [
        /// Componente 1: Seletor de período
        _buildPeriodSelector(),
        const SizedBox(height: 20),
        
        /// Componente 2: Gráfico de gastos
        _buildSpendingChart(),
        const SizedBox(height: 20),
        
        /// Componente 3: Gráfico de viagens por horário
        _buildHourlyTripsChart(),
        const SizedBox(height: 20),
        
        /// Componente 4: Análise de padrões pessoais
        _buildPerformanceAnalysis(),
        const SizedBox(height: 20),
        
        /// Componente 5: Simulador de cenários
        _buildScenarioSimulator(),
      ],
    );
  }

  /// CONSTRÓI SEÇÃO DE ANÁLISE DE PADRÕES
  /// Lista de métricas sobre comportamento e performance do usuário
  /// Inclui tempo médio, economia, distância e horário preferido
  Widget _buildPerformanceAnalysis() {
    return VelloCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Título da seção
          const Text(
            'Análise de Padrões',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          /// Lista de itens de performance
          /// Mapeia dados simulados para widgets visuais
          ...(_analyticsData?['performance'] as List<Map<String, dynamic>>? ?? []).map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildPerformanceItem(
              item['title'],  // Título da métrica
              item['value'],  // Valor da métrica
              item['icon'],   // Ícone representativo
              item['color'],  // Cor temática
            ),
          )),
        ],
      ),
    );
  }

  /// CONSTRÓI ITEM INDIVIDUAL DE PERFORMANCE
  /// Linha horizontal com ícone, título e valor
  /// Usado na análise de padrões para consistência visual
  Widget _buildPerformanceItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        /// Ícone com fundo colorido
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),        // Fundo da cor com transparência
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        
        /// Título da métrica (expansível)
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14, 
              color: VelloTokensPremium.textSecondary
            ),
          ),
        ),
        
        /// Valor da métrica em destaque
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: VelloTokensPremium.textPrimary,
          ),
        ),
      ],
    );
  }

  /// CONSTRÓI SIMULADOR DE CENÁRIOS "E SE..."
  /// Lista de simulações para ajudar usuário a entender impactos
  /// Cada cenário mostra impacto diário e mensal de mudanças de comportamento
  Widget _buildScenarioSimulator() {
    return VelloCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Título da seção
          const Text(
            'Simulador de Economia',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          /// Lista de cenários simulados
          /// Mapeia dados simulados para widgets de cenário
          ...(_analyticsData?['scenarios'] as List<Map<String, dynamic>>? ?? []).map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildScenarioOption(
              item['title'],    // Pergunta do cenário
              item['daily'],    // Impacto diário
              item['monthly'],  // Impacto mensal
              item['icon'],     // Ícone representativo
              item['color'],    // Cor temática
            ),
          )),
        ],
      ),
    );
  }

  /// CONSTRÓI OPÇÃO INDIVIDUAL DE CENÁRIO
  /// Card com pergunta "E se..." e impactos calculados
  /// Visual atrativo com cores temáticas para cada tipo de cenário
  Widget _buildScenarioOption(String title, String dailyImpact, String monthlyImpact, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),               // Fundo colorido muito sutil
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)), // Borda colorida sutil
      ),
      child: Row(
        children: [
          /// Ícone do cenário com fundo colorido
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),           // Fundo um pouco mais escuro
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          
          /// Informações do cenário (expansível)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Pergunta/título do cenário
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                
                /// Impactos diário e mensal
                Row(
                  children: [
                    /// Impacto diário em destaque
                    Text(
                      dailyImpact,
                      style: TextStyle(
                        fontSize: 12,
                        color: color,                    // Cor temática
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    
                    /// Impacto mensal secundário
                    Text(
                      monthlyImpact,
                      style: TextStyle(
                        fontSize: 11,
                        color: VelloTokensPremium.textSecondary, // Cor mais sutil
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}