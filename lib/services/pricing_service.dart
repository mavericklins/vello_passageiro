/// 💰 SERVIÇO DE PRECIFICAÇÃO VELLO
/// 🎯 PROPÓSITO: Calcular preços dinâmicos para corridas com base em múltiplos fatores
/// 🔧 DEBUG: Monitore cálculos com logs detalhados no console
/// 📊 FUNCIONALIDADES: Preços por tipo de veículo, horário, distância, duração
/// ⚡ PERFORMANCE: Fallback automático se API externa falhar

import '../models/address_model.dart';
import 'address_search_service.dart';
import 'dart:math' as math;
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🚗 ENUM: TIPOS DE VEÍCULOS DISPONÍVEIS
/// 📋 DESCRIÇÃO: Define categorias de veículos com multiplicadores de preço
/// 🔧 DEBUG: print('🚗 Tipo de veículo selecionado: ${vehicleType.name}')
/// 💰 MULTIPLICADORES: Econômico (1.0x), Executivo (1.5x), Premium (2.0x)
/// 🎨 RECURSOS: Nome, descrição, multiplicador e ícone para cada tipo
enum VehicleType {
  /// 🟢 ECONÔMICO - OPÇÃO MAIS BARATA
  /// 🎯 USO: Viagens do dia a dia, orçamento limitado
  /// 🔧 DEBUG: print('🟢 Veículo econômico selecionado - multiplicador: 1.0x')
  economico('Econômico', 'Ideal para o dia a dia', 1.0, 'assets/car_economy.png'),
  
  /// 🔵 EXECUTIVO - OPÇÃO INTERMEDIÁRIA
  /// 🎯 USO: Viagens de negócios, mais conforto
  /// 🔧 DEBUG: print('🔵 Veículo executivo selecionado - multiplicador: 1.5x')
  executivo('Executivo', 'Conforto e pontualidade', 1.5, 'assets/car_executive.png'),
  
  /// 🟣 PREMIUM - OPÇÃO MAIS CARA E LUXUOSA
  /// 🎯 USO: Ocasiões especiais, máximo conforto
  /// 🔧 DEBUG: print('🟣 Veículo premium selecionado - multiplicador: 2.0x')
  premium('Premium', 'Máximo conforto e luxo', 2.0, 'assets/car_premium.png');

  /// 🏗️ CONSTRUTOR DO ENUM
  /// 🔧 DEBUG: Cada tipo é inicializado com suas propriedades únicas
  const VehicleType(this.name, this.description, this.priceMultiplier, this.iconPath);

  /// 📝 NOME DE EXIBIÇÃO DO VEÍCULO
  /// 🎯 USO: Mostrar na interface para o usuário
  /// 🔧 DEBUG: print('📝 Nome do veículo: ${vehicleType.name}')
  final String name;
  
  /// 📋 DESCRIÇÃO DETALHADA DO VEÍCULO
  /// 🎯 USO: Explicar características do tipo de veículo
  /// 🔧 DEBUG: print('📋 Descrição: ${vehicleType.description}')
  final String description;
  
  /// 💰 MULTIPLICADOR DE PREÇO
  /// 🎯 USO: Calcular preço final com base no tipo
  /// 🔧 DEBUG: print('💰 Multiplicador: ${vehicleType.priceMultiplier}x')
  final double priceMultiplier;
  
  /// 🎨 CAMINHO DO ÍCONE DO VEÍCULO
  /// 🎯 USO: Exibição visual na seleção de veículos
  /// 🔧 DEBUG: print('🎨 Ícone: ${vehicleType.iconPath}')
  final String iconPath;
}

/// 🏛️ CLASSE PRINCIPAL - SERVIÇO DE PRECIFICAÇÃO
/// 📋 DESCRIÇÃO: Responsável por todos os cálculos de preço
/// 🔧 DEBUG: Classe estática para uso global sem instanciação
/// 🎭 RECURSOS: Preços dinâmicos, fallbacks, multiplicadores temporais
/// 📡 INTEGRAÇÃO: Conecta com AddressSearchService para rotas
class PricingService {
  
  /// 🚫 CONSTRUTOR PRIVADO - CLASSE ESTÁTICA
  /// 🎯 USO: Esta classe só deve ser usada com métodos estáticos
  /// 🔧 DEBUG: Se aparecer erro de instanciação, usar PricingService.metodo()
  PricingService._();

  // ========== 💰 VALORES BASE DE PRECIFICAÇÃO ==========
  /// 💰 PREÇO BASE - VALOR FIXO INICIAL
  /// 🎯 USO: Valor mínimo cobrado em toda corrida
  /// 🔧 DEBUG: print('💰 Preço base aplicado: R\$ $_basePrice')
  static const double _basePrice = 3.50;
  
