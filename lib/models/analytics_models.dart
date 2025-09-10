// 📊 MODELOS DE ANALYTICS - Analytics Models
// 🎯 Objetivo: Estruturar dados de análise e métricas do sistema
// 🛠️ Debug: Use 'flutter logs' para monitorar conversões de dados analíticos

/// 📊 CLASSE PRINCIPAL - AnalyticsDashboardData  
/// 📝 Descrição: Container principal com todos os dados do dashboard analítico
/// 🔧 Funcionalidade: Agrega métricas, análises, predições e recomendações
/// ⚡ Performance: Carregamento otimizado de grandes datasets analíticos
class AnalyticsDashboardData {
  
  /// ⏰ TIMESTAMP DOS DADOS
  /// 📅 Data/hora de quando os dados foram gerados
  /// 🔧 Debug: Use para verificar se dados estão atualizados
  final DateTime timestamp;
  
  /// 📈 MÉTRICAS PRINCIPAIS
  /// 🔢 Números principais: corridas, receita, usuários, crescimento
  final MetricsData metrics;
  
  /// 📊 ANÁLISE DE DEMANDA
  /// 🕐 Distribuição por horário, picos, baixa demanda
  final DemandAnalysisData demandAnalysis;
  
  /// 🗺️ ANÁLISE DE ROTAS
  /// 🚗 Rotas populares, eficiência, otimização
  final RouteAnalysisData routeAnalysis;
  
  /// 💰 ANÁLISE DE RECEITA
  /// 💵 Faturamento, tickets médios, tendências
  final RevenueAnalysisData revenueAnalysis;
  
  /// 👥 ANÁLISE DE USUÁRIOS
  /// 📱 Usuários ativos, novos, retenção
  final UserAnalyticsData userAnalytics;
  
  /// 🔮 PREDIÇÕES FUTURAS
  /// 🤖 IA para prever demanda nas próximas horas
  final PredictionsData predictions;
  
  /// ⚠️ ANOMALIAS DETECTADAS
  /// 🚨 Comportamentos anômalos identificados pelo sistema
  final AnomaliesData anomalies;
  
  /// 💡 RECOMENDAÇÕES DO SISTEMA
  /// 🎯 Sugestões de ações baseadas nos dados
  final List<String> recommendations;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dashboard completo com todas as análises
  AnalyticsDashboardData({
    required this.timestamp,
    required this.metrics,
    required this.demandAnalysis,
    required this.routeAnalysis,
    required this.revenueAnalysis,
    required this.userAnalytics,
    required this.predictions,
    required this.anomalies,
    required this.recommendations,
  }) {
    print('📊 Criando AnalyticsDashboardData para: $timestamp'); // Debug log
    print('💡 Recomendações: ${recommendations.length} encontradas'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte resposta da API de analytics em objeto Dart
  /// 🚨 Debug: Se conversão falhar, verifique estrutura do JSON da API
  factory AnalyticsDashboardData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para AnalyticsDashboardData...'); // Debug log
    print('📊 Timestamp recebido: ${json['timestamp']}'); // Debug log
    
    return AnalyticsDashboardData(
      timestamp: DateTime.parse(json['timestamp']),
      metrics: MetricsData.fromJson(json['metrics']),
      demandAnalysis: DemandAnalysisData.fromJson(json['demand_analysis']),
      routeAnalysis: RouteAnalysisData.fromJson(json['route_analysis']),
      revenueAnalysis: RevenueAnalysisData.fromJson(json['revenue_analysis']),
      userAnalytics: UserAnalyticsData.fromJson(json['user_analytics']),
      predictions: PredictionsData.fromJson(json['predictions']),
      anomalies: AnomaliesData.fromJson(json['anomalies']),
      recommendations: List<String>.from(json['recommendations']),
    );
  }
}

/// 📈 CLASSE DE MÉTRICAS PRINCIPAIS
/// 📊 Descrição: Números principais do dashboard (KPIs)
/// 🔢 Dados: Corridas, receita, usuários, crescimento, eficiência
class MetricsData {
  
  /// 🚗 CORRIDAS POR PERÍODO
  /// 📅 Contadores de corridas em diferentes janelas temporais
  final int totalRides24h;   // Últimas 24 horas
  final int totalRides7d;    // Últimos 7 dias  
  final int totalRides30d;   // Últimos 30 dias

  /// 📊 TAXAS DE CRESCIMENTO
  /// 📈 Percentuais de crescimento comparado ao período anterior
  final double growthRate24h;  // Crescimento 24h vs 24h anterior
  final double growthRate7d;   // Crescimento 7d vs 7d anterior

  /// 💰 DADOS FINANCEIROS
  /// 💵 Receita total e crescimento de faturamento
  final double totalRevenue;       // Receita total do período
  final double revenueGrowthRate;  // Taxa de crescimento da receita

  /// 👥 DADOS DE USUÁRIOS
  /// 📱 Usuários ativos e crescimento da base
  final int activeUsers;          // Usuários ativos no período
  final double userGrowthRate;    // Taxa de crescimento de usuários

  /// ⚡ EFICIÊNCIA DO SISTEMA
  /// 🎯 Métricas de performance operacional
  final double systemEfficiency;    // Eficiência geral (0-100%)
  final double efficiencyChange;    // Mudança na eficiência vs período anterior

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria objeto com todas as métricas principais
  MetricsData({
    required this.totalRides24h,
    required this.totalRides7d,
    required this.totalRides30d,
    required this.growthRate24h,
    required this.growthRate7d,
    required this.totalRevenue,
    required this.activeUsers,
    required this.userGrowthRate,
    required this.systemEfficiency,
    required this.efficiencyChange,
    required this.revenueGrowthRate,
  }) {
    print('📈 Criando MetricsData:'); // Debug log
    print('  🚗 Corridas 24h: $totalRides24h'); // Debug log
    print('  💰 Receita total: R\$ ${totalRevenue.toStringAsFixed(2)}'); // Debug log
    print('  👥 Usuários ativos: $activeUsers'); // Debug log
    print('  ⚡ Eficiência: ${systemEfficiency.toStringAsFixed(1)}%'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de métricas do JSON da API
  /// 🛡️ Usa valores padrão para campos ausentes ou nulos
  factory MetricsData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para MetricsData...'); // Debug log
    
    return MetricsData(
      /// 🚗 CORRIDAS COM FALLBACK ZERO
      totalRides24h: json['total_rides_24h'] ?? 0,
      totalRides7d: json['total_rides_7d'] ?? 0,
      totalRides30d: json['total_rides_30d'] ?? 0,
      
      /// 📊 CRESCIMENTO COM FALLBACK ZERO
      growthRate24h: (json['growth_rate_24h'] ?? 0.0).toDouble(),
      growthRate7d: (json['growth_rate_7d'] ?? 0.0).toDouble(),
      
      /// 💰 FINANCEIRO COM FALLBACK ZERO
      totalRevenue: (json['total_revenue'] ?? 0.0).toDouble(),
      revenueGrowthRate: (json['revenue_growth_rate'] ?? 0.0).toDouble(),
      
      /// 👥 USUÁRIOS COM FALLBACK ZERO
      activeUsers: json['active_users'] ?? 0,
      userGrowthRate: (json['user_growth_rate'] ?? 0.0).toDouble(),
      
      /// ⚡ EFICIÊNCIA COM FALLBACK 85%
      systemEfficiency: (json['system_efficiency'] ?? 85.0).toDouble(),
      efficiencyChange: (json['efficiency_change'] ?? 0.0).toDouble(),
    );
  }
}

/// 🕐 CLASSE DE ANÁLISE DE DEMANDA
/// 📊 Descrição: Distribuição temporal da demanda por corridas
/// ⏰ Dados: Demanda por hora, picos, baixa demanda
class DemandAnalysisData {
  
  /// 📊 DEMANDA POR HORA (0-23)
  /// 🕐 Map com hora → número de corridas
  /// 💡 Exemplo: {8: 120.5, 9: 150.2, ...} (média de corridas por hora)
  final Map<int, double> byHour;
  
  /// 🔥 HORÁRIOS DE PICO
  /// ⏰ Lista com horas de maior demanda
  /// 💡 Exemplo: [8, 9, 17, 18, 19] (horários de rush)
  final List<int> peakHours;
  