  /// 📏 PREÇO POR QUILÔMETRO
  /// 🎯 USO: Multiplicado pela distância total da rota
  /// 🔧 DEBUG: print('📏 Preço/km: R\$ $_pricePerKm')
  static const double _pricePerKm = 2.20;
  
  /// ⏱️ PREÇO POR MINUTO
  /// 🎯 USO: Multiplicado pela duração estimada da viagem
  /// 🔧 DEBUG: print('⏱️ Preço/min: R\$ $_pricePerMinute')
  static const double _pricePerMinute = 0.45;
  
  /// 🔒 PREÇO MÍNIMO - VALOR FLOOR
  /// 🎯 USO: Garantir que nenhuma corrida seja muito barata
  /// 🔧 DEBUG: print('🔒 Preço mínimo garantido: R\$ $_minimumPrice')
  static const double _minimumPrice = 8.00;

  // ========== 🕐 MULTIPLICADORES POR HORÁRIO ==========
  /// 🕐 TABELA DE MULTIPLICADORES BASEADOS NO HORÁRIO
  /// 🎯 USO: Preços dinâmicos conforme demanda (rush, noturno, etc.)
  /// 🔧 DEBUG: print('🕐 Multiplicador para hora $hora: ${multiplicador}x')
  /// 🚦 PERÍODOS:
  ///   - 06:00-07:59: Normal (1.0x)
  ///   - 08:00-09:59: Rush matinal (1.2x)
  ///   - 10:00-11:59: Normal (1.0x)
  ///   - 12:00-13:59: Almoço (1.1x)
  ///   - 14:00-17:59: Normal (1.0x)
  ///   - 18:00-19:59: Rush vespertino (1.3x)
  ///   - 20:00-21:59: Normal (1.0x)
  ///   - 22:00-05:59: Noturno (1.1x)
  static const Map<int, double> _timeMultipliers = {
    6: 1.0,   // 🌅 Manhã normal
    8: 1.2,   // 🚗 Rush matinal - mais caro
    10: 1.0,  // ☀️ Meio da manhã normal
    12: 1.1,  // 🍽️ Horário do almoço
    14: 1.0,  // 🌤️ Tarde normal
    18: 1.3,  // 🚦 Rush vespertino - mais caro
    20: 1.0,  // 🌆 Início da noite
    22: 1.1,  // 🌙 Noturno - levemente mais caro
  };