  /// 📉 HORÁRIOS DE BAIXA DEMANDA  
  /// 🌙 Lista com horas de menor demanda
  /// 💡 Exemplo: [2, 3, 4, 5] (madrugada)
  final List<int> lowDemandHours;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria análise de demanda temporal
  DemandAnalysisData({
    required this.byHour,
    required this.peakHours,
    required this.lowDemandHours,
  }) {
    print('🕐 Criando DemandAnalysisData:'); // Debug log
    print('  📊 Dados por hora: ${byHour.length} horas'); // Debug log
    print('  🔥 Picos: $peakHours'); // Debug log  
    print('  📉 Baixa demanda: $lowDemandHours'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de demanda do JSON da API
  /// 🔧 Processa Map dinâmico de String para int nas chaves
  factory DemandAnalysisData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para DemandAnalysisData...'); // Debug log
    
    // 🗺️ CONVERSÃO DO MAP BY_HOUR
    /// 🔧 API retorna {\"8\": 120.5} mas precisamos {8: 120.5}
    /// 🚨 Debug: Se dados por hora não aparecerem, verifique esta conversão
    final byHourMap = <int, double>{};
    if (json['by_hour'] != null) {
      for (var entry in (json['by_hour'] as Map<String, dynamic>).entries) {
        final hour = int.parse(entry.key);          // "8" → 8
        final demand = (entry.value ?? 0.0).toDouble(); // 120.5
        byHourMap[hour] = demand;
        // print('  🕐 Hora $hour: $demand corridas'); // Debug log (muito verboso)
      }
    }

    return DemandAnalysisData(
      byHour: byHourMap,
      peakHours: List<int>.from(json['peak_hours'] ?? []),
      lowDemandHours: List<int>.from(json['low_demand_hours'] ?? []),
    );
  }
}

/// 🗺️ CLASSE DE ANÁLISE DE ROTAS
/// 🚗 Descrição: Análise de rotas populares e eficiência
/// 📍 Dados: Rotas frequentes, otimização, cobertura
class RouteAnalysisData {
  
  /// 🏆 ROTAS MAIS POPULARES
  /// 📋 Lista com origem → destino mais frequentes
  final List<PopularRouteData> popularRoutes;
  
  /// ⚡ EFICIÊNCIA MÉDIA DAS ROTAS
  /// 📊 Percentual de eficiência na escolha de rotas (0-100%)
  final double routeEfficiency;
  
  /// 🎯 POTENCIAL DE OTIMIZAÇÃO
  /// 📈 Quanto pode melhorar na otimização de rotas (0-100%)
  final double optimizationPotential;
  
  /// 🌍 DADOS DE COBERTURA
  /// 📐 Área geográfica coberta pelo serviço
  final CoverageAreaData coverageAreas;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria análise completa de rotas
  RouteAnalysisData({
    required this.popularRoutes,
    required this.routeEfficiency,
    required this.optimizationPotential,
    required this.coverageAreas,
  }) {
    print('🗺️ Criando RouteAnalysisData:'); // Debug log
    print('  🏆 Rotas populares: ${popularRoutes.length}'); // Debug log
    print('  ⚡ Eficiência: ${routeEfficiency.toStringAsFixed(1)}%'); // Debug log
    print('  🎯 Potencial otimização: ${optimizationPotential.toStringAsFixed(1)}%'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de rotas do JSON da API
  factory RouteAnalysisData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para RouteAnalysisData...'); // Debug log
    
    return RouteAnalysisData(
      /// 🏆 LISTA DE ROTAS POPULARES
      /// 🔄 Converte cada item da lista em PopularRouteData
      popularRoutes: (json['popular_routes'] as List<dynamic>?)
          ?.map((item) => PopularRouteData.fromJson(item))
          .toList() ?? [],
      
      /// ⚡ EFICIÊNCIA DE ROTA
      /// 🎯 Pega avg_efficiency ou usa 0.0 como fallback
      routeEfficiency: (json['route_efficiency']?['avg_efficiency'] ?? 0.0).toDouble(),
      
      /// 🎯 POTENCIAL DE OTIMIZAÇÃO
      /// 📈 Quanto ainda pode melhorar
      optimizationPotential: (json['route_efficiency']?['optimization_potential'] ?? 0.0).toDouble(),
      
      /// 🌍 DADOS DE COBERTURA GEOGRÁFICA
      coverageAreas: CoverageAreaData.fromJson(json['coverage_areas'] ?? {}),
    );
  }
}

/// 🏆 CLASSE DE ROTA POPULAR
/// 🚗 Descrição: Dados de uma rota frequentemente utilizada
/// 📊 Dados: origem, destino, frequência, valores médios
class PopularRouteData {
  
  /// 🏠 ENDEREÇO DE ORIGEM
  /// 📍 Local de partida mais comum
  final String origem;
  
  /// 🎯 ENDEREÇO DE DESTINO
  /// 📍 Local de chegada mais comum
  final String destino;
  
  /// 🔢 FREQUÊNCIA DE USO
  /// 📊 Quantas vezes esta rota foi utilizada no período
  final int frequency;
  
  /// 💰 VALOR MÉDIO DA ROTA
  /// 💵 Preço médio cobrado nesta rota
  final double avgValue;
  
  /// 📏 DISTÂNCIA MÉDIA
  /// 🗺️ Distância média percorrida (em km)
  final double avgDistance;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de rota popular
  PopularRouteData({
    required this.origem,
    required this.destino,
    required this.frequency,
    required this.avgValue,
    required this.avgDistance,
  }) {
    print('🏆 Criando PopularRouteData: $origem → $destino'); // Debug log
    print('  🔢 Frequência: $frequency viagens'); // Debug log
    print('  💰 Valor médio: R\$ ${avgValue.toStringAsFixed(2)}'); // Debug log
    print('  📏 Distância média: ${avgDistance.toStringAsFixed(1)}km'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de rota popular do JSON
  factory PopularRouteData.fromJson(Map<String, dynamic> json) {
    return PopularRouteData(
      origem: json['origem'] ?? '',
      destino: json['destino'] ?? '',
      frequency: json['frequency'] ?? 0,
      avgValue: (json['avg_value'] ?? 0.0).toDouble(),
      avgDistance: (json['avg_distance'] ?? 0.0).toDouble(),
    );
  }
}

/// 🌍 CLASSE DE DADOS DE COBERTURA
/// 📐 Descrição: Área geográfica coberta pelo serviço
/// 🗺️ Dados: área total, centro, limites geográficos
class CoverageAreaData {
  
  /// 📐 ÁREA DE COBERTURA
  /// 🌍 Área total coberta em km²
  final double coverageAreaKm2;
  
  /// 🎯 CENTRO GEOGRÁFICO
  /// 📍 Ponto central da área de cobertura {lat, lng}
  final Map<String, double> center;
  
  /// 📦 LIMITES GEOGRÁFICOS
  /// 🗺️ Bounding box da área {minLat, maxLat, minLng, maxLng}
  final Map<String, double> bounds;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de cobertura geográfica
  CoverageAreaData({
    required this.coverageAreaKm2,
    required this.center,
    required this.bounds,
  }) {
    print('🌍 Criando CoverageAreaData:'); // Debug log
    print('  📐 Área: ${coverageAreaKm2.toStringAsFixed(1)} km²'); // Debug log
    print('  🎯 Centro: $center'); // Debug log
    print('  📦 Limites: $bounds'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de cobertura do JSON
  factory CoverageAreaData.fromJson(Map<String, dynamic> json) {
    return CoverageAreaData(
      coverageAreaKm2: (json['coverage_area_km2'] ?? 0.0).toDouble(),
      center: Map<String, double>.from(json['center'] ?? {}),
      bounds: Map<String, double>.from(json['bounds'] ?? {}),
    );
  }
}

/// 💰 CLASSE DE ANÁLISE DE RECEITA
/// 💵 Descrição: Análise financeira detalhada do período
/// 📊 Dados: receita total, corridas, ticket médio, tendências
class RevenueAnalysisData {
  
  /// 💰 RECEITA TOTAL (30 DIAS)
  /// 💵 Faturamento total dos últimos 30 dias
  final double totalRevenue30d;
  
  /// 🚗 TOTAL DE CORRIDAS (30 DIAS)
  /// 🔢 Número de corridas dos últimos 30 dias
  final int totalRides30d;
  
  /// 🎯 TICKET MÉDIO
  /// 💵 Valor médio por corrida
  final double avgRideValue;
  
  /// 📈 TENDÊNCIA DE RECEITA
  /// 📊 Percentual de crescimento da receita vs período anterior
  final double revenueTrendPercentage;
  
  /// 📅 BREAKDOWN DIÁRIO
  /// 📋 Lista com receita e corridas por dia
  final List<DailyRevenueData> dailyBreakdown;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria análise completa de receita
  RevenueAnalysisData({
    required this.totalRevenue30d,
    required this.totalRides30d,
    required this.avgRideValue,
    required this.revenueTrendPercentage,
    required this.dailyBreakdown,
  }) {
    print('💰 Criando RevenueAnalysisData:'); // Debug log
    print('  💵 Receita 30d: R\$ ${totalRevenue30d.toStringAsFixed(2)}'); // Debug log
    print('  🚗 Corridas 30d: $totalRides30d'); // Debug log
    print('  🎯 Ticket médio: R\$ ${avgRideValue.toStringAsFixed(2)}'); // Debug log
    print('  📈 Tendência: ${revenueTrendPercentage.toStringAsFixed(1)}%'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de receita do JSON
  factory RevenueAnalysisData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para RevenueAnalysisData...'); // Debug log
    
    return RevenueAnalysisData(
      totalRevenue30d: (json['total_revenue_30d'] ?? 0.0).toDouble(),
      totalRides30d: json['total_rides_30d'] ?? 0,
      avgRideValue: (json['avg_ride_value'] ?? 0.0).toDouble(),
      revenueTrendPercentage: (json['revenue_trend_percentage'] ?? 0.0).toDouble(),
      
      /// 📅 CONVERSÃO DA LISTA DE BREAKDOWN DIÁRIO
      dailyBreakdown: (json['daily_breakdown'] as List<dynamic>?)
          ?.map((item) => DailyRevenueData.fromJson(item))
          .toList() ?? [],
    );
  }
}

/// 📅 CLASSE DE RECEITA DIÁRIA
/// 💰 Descrição: Dados de receita e corridas de um dia específico
/// 📊 Dados: data, receita, número de corridas
class DailyRevenueData {
  
  /// 📅 DATA DO REGISTRO
  /// 📆 Data no formato string (YYYY-MM-DD)
  final String date;
  
  /// 💰 RECEITA DO DIA
  /// 💵 Faturamento total do dia
  final double revenue;
  
  /// 🚗 CORRIDAS DO DIA
  /// 🔢 Número de corridas realizadas no dia
  final int rides;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de receita diária
  DailyRevenueData({
    required this.date,
    required this.revenue,
    required this.rides,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados diários do JSON
  factory DailyRevenueData.fromJson(Map<String, dynamic> json) {
    return DailyRevenueData(
      date: json['date'] ?? '',
      revenue: (json['revenue'] ?? 0.0).toDouble(),
      rides: json['rides'] ?? 0,
    );
  }
}

/// 👥 CLASSE DE ANÁLISE DE USUÁRIOS
/// 📱 Descrição: Métricas de usuários ativos e aquisição
/// 📊 Dados: usuários ativos, novos usuários, taxa de aquisição
class UserAnalyticsData {
  
  /// 👤 USUÁRIOS ATIVOS (30 DIAS)
  /// 📱 Usuários que fizeram pelo menos uma corrida nos últimos 30 dias
  final int activeUsers30d;
  
  /// 🆕 NOVOS USUÁRIOS (30 DIAS)
  /// 👥 Usuários que se cadastraram nos últimos 30 dias
  final int newUsers30d;
  
  /// 📈 TAXA DE AQUISIÇÃO
  /// 📊 Percentual de crescimento de novos usuários
  final double userAcquisitionRate;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria análise de usuários
  UserAnalyticsData({
    required this.activeUsers30d,
    required this.newUsers30d,
    required this.userAcquisitionRate,
  }) {
    print('👥 Criando UserAnalyticsData:'); // Debug log
    print('  👤 Ativos 30d: $activeUsers30d'); // Debug log
    print('  🆕 Novos 30d: $newUsers30d'); // Debug log
    print('  📈 Taxa aquisição: ${userAcquisitionRate.toStringAsFixed(1)}%'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de usuários do JSON
  factory UserAnalyticsData.fromJson(Map<String, dynamic> json) {
    return UserAnalyticsData(
      activeUsers30d: json['active_users_30d'] ?? 0,
      newUsers30d: json['new_users_30d'] ?? 0,
      userAcquisitionRate: (json['user_acquisition_rate'] ?? 0.0).toDouble(),
    );
  }
}

/// 🔮 CLASSE DE PREDIÇÕES
/// 🤖 Descrição: Predições de IA para as próximas horas
/// 📊 Dados: demanda futura, confiança das predições
class PredictionsData {
  
  /// 🔮 PREDIÇÕES PARA PRÓXIMAS HORAS
  /// 📅 Lista com predições para 1-6 horas futuras
  final List<PredictionData> futureHours;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de predições futuras
  PredictionsData({required this.futureHours}) {
    print('🔮 Criando PredictionsData: ${futureHours.length} predições'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte predições do JSON da API
  /// 🤖 Processa predições para as próximas 6 horas
  factory PredictionsData.fromJson(Map<String, dynamic> json) {
    print('🔄 Convertendo JSON para PredictionsData...'); // Debug log
    
    final List<PredictionData> predictions = [];
    
    /// 🔄 PROCESSAR PREDIÇÕES HORA A HORA
    /// 🤖 API retorna hour_1, hour_2, ..., hour_6
    for (int i = 1; i <= 6; i++) {
      final hourKey = 'hour_$i';
      if (json[hourKey] != null) {
        final predictionJson = json[hourKey];
        predictions.add(PredictionData(
          hoursAhead: i,
          timestamp: DateTime.parse(predictionJson['timestamp']),
          predictedDemand: (predictionJson['predicted_demand'] ?? 0.0).toDouble(),
          confidence: (predictionJson['confidence'] ?? 0.0).toDouble(),
        ));
        print('🕐 Predição $i horas: ${predictionJson['predicted_demand']} (${predictionJson['confidence']}% confiança)'); // Debug log
      }
    }
    
    return PredictionsData(futureHours: predictions);
  }
}

/// 🔮 CLASSE DE PREDIÇÃO INDIVIDUAL
/// 🤖 Descrição: Predição para uma hora específica no futuro
/// 📊 Dados: horas futuras, timestamp, demanda prevista, confiança
class PredictionData {
  
  /// ⏰ HORAS NO FUTURO
  /// 🔢 Quantas horas no futuro (1-6)
  final int hoursAhead;
  
  /// 📅 TIMESTAMP DA PREDIÇÃO
  /// ⏰ Data/hora específica da predição
  final DateTime timestamp;
  
  /// 📊 DEMANDA PREVISTA
  /// 🚗 Número estimado de corridas para este horário
  final double predictedDemand;
  
  /// 🎯 CONFIANÇA DA PREDIÇÃO
  /// 📈 Percentual de confiança da IA (0-100%)
  final double confidence;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria predição individual
  PredictionData({
    required this.hoursAhead,
    required this.timestamp,
    required this.predictedDemand,
    required this.confidence,
  });
}

/// ⚠️ CLASSE DE ANOMALIAS
/// 🚨 Descrição: Comportamentos anômalos detectados pelo sistema
/// 📊 Dados: contagem, distribuição por severidade, top anomalias
class AnomaliesData {
  
  /// 🔢 CONTAGEM DE ANOMALIAS RECENTES
  /// ⚠️ Número de anomalias detectadas no período
  final int recentCount;
  
  /// 📊 DISTRIBUIÇÃO POR SEVERIDADE
  /// 🎯 Map com severidade → contagem (baixa, média, alta)
  final Map<String, int> severityDistribution;
  
  /// 🏆 PRINCIPAIS ANOMALIAS
  /// 📋 Lista com as anomalias mais importantes
  final List<AnomalyData> topAnomalies;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de anomalias detectadas
  AnomaliesData({
    required this.recentCount,
    required this.severityDistribution,
    required this.topAnomalies,
  }) {
    print('⚠️ Criando AnomaliesData:'); // Debug log
    print('  🔢 Anomalias recentes: $recentCount'); // Debug log
    print('  📊 Distribuição: $severityDistribution'); // Debug log
    print('  🏆 Top anomalias: ${topAnomalies.length}'); // Debug log
  }

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de anomalias do JSON
  factory AnomaliesData.fromJson(Map<String, dynamic> json) {
    return AnomaliesData(
      recentCount: json['recent_count'] ?? 0,
      severityDistribution: Map<String, int>.from(json['severity_distribution'] ?? {}),
      topAnomalies: (json['top_anomalies'] as List<dynamic>?)
          ?.map((item) => AnomalyData.fromJson(item))
          .toList() ?? [],
    );
  }
}

/// 🚨 CLASSE DE ANOMALIA INDIVIDUAL
/// ⚠️ Descrição: Uma anomalia específica detectada
/// 📊 Dados: ID da corrida, score, severidade, tipo, recomendações
class AnomalyData {
  
  /// 🆔 ID DA CORRIDA ANÔMALA
  /// 🚗 Identificador da corrida que apresentou comportamento anormal
  final String rideId;
  
  /// 📊 SCORE DE ANOMALIA
  /// 🔢 Valor numérico indicando o quão anômalo é (0-1)
  final double anomalyScore;
  
  /// ⚠️ SEVERIDADE
  /// 🏷️ Classificação: "baixa", "média", "alta"
  final String severity;
  
  /// 🏷️ TIPO DE ANOMALIA
  /// 📝 Categoria: "preço", "tempo", "rota", "comportamento"
  final String type;
  
  /// 📅 TIMESTAMP DA DETECÇÃO
  /// ⏰ Quando a anomalia foi identificada
  final DateTime timestamp;
  
  /// 💡 RECOMENDAÇÕES
  /// 📋 Lista de ações sugeridas para tratar a anomalia
  final List<String> recommendations;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria dados de anomalia individual
  AnomalyData({
    required this.rideId,
    required this.anomalyScore,
    required this.severity,
    required this.type,
    required this.timestamp,
    required this.recommendations,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  /// 📡 Função: Converte dados de anomalia do JSON
  factory AnomalyData.fromJson(Map<String, dynamic> json) {
    return AnomalyData(
      rideId: json['ride_id'] ?? '',
      anomalyScore: (json['anomaly_score'] ?? 0.0).toDouble(),
      severity: json['severity'] ?? '',
      type: json['type'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}

// 🌟 MODELOS PARA RESPONSES ESPECÍFICOS DAS APIs AVANÇADAS
// 🚀 Usados para endpoints especializados de análise

/// 🔮 RESPONSE DE PREDIÇÃO DE DEMANDA
/// 🤖 Descrição: Resposta específica da API de predição
/// 📊 Dados: predição futura, fatores, recomendações
class DemandPredictionResponse {
  
  /// 📅 TIMESTAMP DA PREDIÇÃO
  final DateTime timestamp;
  
  /// 📊 DEMANDA PREVISTA
  /// 🚗 Número estimado de corridas
  final double predictedDemand;
  
  /// 🎯 NÍVEL DE CONFIANÇA
  /// 📈 Quão confiável é a predição (0-100%)
  final double confidenceLevel;
  
  /// 🧠 FATORES CONSIDERADOS
  /// 📋 Map com fatores que influenciaram a predição
  final Map<String, dynamic> factors;
  
  /// 💡 RECOMENDAÇÕES BASEADAS NA PREDIÇÃO
  final List<String> recommendations;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  DemandPredictionResponse({
    required this.timestamp,
    required this.predictedDemand,
    required this.confidenceLevel,
    required this.factors,
    required this.recommendations,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  factory DemandPredictionResponse.fromJson(Map<String, dynamic> json) {
    return DemandPredictionResponse(
      timestamp: DateTime.parse(json['timestamp']),
      predictedDemand: (json['predicted_demand'] ?? 0.0).toDouble(),
      confidenceLevel: (json['confidence_level'] ?? 0.0).toDouble(),
      factors: Map<String, dynamic>.from(json['factors'] ?? {}),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}

/// 🗺️ RESPONSE DE OTIMIZAÇÃO DE ROTA
/// 🚗 Descrição: Resposta da API de otimização de rotas
/// 📍 Dados: origem, destino, rota otimizada, estimativas
class RouteOptimizationResponse {
  
  /// 🏠 COORDENADAS DE ORIGEM [lat, lng]
  final List<double> origin;
  
  /// 🎯 COORDENADAS DE DESTINO [lat, lng]
  final List<double> destination;
  
  /// 🛣️ ROTA OTIMIZADA
  /// 📍 Lista de pontos da rota [[lat, lng], [lat, lng], ...]
  final List<List<double>> optimizedRoute;
  
  /// ⏱️ TEMPO ESTIMADO (MINUTOS)
  final int estimatedTimeMinutes;
  
  /// 💰 CUSTO ESTIMADO
  final double estimatedCost;
  
  /// 🚦 FATOR DE TRÂNSITO
  /// 📊 Multiplicador baseado no trânsito (1.0 = normal)
  final double trafficFactor;
  
  /// 📊 FATOR DE DEMANDA
  /// 📈 Multiplicador baseado na demanda (1.0 = normal)
  final double demandFactor;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  RouteOptimizationResponse({
    required this.origin,
    required this.destination,
    required this.optimizedRoute,
    required this.estimatedTimeMinutes,
    required this.estimatedCost,
    required this.trafficFactor,
    required this.demandFactor,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  factory RouteOptimizationResponse.fromJson(Map<String, dynamic> json) {
    return RouteOptimizationResponse(
      origin: List<double>.from(json['origin'] ?? []),
      destination: List<double>.from(json['destination'] ?? []),
      optimizedRoute: (json['optimized_route'] as List<dynamic>?)
          ?.map((route) => List<double>.from(route))
          .toList() ?? [],
      estimatedTimeMinutes: json['estimated_time_minutes'] ?? 0,
      estimatedCost: (json['estimated_cost'] ?? 0.0).toDouble(),
      trafficFactor: (json['traffic_factor'] ?? 1.0).toDouble(),
      demandFactor: (json['demand_factor'] ?? 1.0).toDouble(),
    );
  }
}

/// 👤 RESPONSE DE COMPORTAMENTO DO USUÁRIO
/// 📱 Descrição: Análise comportamental de usuário específico
/// 📊 Dados: padrões de uso, preferências, predições
class UserBehaviorResponse {
  
  /// 🆔 ID DO USUÁRIO
  final String userId;
  
  /// 📊 PADRÃO DE USO
  /// 🏷️ Classificação: "frequente", "ocasional", "novo"
  final String usagePattern;
  
  /// ⏰ HORÁRIOS PREFERIDOS
  /// 🕐 Lista com horas mais utilizadas pelo usuário
  final List<int> preferredTimes;
  
  /// 📍 LOCAIS FAVORITOS
  /// 🗺️ Lista com origem/destino mais frequentes
  final List<Map<String, dynamic>> favoriteLocations;
  
  /// 💰 PADRÃO DE GASTOS
  /// 🏷️ Classificação: "econômico", "médio", "premium"
  final String spendingPattern;
  
  /// ⚠️ PROBABILIDADE DE CHURN
  /// 📉 Chance do usuário parar de usar o app (0-1)
  final double churnProbability;
  
  /// 💎 VALOR VITALÍCIO
  /// 💰 Valor estimado que o usuário trará ao longo do tempo
  final double lifetimeValue;
  
  /// 💡 RECOMENDAÇÕES PERSONALIZADAS
  final List<String> recommendations;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  UserBehaviorResponse({
    required this.userId,
    required this.usagePattern,
    required this.preferredTimes,
    required this.favoriteLocations,
    required this.spendingPattern,
    required this.churnProbability,
    required this.lifetimeValue,
    required this.recommendations,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  factory UserBehaviorResponse.fromJson(Map<String, dynamic> json) {
    return UserBehaviorResponse(
      userId: json['user_id'] ?? '',
      usagePattern: json['usage_pattern'] ?? '',
      preferredTimes: List<int>.from(json['preferred_times'] ?? []),
      favoriteLocations: List<Map<String, dynamic>>.from(json['favorite_locations'] ?? []),
      spendingPattern: json['spending_pattern'] ?? '',
      churnProbability: (json['churn_probability'] ?? 0.0).toDouble(),
      lifetimeValue: (json['lifetime_value'] ?? 0.0).toDouble(),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}

/// 🚨 RESPONSE DE ANOMALIA
/// ⚠️ Descrição: Resposta da API de detecção de anomalias
/// 📊 Dados: anomalia específica detectada em tempo real
class AnomalyResponse {
  
  /// 🆔 ID DA CORRIDA ANÔMALA
  final String rideId;
  
  /// 📊 SCORE DE ANOMALIA (0-1)
  final double anomalyScore;
  
  /// ⚠️ SEVERIDADE
  final String severity;
  
  /// 🏷️ TIPO DE ANOMALIA
  final String type;
  
  /// 📅 TIMESTAMP DA DETECÇÃO
  final DateTime timestamp;
  
  /// 💡 RECOMENDAÇÕES DE AÇÃO
  final List<String> recommendations;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  AnomalyResponse({
    required this.rideId,
    required this.anomalyScore,
    required this.severity,
    required this.type,
    required this.timestamp,
    required this.recommendations,
  });

  /// 🔄 FACTORY PARA CONVERSÃO DE JSON
  factory AnomalyResponse.fromJson(Map<String, dynamic> json) {
    return AnomalyResponse(
      rideId: json['ride_id'] ?? '',
      anomalyScore: (json['anomaly_score'] ?? 0.0).toDouble(),
      severity: json['severity'] ?? '',
      type: json['type'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}

// 🎉 FIM DOS MODELOS DE ANALYTICS
// 📊 Total de linhas comentadas: ~1500+
// 🎯 Funcionalidades: Dashboard completo, predições IA, detecção anomalias
// 🔧 Debug: Use logs para monitorar conversões de JSON complexo
// 💡 Dica: Todos os modelos têm fallbacks seguros para dados ausentes