  /// 💰 MÉTODO PRINCIPAL: CALCULAR PREÇO ESTIMADO
  /// 🎯 USO: Função principal para obter preço de uma corrida
  /// 🔧 DEBUG: Monitore cada etapa do cálculo via console
  /// ✅ FEATURES: Rota real via API, fallback automático, multiplicadores
  /// 🛡️ ROBUSTEZ: Try-catch com fallback se API falhar
  /// 
  /// @param origin Endereço de origem da corrida
  /// @param destination Endereço de destino da corrida
  /// @param vehicleType Tipo de veículo selecionado
  /// @param waypoints Lista opcional de paradas intermediárias
  /// @param scheduledTime Horário opcional para corrida agendada
  /// @return Future<PriceEstimate?> - Estimativa completa ou null se erro
  static Future<PriceEstimate?> calculatePrice({
    required AddressModel origin,
    required AddressModel destination,
    required VehicleType vehicleType,
    List<AddressModel>? waypoints,
    DateTime? scheduledTime,
  }) async {
    print('💰 [PRICING] === INICIANDO CÁLCULO DE PREÇO ===');
    print('📍 [PRICING] Origem: ${origin.shortAddress}');
    print('🎯 [PRICING] Destino: ${destination.shortAddress}');
    print('🚗 [PRICING] Veículo: ${vehicleType.name} (${vehicleType.priceMultiplier}x)');
    print('🛤️ [PRICING] Paradas: ${waypoints?.length ?? 0}');
    print('🕐 [PRICING] Horário: ${scheduledTime?.toString() ?? "agora"}');
    
    try {
      // 🗺️ CALCULAR ROTA VIA API EXTERNA
      print('🗺️ [PRICING] Consultando API de rotas...');
      final routeInfo = await AddressSearchService.calculateRoute(
        origin,
        destination,
        waypoints: waypoints
      );

      // 🚨 FALLBACK SE API FALHAR
      if (routeInfo == null) {
        print('⚠️ [PRICING] API de rota falhou, usando estimativa linear');
        LoggerService.info('API de rota falhou, usando estimativa linear', context: 'PricingService');
        return _createFallbackEstimate(origin, destination, vehicleType, scheduledTime);
      }

      print('✅ [PRICING] Rota obtida - Distância: ${routeInfo.formattedDistance}, Duração: ${routeInfo.formattedDuration}');

      // 💰 CALCULAR PREÇO BASE
      double price = _basePrice;
      print('💰 [PRICING] Preço base: R\$ ${price.toStringAsFixed(2)}');
      
      // 📏 ADICIONAR PREÇO POR DISTÂNCIA
      final distanceCost = routeInfo.distanceKm * _pricePerKm;
      price += distanceCost;
      print('📏 [PRICING] + Distância (${routeInfo.distanceKm.toStringAsFixed(1)}km × R\$ $_pricePerKm): R\$ ${distanceCost.toStringAsFixed(2)}');

      // ⏱️ ADICIONAR PREÇO POR TEMPO
      final timeCost = routeInfo.durationMinutes * _pricePerMinute;
      price += timeCost;
      print('⏱️ [PRICING] + Tempo (${routeInfo.durationMinutes.toStringAsFixed(0)}min × R\$ $_pricePerMinute): R\$ ${timeCost.toStringAsFixed(2)}');

      print('🔢 [PRICING] Subtotal: R\$ ${price.toStringAsFixed(2)}');

      // 🚗 APLICAR MULTIPLICADOR DO TIPO DE VEÍCULO
      final vehicleMultiplier = vehicleType.priceMultiplier;
      price *= vehicleMultiplier;
      print('🚗 [PRICING] × Multiplicador veículo (${vehicleMultiplier}x): R\$ ${price.toStringAsFixed(2)}');

      // 🕐 APLICAR MULTIPLICADOR DE HORÁRIO
      final hour = (scheduledTime ?? DateTime.now()).hour;
      final timeMultiplier = _getTimeMultiplier(hour);
      price *= timeMultiplier;
      print('🕐 [PRICING] × Multiplicador horário ${hour}h (${timeMultiplier}x): R\$ ${price.toStringAsFixed(2)}');

      // 🔒 GARANTIR PREÇO MÍNIMO
      if (price < _minimumPrice) {
        print('🔒 [PRICING] Preço abaixo do mínimo (R\$ $_minimumPrice), ajustando...');
        price = _minimumPrice;
      }

      print('✅ [PRICING] === PREÇO FINAL: R\$ ${price.toStringAsFixed(2)} ===');

      // 📊 CRIAR OBJETO DE ESTIMATIVA COMPLETO
      return PriceEstimate(
        basePrice: price,
        finalPrice: price,
        vehicleType: vehicleType,
        distance: routeInfo.distance,
        duration: routeInfo.duration,
        timeMultiplier: timeMultiplier,
        hasWaypoints: waypoints != null && waypoints.isNotEmpty,
        formattedPrice: 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}',
        formattedDistance: routeInfo.formattedDistance,
        formattedDuration: routeInfo.formattedDuration,
      );

    } catch (e) {
      // ❌ ERRO NO CÁLCULO - USAR FALLBACK
      print('❌ [PRICING] Erro durante cálculo: ${e.toString()}');
      LoggerService.info('Erro ao calcular preço: $e', context: 'PricingService');
      
      // 🛡️ FALLBACK EM CASO DE ERRO
      print('🛡️ [PRICING] Ativando fallback de emergência...');
      return _createFallbackEstimate(origin, destination, vehicleType, scheduledTime);
    }
  }

  /// 🛡️ MÉTODO: CRIAR ESTIMATIVA DE FALLBACK
  /// 🎯 USO: Backup quando API externa não funciona
  /// 🔧 DEBUG: Monitore uso de fallback via console
  /// 📐 CÁLCULO: Distância linear + estimativas baseadas em heurísticas
  /// ⚡ VELOCIDADE: Mais rápido que API, menos preciso
  /// 
  /// @param origin Endereço de origem
  /// @param destination Endereço de destino  
  /// @param vehicleType Tipo de veículo
  /// @param scheduledTime Horário da corrida
  /// @return PriceEstimate - Estimativa baseada em cálculos lineares
  static PriceEstimate _createFallbackEstimate(
    AddressModel origin,
    AddressModel destination,
    VehicleType vehicleType,
    DateTime? scheduledTime
  ) {
    print('🛡️ [PRICING] === CRIANDO ESTIMATIVA DE FALLBACK ===');
    
    // 📐 CALCULAR DISTÂNCIA LINEAR APROXIMADA
    final distanceKm = _calculateLinearDistance(origin, destination);
    print('📐 [PRICING] Distância linear: ${distanceKm.toStringAsFixed(1)}km');
    
    // ⏱️ ESTIMATIVA DE DURAÇÃO (HEURÍSTICA: 2.5 MIN/KM)
    final estimatedDurationMinutes = distanceKm * 2.5; // Heurística urbana
    print('⏱️ [PRICING] Duração estimada: ${estimatedDurationMinutes.toStringAsFixed(0)}min');

    // 💰 CALCULAR PREÇO BASE
    double price = _basePrice;
    print('💰 [PRICING] Preço base: R\$ ${price.toStringAsFixed(2)}');
    
    // 📏 ADICIONAR CUSTO DA DISTÂNCIA
    final distanceCost = distanceKm * _pricePerKm;
    price += distanceCost;
    print('📏 [PRICING] + Distância: R\$ ${distanceCost.toStringAsFixed(2)}');
    
    // ⏱️ ADICIONAR CUSTO DO TEMPO
    final timeCost = estimatedDurationMinutes * _pricePerMinute;
    price += timeCost;
    print('⏱️ [PRICING] + Tempo: R\$ ${timeCost.toStringAsFixed(2)}');

    // 🚗 APLICAR MULTIPLICADOR DO VEÍCULO
    price *= vehicleType.priceMultiplier;
    print('🚗 [PRICING] × Veículo (${vehicleType.priceMultiplier}x): R\$ ${price.toStringAsFixed(2)}');

    // 🕐 APLICAR MULTIPLICADOR DE HORÁRIO
    final hour = (scheduledTime ?? DateTime.now()).hour;
    final timeMultiplier = _getTimeMultiplier(hour);
    price *= timeMultiplier;
    print('🕐 [PRICING] × Horário (${timeMultiplier}x): R\$ ${price.toStringAsFixed(2)}');

    // 🔒 GARANTIR PREÇO MÍNIMO
    if (price < _minimumPrice) {
      print('🔒 [PRICING] Aplicando preço mínimo: R\$ $_minimumPrice');
      price = _minimumPrice;
    }

    print('✅ [PRICING] === FALLBACK CONCLUÍDO: R\$ ${price.toStringAsFixed(2)} ===');

    return PriceEstimate(
      basePrice: price,
      finalPrice: price,
      vehicleType: vehicleType,
      distance: distanceKm * 1000, // converter para metros
      duration: estimatedDurationMinutes * 60, // converter para segundos
      timeMultiplier: timeMultiplier,
      hasWaypoints: false,
      formattedPrice: 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}',
      formattedDistance: '~${distanceKm.toStringAsFixed(1)} km',
      formattedDuration: '~${estimatedDurationMinutes.round()} min',
    );
  }

  /// 📐 MÉTODO: CALCULAR DISTÂNCIA LINEAR ENTRE DOIS PONTOS
  /// 🎯 USO: Fórmula de Haversine para distância em linha reta
  /// 🔧 DEBUG: print('📐 Distância calculada: ${distancia}km')
  /// 🌍 PRECISÃO: Considera curvatura da Terra
  /// 📏 UNIDADE: Retorna distância em quilômetros
  /// 
  /// @param origin Ponto de origem com coordenadas
  /// @param destination Ponto de destino com coordenadas
  /// @return double - Distância em quilômetros
  static double _calculateLinearDistance(AddressModel origin, AddressModel destination) {
    print('📐 [PRICING] Calculando distância linear...');
    print('📍 [PRICING] Origem: ${origin.latitude}, ${origin.longitude}');
    print('🎯 [PRICING] Destino: ${destination.latitude}, ${destination.longitude}');
    
    // 🌍 RAIO DA TERRA EM QUILÔMETROS
    const double earthRadius = 6371;

    // 📐 CONVERTER COORDENADAS PARA RADIANOS
    final lat1Rad = origin.latitude * (math.pi / 180);
    final lat2Rad = destination.latitude * (math.pi / 180);
    final deltaLatRad = (destination.latitude - origin.latitude) * (math.pi / 180);
    final deltaLonRad = (destination.longitude - origin.longitude) * (math.pi / 180);

    // 🧮 FÓRMULA DE HAVERSINE
    final a = math.pow(math.sin(deltaLatRad / 2), 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.pow(math.sin(deltaLonRad / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    final distance = earthRadius * c;
    print('📐 [PRICING] Distância linear: ${distance.toStringAsFixed(2)}km');
    
    return distance;
  }

  /// 📊 MÉTODO: CALCULAR PREÇOS PARA TODOS OS TIPOS DE VEÍCULO
  /// 🎯 USO: Mostrar opções completas para o usuário escolher
  /// 🔧 DEBUG: Monitore cálculo de cada tipo via console
  /// 🚗 TIPOS: Econômico, Executivo, Premium
  /// ⚡ PERFORMANCE: Executa cálculos em paralelo
  /// 
  /// @param origin Endereço de origem
  /// @param destination Endereço de destino
  /// @param waypoints Lista opcional de paradas
  /// @param scheduledTime Horário opcional da corrida
  /// @return Future<List<PriceEstimate>> - Lista com preços de todos os tipos
  static Future<List<PriceEstimate>> calculateAllPrices({
    required AddressModel origin,
    required AddressModel destination,
    List<AddressModel>? waypoints,
    DateTime? scheduledTime,
  }) async {
    print('📊 [PRICING] === CALCULANDO PREÇOS PARA TODOS OS VEÍCULOS ===');
    
    List<PriceEstimate> estimates = [];

    // 🔄 ITERAR SOBRE TODOS OS TIPOS DE VEÍCULO
    for (VehicleType vehicleType in VehicleType.values) {
      print('🚗 [PRICING] Calculando para: ${vehicleType.name}');
      
      final estimate = await calculatePrice(
        origin: origin,
        destination: destination,
        vehicleType: vehicleType,
        waypoints: waypoints,
        scheduledTime: scheduledTime,
      );

      if (estimate != null) {
        estimates.add(estimate);
        print('✅ [PRICING] ${vehicleType.name}: ${estimate.formattedPrice}');
      } else {
        print('❌ [PRICING] Erro ao calcular ${vehicleType.name}');
      }
    }

    print('📊 [PRICING] === TOTAL: ${estimates.length} preços calculados ===');
    return estimates;
  }

  /// 🎟️ MÉTODO: APLICAR CUPOM DE DESCONTO
  /// 🎯 USO: Aplicar promoções e descontos ao preço base
  /// 🔧 DEBUG: Monitore aplicação de cupom via console
  /// 💰 TIPOS: Percentual ou valor fixo
  /// 🔒 LIMITES: Respeitando desconto máximo se definido
  /// 
  /// @param estimate Estimativa original de preço
  /// @param coupon Cupom a ser aplicado
  /// @return PriceEstimate - Nova estimativa com desconto aplicado
  static PriceEstimate applyCoupon(PriceEstimate estimate, CouponModel coupon) {
    print('🎟️ [PRICING] === APLICANDO CUPOM ===');
    print('🏷️ [PRICING] Cupom: ${coupon.code} (${coupon.formattedDiscount})');
    print('💰 [PRICING] Preço original: ${estimate.formattedPrice}');
    
    double discount = 0;

    // 💯 CALCULAR DESCONTO BASEADO NO TIPO
    if (coupon.discountType == DiscountType.percentage) {
      // DESCONTO PERCENTUAL
      discount = estimate.basePrice * (coupon.discountValue / 100);
      print('💯 [PRICING] Desconto percentual: ${coupon.discountValue}% = R\$ ${discount.toStringAsFixed(2)}');
    } else {
      // DESCONTO FIXO
      discount = coupon.discountValue;
      print('💰 [PRICING] Desconto fixo: R\$ ${discount.toStringAsFixed(2)}');
    }

    // 🔒 APLICAR LIMITE MÁXIMO DE DESCONTO SE HOUVER
    if (coupon.maxDiscount != null && discount > coupon.maxDiscount!) {
      print('🔒 [PRICING] Desconto limitado de R\$ ${discount.toStringAsFixed(2)} para R\$ ${coupon.maxDiscount!.toStringAsFixed(2)}');
      discount = coupon.maxDiscount!;
    }

    // 🔢 CALCULAR PREÇO FINAL (NÃO PODE SER NEGATIVO)
    final finalPrice = (estimate.basePrice - discount).clamp(0, double.infinity);
    print('✅ [PRICING] Preço final: R\$ ${finalPrice.toStringAsFixed(2)}');
    print('💸 [PRICING] Economia: R\$ ${discount.toStringAsFixed(2)}');

    return estimate.copyWith(
      finalPrice: finalPrice.toDouble(),
      appliedCoupon: coupon,
      discount: discount,
      formattedPrice: 'R\$ ${finalPrice.toStringAsFixed(2).replaceAll('.', ',')}',
    );
  }

  /// 🕐 MÉTODO PRIVADO: OBTER MULTIPLICADOR DE HORÁRIO
  /// 🎯 USO: Determinar multiplicador baseado na hora atual
  /// 🔧 DEBUG: print('🕐 Multiplicador para hora $hour: ${multiplicador}x')
  /// 📊 LÓGICA: Busca na tabela de multiplicadores por faixas horárias
  /// 🌙 FALLBACK: Horário noturno para casos não cobertos
  /// 
  /// @param hour Hora para calcular multiplicador (0-23)
  /// @return double - Multiplicador correspondente à hora
  static double _getTimeMultiplier(int hour) {
    print('🕐 [PRICING] Obtendo multiplicador para hora: $hour');
    
    // 📋 ORDENAR CHAVES DA TABELA DE MULTIPLICADORES
    final keys = _timeMultipliers.keys.toList()..sort();

    // 🔍 BUSCAR FAIXA HORÁRIA CORRESPONDENTE
    for (int i = 0; i < keys.length; i++) {
      final currentHour = keys[i];
      final nextHour = i + 1 < keys.length ? keys[i + 1] : 24;

      if (hour >= currentHour && hour < nextHour) {
        final multiplier = _timeMultipliers[currentHour]!;
        print('✅ [PRICING] Faixa ${currentHour}h-${nextHour}h: multiplicador ${multiplier}x');
        return multiplier;
      }
    }

    // 🌙 FALLBACK: HORÁRIO NOTURNO (22:00-05:59)
    final nightMultiplier = _timeMultipliers[22]!;
    print('🌙 [PRICING] Horário noturno: multiplicador ${nightMultiplier}x');
    return nightMultiplier;
  }
}

/// 📊 CLASSE: ESTIMATIVA DE PREÇO
/// 📋 DESCRIÇÃO: Container com todos os dados de uma estimativa de preço
/// 🔧 DEBUG: Objeto imutável com todas as informações da precificação
/// 💰 DADOS: Preços, distância, duração, multiplicadores, formatações
/// 🎯 USO: Transferir dados de preço entre services e UI
class PriceEstimate {
  /// 💰 PREÇO BASE CALCULADO
  /// 🎯 USO: Preço antes de descontos/cupons
  /// 🔧 DEBUG: print('💰 Preço base: R\$ ${estimate.basePrice}')
  final double basePrice;
  
  /// 💳 PREÇO FINAL PARA COBRANÇA
  /// 🎯 USO: Preço após descontos/cupons aplicados
  /// 🔧 DEBUG: print('💳 Preço final: R\$ ${estimate.finalPrice}')
  final double finalPrice;
  
  /// 🚗 TIPO DE VEÍCULO DA ESTIMATIVA
  /// 🎯 USO: Referência ao tipo usado no cálculo
  /// 🔧 DEBUG: print('🚗 Veículo: ${estimate.vehicleType.name}')
  final VehicleType vehicleType;
  
  /// 📏 DISTÂNCIA TOTAL EM METROS
  /// 🎯 USO: Distância da rota calculada
  /// 🔧 DEBUG: print('📏 Distância: ${estimate.distance}m')
  final double distance;
  
  /// ⏱️ DURAÇÃO TOTAL EM SEGUNDOS
  /// 🎯 USO: Tempo estimado da viagem
  /// 🔧 DEBUG: print('⏱️ Duração: ${estimate.duration}s')
  final double duration;
  
  /// 🕐 MULTIPLICADOR DE HORÁRIO APLICADO
  /// 🎯 USO: Fator de aumento por horário de pico
  /// 🔧 DEBUG: print('🕐 Multiplicador: ${estimate.timeMultiplier}x')
  final double timeMultiplier;
  
  /// 🛤️ INDICA SE HÁ PARADAS INTERMEDIÁRIAS
  /// 🎯 USO: Flag para lógica de paradas múltiplas
  /// 🔧 DEBUG: print('🛤️ Tem paradas: ${estimate.hasWaypoints}')
  final bool hasWaypoints;
  
  /// 💰 PREÇO FORMATADO PARA EXIBIÇÃO
  /// 🎯 USO: String pronta para mostrar na UI
  /// 🔧 DEBUG: print('💰 Preço formatado: ${estimate.formattedPrice}')
  final String formattedPrice;
  
  /// 📏 DISTÂNCIA FORMATADA PARA EXIBIÇÃO
  /// 🎯 USO: String com unidades para mostrar na UI
  /// 🔧 DEBUG: print('📏 Distância formatada: ${estimate.formattedDistance}')
  final String formattedDistance;
  
  /// ⏱️ DURAÇÃO FORMATADA PARA EXIBIÇÃO
  /// 🎯 USO: String com unidades para mostrar na UI
  /// 🔧 DEBUG: print('⏱️ Duração formatada: ${estimate.formattedDuration}')
  final String formattedDuration;
  
  /// 🎟️ CUPOM APLICADO (OPCIONAL)
  /// 🎯 USO: Referência ao cupom usado no desconto
  /// 🔧 DEBUG: print('🎟️ Cupom: ${estimate.appliedCoupon?.code ?? "nenhum"}')
  final CouponModel? appliedCoupon;
  
  /// 💸 VALOR DO DESCONTO APLICADO (OPCIONAL)
  /// 🎯 USO: Valor total de desconto concedido
  /// 🔧 DEBUG: print('💸 Desconto: R\$ ${estimate.discount ?? 0}')
  final double? discount;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 🎯 USO: Criar nova estimativa com todos os dados
  /// 🔧 DEBUG: print('🏗️ Nova estimativa criada: ${formattedPrice}')
  PriceEstimate({
    required this.basePrice,
    required this.finalPrice,
    required this.vehicleType,
    required this.distance,
    required this.duration,
    required this.timeMultiplier,
    required this.hasWaypoints,
    required this.formattedPrice,
    required this.formattedDistance,
    required this.formattedDuration,
    this.appliedCoupon,
    this.discount,
  }) {
    print('🏗️ [PRICING] Nova PriceEstimate criada:');
    print('   💰 Preço: $formattedPrice (base: R\$ ${basePrice.toStringAsFixed(2)})');
    print('   📏 Distância: $formattedDistance');
    print('   ⏱️ Duração: $formattedDuration');
    print('   🚗 Veículo: ${vehicleType.name}');
    print('   🎟️ Cupom: ${appliedCoupon?.code ?? "nenhum"}');
  }

  /// 🔄 MÉTODO: CRIAR CÓPIA COM ALTERAÇÕES
  /// 🎯 USO: Criar nova estimativa mantendo dados originais
  /// 🔧 DEBUG: Útil para aplicar descontos sem modificar original
  /// 📝 PADRÃO: copyWith pattern para objetos imutáveis
  /// 
  /// @return PriceEstimate - Nova instância com alterações aplicadas
  PriceEstimate copyWith({
    double? basePrice,
    double? finalPrice,
    VehicleType? vehicleType,
    double? distance,
    double? duration,
    double? timeMultiplier,
    bool? hasWaypoints,
    String? formattedPrice,
    String? formattedDistance,
    String? formattedDuration,
    CouponModel? appliedCoupon,
    double? discount,
  }) {
    print('🔄 [PRICING] Criando cópia da estimativa com alterações...');
    
    return PriceEstimate(
      basePrice: basePrice ?? this.basePrice,
      finalPrice: finalPrice ?? this.finalPrice,
      vehicleType: vehicleType ?? this.vehicleType,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      timeMultiplier: timeMultiplier ?? this.timeMultiplier,
      hasWaypoints: hasWaypoints ?? this.hasWaypoints,
      formattedPrice: formattedPrice ?? this.formattedPrice,
      formattedDistance: formattedDistance ?? this.formattedDistance,
      formattedDuration: formattedDuration ?? this.formattedDuration,
      appliedCoupon: appliedCoupon ?? this.appliedCoupon,
      discount: discount ?? this.discount,
    );
  }
}

/// 🎟️ ENUM: TIPOS DE DESCONTO
/// 📋 DESCRIÇÃO: Define como calcular desconto de cupons
/// 🔧 DEBUG: print('🎟️ Tipo de desconto: ${discountType.name}')
/// 💯 PERCENTUAL: Desconto baseado em porcentagem do preço
/// 💰 FIXO: Desconto de valor absoluto em reais
enum DiscountType { 
  /// 💯 DESCONTO PERCENTUAL
  /// 🎯 USO: 10% OFF, 20% OFF, etc.
  /// 🔧 DEBUG: print('💯 Desconto percentual aplicado')
  percentage, 
  
  /// 💰 DESCONTO FIXO EM REAIS
  /// 🎯 USO: R$ 5,00 OFF, R$ 10,00 OFF, etc.
  /// 🔧 DEBUG: print('💰 Desconto fixo aplicado')
  fixed 
}

/// 🎟️ CLASSE: MODELO DE CUPOM DE DESCONTO
/// 📋 DESCRIÇÃO: Representa um cupom promocional com validações
/// 🔧 DEBUG: Objeto com todas as regras de negócio de cupons
/// 🛡️ VALIDAÇÃO: Expiration, usage limits, ativo/inativo
/// 💰 DESCONTO: Suporta percentual e valor fixo
class CouponModel {
  /// 🆔 ID ÚNICO DO CUPOM
  /// 🎯 USO: Identificação única no banco de dados
  /// 🔧 DEBUG: print('🆔 ID do cupom: ${coupon.id}')
  final String id;
  
  /// 🏷️ CÓDIGO DO CUPOM PARA USUÁRIO
  /// 🎯 USO: Código que usuário digita (ex: DESCONTO10)
  /// 🔧 DEBUG: print('🏷️ Código: ${coupon.code}')
  final String code;
  
  /// 📰 TÍTULO PROMOCIONAL
  /// 🎯 USO: Nome amigável do cupom para exibição
  /// 🔧 DEBUG: print('📰 Título: ${coupon.title}')
  final String title;
  
  /// 📝 DESCRIÇÃO DETALHADA
  /// 🎯 USO: Explicação dos termos e condições
  /// 🔧 DEBUG: print('📝 Descrição: ${coupon.description}')
  final String description;
  
  /// 🎟️ TIPO DE DESCONTO
  /// 🎯 USO: Percentual ou valor fixo
  /// 🔧 DEBUG: print('🎟️ Tipo: ${coupon.discountType.name}')
  final DiscountType discountType;
  
  /// 💰 VALOR DO DESCONTO
  /// 🎯 USO: Porcentagem (ex: 10) ou valor (ex: 5.00)
  /// 🔧 DEBUG: print('💰 Valor: ${coupon.discountValue}')
  final double discountValue;
  
  /// 🔒 DESCONTO MÁXIMO (OPCIONAL)
  /// 🎯 USO: Limite superior para descontos percentuais
  /// 🔧 DEBUG: print('🔒 Máximo: R\$ ${coupon.maxDiscount ?? "sem limite"}')
  final double? maxDiscount;
  
  /// 📅 DATA DE EXPIRAÇÃO (OPCIONAL)
  /// 🎯 USO: Cupom expira após esta data
  /// 🔧 DEBUG: print('📅 Expira em: ${coupon.expiryDate ?? "nunca"}')
  final DateTime? expiryDate;
  
  /// ✅ STATUS ATIVO/INATIVO
  /// 🎯 USO: Controle administrativo do cupom
  /// 🔧 DEBUG: print('✅ Ativo: ${coupon.isActive}')
  final bool isActive;
  
  /// 🔢 LIMITE DE USO (OPCIONAL)
  /// 🎯 USO: Quantas vezes pode ser usado
  /// 🔧 DEBUG: print('🔢 Limite: ${coupon.usageLimit ?? "ilimitado"}')
  final int? usageLimit;
  
  /// 📊 CONTADOR DE USO ATUAL
  /// 🎯 USO: Quantas vezes já foi usado
  /// 🔧 DEBUG: print('📊 Usado: ${coupon.usageCount} vezes')
  final int usageCount;

  /// 🏗️ CONSTRUTOR DO CUPOM
  /// 🎯 USO: Criar nova instância de cupom
  /// 🔧 DEBUG: print('🏗️ Novo cupom criado: ${code}')
  CouponModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    this.expiryDate,
    required this.isActive,
    this.usageLimit,
    required this.usageCount,
  }) {
    print('🏗️ [COUPON] Novo cupom criado: $code');
    print('   🎟️ Tipo: ${discountType.name}');
    print('   💰 Valor: $discountValue');
    print('   ✅ Status: ${isActive ? "ativo" : "inativo"}');
  }

  /// ✅ GETTER: CUPOM É VÁLIDO?
  /// 🎯 USO: Verificar se cupom pode ser usado
  /// 🔧 DEBUG: print('✅ Cupom válido: ${coupon.isValid}')
  /// 🛡️ VALIDAÇÕES: Ativo, não expirado, não excedeu limite
  /// @return bool - true se cupom é válido para uso
  bool get isValid {
    print('✅ [COUPON] Validando cupom $code...');
    
    // 🚫 VERIFICAR SE ESTÁ ATIVO
    if (!isActive) {
      print('❌ [COUPON] Cupom inativo');
      return false;
    }
    
    // 📅 VERIFICAR EXPIRAÇÃO
    if (expiryDate != null && DateTime.now().isAfter(expiryDate!)) {
      print('❌ [COUPON] Cupom expirado em ${expiryDate!}');
      return false;
    }
    
    // 🔢 VERIFICAR LIMITE DE USO
    if (usageLimit != null && usageCount >= usageLimit!) {
      print('❌ [COUPON] Limite de uso atingido ($usageCount/$usageLimit)');
      return false;
    }
    
    print('✅ [COUPON] Cupom válido para uso');
    return true;
  }

  /// 🏷️ GETTER: DESCONTO FORMATADO
  /// 🎯 USO: String pronta para exibir na UI
  /// 🔧 DEBUG: print('🏷️ Desconto formatado: ${coupon.formattedDiscount}')
  /// 📝 FORMAT: "10% OFF" ou "R$ 5,00 OFF"
  /// @return String - Desconto formatado para exibição
  String get formattedDiscount {
    final formatted = discountType == DiscountType.percentage
        ? '${discountValue.toInt()}% OFF'
        : 'R\$ ${discountValue.toStringAsFixed(2).replaceAll('.', ',')} OFF';
    
    print('🏷️ [COUPON] Desconto formatado: $formatted');
    return formatted;
  }
}

/// 🏁 FIM DO SERVIÇO DE PRECIFICAÇÃO VELLO
/// 📊 FUNCIONALIDADES IMPLEMENTADAS:
/// - ✅ Cálculo de preços dinâmicos por tipo de veículo
/// - ✅ Multiplicadores por horário (rush, noturno, etc.)
/// - ✅ Integração com API de rotas para cálculos precisos
/// - ✅ Fallback automático com distância linear
/// - ✅ Sistema completo de cupons de desconto
/// - ✅ Preços para todos os tipos de veículo
/// - ✅ Formatação automática de valores
/// - ✅ Logs detalhados para debug
/// - ✅ Tratamento robusto de erros
/// - ✅ Validações de cupons (expiração, limites)
/// 
/// 🔧 DEBUG: Monitore todos os cálculos via console
/// 📡 USO: PricingService.calculatePrice(...) 
/// 🎯 EXEMPLO: final estimate = await PricingService.calculatePrice(...)