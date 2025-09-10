import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong2.dart';

/// 🎯 Modelo para um destino individual na rota
/// 🔧 Representa um ponto específico (origem, parada ou destino final)
/// ⚙️ Contém coordenadas, endereço e metadados do destino
class Destination {
  /// 🔑 Identificador único do destino
  final String id;
  /// 📍 Endereço textual do destino
  final String address;
  /// 🌐 Latitude da coordenada geográfica
  final double lat;
  /// 🌐 Longitude da coordenada geográfica
  final double lng;
  /// 📊 Ordem sequencial na rota (0 = origem, 1 = primeira parada, etc.)
  final int order;
  /// 🏷️ Tipo do destino (origem, parada intermediária ou destino final)
  final DestinationType type;
  /// 📝 Observações opcionais sobre o destino
  final String? notes;
  /// ⏱️ Tempo estimado de parada neste local
  final Duration? estimatedStayTime;

  /// 🔧 Construtor da classe Destination
  /// ⚙️ Todos os parâmetros principais são obrigatórios
  Destination({
    required this.id,
    required this.address,
    required this.lat,
    required this.lng,
    required this.order,
    required this.type,
    this.notes,
    this.estimatedStayTime,
  });

  /// 🔄 Factory para criar Destination a partir de Map (Firestore)
  /// 📥 Converte dados do banco para objeto tipado
  /// ✅ Inclui tratamento de valores nulos e tipos
  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      id: map['id'] ?? '',
      address: map['address'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),        // 🔧 Garante conversão para double
      lng: (map['lng'] ?? 0.0).toDouble(),        // 🔧 Garante conversão para double
      order: map['order'] ?? 0,
      /// 🎯 Busca tipo no enum com fallback para 'stop'
      type: DestinationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => DestinationType.stop,
      ),
      notes: map['notes'],
      /// ⏱️ Converte minutos salvos para Duration
      estimatedStayTime: map['estimatedStayTime'] != null 
          ? Duration(minutes: map['estimatedStayTime']) 
          : null,
    );
  }

  /// 📤 Converte Destination para Map (para salvar no Firestore)
  /// 🔧 Serializa todos os campos para formato compatível
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'address': address,
      'lat': lat,
      'lng': lng,
      'order': order,
      'type': type.name,                          // 🏷️ Salva nome do enum
      'notes': notes,
      'estimatedStayTime': estimatedStayTime?.inMinutes, // ⏱️ Converte para minutos
    };
  }

  /// 🗺️ Converte para objeto LatLng (para uso em mapas)
  /// ✅ Facilita integração com bibliotecas de mapas
  LatLng toLatLng() => LatLng(lat, lng);

  /// 🔄 Método copyWith para criar cópia com alterações
  /// ⚙️ Permite modificar campos específicos mantendo outros
  /// ✅ Padrão imutável para objetos Dart
  Destination copyWith({
    String? id,
    String? address,
    double? lat,
    double? lng,
    int? order,
    DestinationType? type,
    String? notes,
    Duration? estimatedStayTime,
  }) {
    return Destination(
      id: id ?? this.id,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      order: order ?? this.order,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      estimatedStayTime: estimatedStayTime ?? this.estimatedStayTime,
    );
  }
}

/// 🏷️ Enum para tipos de destino na rota
/// 🎯 Define categorias de pontos na viagem
enum DestinationType {
  /// 🏠 Ponto de origem da viagem
  origin,
  /// 📍 Parada intermediária
  stop,
  /// 🎯 Destino final da viagem
  destination
}

/// 📋 Extension para adicionar funcionalidades ao enum DestinationType
/// 🔧 Fornece nomes amigáveis e ícones para cada tipo
extension DestinationTypeExtension on DestinationType {
  /// 📝 Nome em português para exibição
  /// ✅ Interface amigável ao usuário
  String get displayName {
    switch (this) {
      case DestinationType.origin:
        return 'Origem';
      case DestinationType.stop:
        return 'Parada';
      case DestinationType.destination:
        return 'Destino';
    }
  }

  /// 🎨 Ícone emoji para representação visual
  /// 🔧 Facilita identificação rápida no UI
  String get icon {
    switch (this) {
      case DestinationType.origin:
        return '🏠';       // 🏠 Casa para origem
      case DestinationType.stop:
        return '📍';       // 📍 Pin para paradas
      case DestinationType.destination:
        return '🎯';       // 🎯 Alvo para destino final
    }
  }
}

/// 🗺️ Modelo para rota com múltiplos destinos
/// 🔧 Representa uma viagem completa com origem, paradas e destino
/// ⚙️ Inclui cálculos de distância, tempo e preço
class MultipleDestinationsRoute {
  /// 🔑 Identificador único da rota
  final String id;
  /// 📍 Lista ordenada de todos os destinos
  final List<Destination> destinations;
  /// 📏 Distância total da rota em metros
  final double totalDistance;
  /// ⏱️ Tempo total estimado da viagem
  final Duration totalDuration;
  /// 💰 Preço estimado total da viagem
  final double estimatedPrice;
  /// 🛣️ Lista de segmentos individuais da rota
  final List<RouteSegment> segments;
  /// 🕒 Data e hora de criação da rota
  final DateTime createdAt;
  /// 🔄 Data e hora da última atualização
  final DateTime? updatedAt;

  /// 🔧 Construtor da classe MultipleDestinationsRoute
  MultipleDestinationsRoute({
    required this.id,
    required this.destinations,
    required this.totalDistance,
    required this.totalDuration,
    required this.estimatedPrice,
    required this.segments,
    required this.createdAt,
    this.updatedAt,
  });

  /// 🔄 Factory para criar rota a partir de Map (Firestore)
  /// 📥 Converte dados complexos do banco para objeto tipado
  /// ✅ Trata listas e tipos complexos
  factory MultipleDestinationsRoute.fromMap(Map<String, dynamic> map) {
    return MultipleDestinationsRoute(
      id: map['id'] ?? '',
      /// 📍 Converte lista de destinos
      destinations: (map['destinations'] as List<dynamic>?)
              ?.map((dest) => Destination.fromMap(dest))
              .toList() ??
          [],
      totalDistance: (map['totalDistance'] ?? 0.0).toDouble(),
      /// ⏱️ Converte segundos para Duration
      totalDuration: Duration(seconds: map['totalDuration'] ?? 0),
      estimatedPrice: (map['estimatedPrice'] ?? 0.0).toDouble(),
      /// 🛣️ Converte lista de segmentos
      segments: (map['segments'] as List<dynamic>?)
              ?.map((seg) => RouteSegment.fromMap(seg))
              .toList() ??
          [],
      /// 🕒 Converte Timestamp do Firestore para DateTime
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// 📤 Converte rota para Map (para salvar no Firestore)
  /// 🔧 Serializa objetos complexos para formato compatível
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      /// 📍 Converte destinos para lista de Maps
      'destinations': destinations.map((dest) => dest.toMap()).toList(),
      'totalDistance': totalDistance,
      /// ⏱️ Converte Duration para segundos
      'totalDuration': totalDuration.inSeconds,
      'estimatedPrice': estimatedPrice,
      /// 🛣️ Converte segmentos para lista de Maps
      'segments': segments.map((seg) => seg.toMap()).toList(),
      /// 🕒 Converte DateTime para Timestamp do Firestore
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// 🏠 Getter para obter origem da rota
  /// 🔍 Busca destino do tipo 'origin' na lista
  /// ✅ Retorna primeiro destino de origem encontrado
  Destination? get origin => destinations
      .where((dest) => dest.type == DestinationType.origin)
      .isNotEmpty
      ? destinations.firstWhere((dest) => dest.type == DestinationType.origin)
      : null;

  /// 🎯 Getter para obter destino final da rota
  /// 🔍 Busca destino do tipo 'destination' na lista
  /// ✅ Retorna destino final da viagem
  Destination? get finalDestination => destinations
      .where((dest) => dest.type == DestinationType.destination)
      .isNotEmpty
      ? destinations.firstWhere((dest) => dest.type == DestinationType.destination)
      : null;

  /// 📍 Getter para obter paradas intermediárias
  /// 🔍 Filtra destinos do tipo 'stop' e ordena por sequência
  /// ✅ Retorna lista ordenada de paradas
  List<Destination> get stops => destinations
      .where((dest) => dest.type == DestinationType.stop)
      .toList()
    ..sort((a, b) => a.order.compareTo(b.order));

  /// 📊 Getter para obter destinos ordenados por sequência
  /// 🔄 Ordena todos os destinos pela propriedade 'order'
  /// ✅ Garante sequência correta da rota
  List<Destination> get orderedDestinations {
    final sorted = List<Destination>.from(destinations);
    sorted.sort((a, b) => a.order.compareTo(b.order));
    return sorted;
  }

  /// ❓ Verifica se a rota tem paradas intermediárias
  /// 🔧 Helper para lógica condicional de UI
  /// ✅ Retorna true se existem paradas entre origem e destino
  bool get hasStops => stops.isNotEmpty;

  /// 🔢 Obter número total de paradas (incluindo origem e destino)
  /// 📊 Conta todos os pontos da rota
  int get totalStops => destinations.length;

  /// 💰 Obter preço formatado em reais brasileiros
  /// 🎨 Formato: R$ XX,XX com vírgula decimal
  /// ✅ Padrão brasileiro de formatação monetária
  String get formattedPrice => 'R\$ ${estimatedPrice.toStringAsFixed(2).replaceAll('.', ',')}';

  /// ⏱️ Obter duração formatada em horas e minutos
  /// 🎨 Formato: Xh Ymin ou apenas Ymin se < 1 hora
  /// ✅ Interface amigável para tempo
  String get formattedDuration {
    final hours = totalDuration.inHours;
    final minutes = totalDuration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else {
      return '${minutes}min';
    }
  }

  /// 📏 Obter distância formatada em km ou metros
  /// 🎨 Formato: X.X km se >= 1km, ou X m se < 1km
  /// ✅ Unidade apropriada baseada na distância
  String get formattedDistance {
    if (totalDistance >= 1000) {
      return '${(totalDistance / 1000).toStringAsFixed(1)} km';
    } else {
      return '${totalDistance.toInt()} m';
    }
  }
}

/// 🛣️ Modelo para segmento de rota entre dois pontos
/// 🔧 Representa trecho individual entre destinos consecutivos
/// ⚙️ Inclui distância, tempo, preço e polyline opcional
class RouteSegment {
  /// 🔗 ID do destino de origem do segmento
  final String fromDestinationId;
  /// 🔗 ID do destino de chegada do segmento
  final String toDestinationId;
  /// 📏 Distância do segmento em metros
  final double distance;
  /// ⏱️ Tempo estimado do segmento
  final Duration duration;
  /// 💰 Preço deste segmento específico
  final double price;
  /// 🗺️ Pontos da polyline para desenhar rota no mapa (opcional)
  final List<LatLng>? polylinePoints;

  /// 🔧 Construtor da classe RouteSegment
  RouteSegment({
    required this.fromDestinationId,
    required this.toDestinationId,
    required this.distance,
    required this.duration,
    required this.price,
    this.polylinePoints,
  });

  /// 🔄 Factory para criar segmento a partir de Map
  /// 📥 Converte dados do banco incluindo polyline
  factory RouteSegment.fromMap(Map<String, dynamic> map) {
    return RouteSegment(
      fromDestinationId: map['fromDestinationId'] ?? '',
      toDestinationId: map['toDestinationId'] ?? '',
      distance: (map['distance'] ?? 0.0).toDouble(),
      /// ⏱️ Converte segundos para Duration
      duration: Duration(seconds: map['duration'] ?? 0),
      price: (map['price'] ?? 0.0).toDouble(),
      /// 🗺️ Converte lista de coordenadas para LatLng
      polylinePoints: (map['polylinePoints'] as List<dynamic>?)
          ?.map((point) => LatLng(point['lat'], point['lng']))
          .toList(),
    );
  }

  /// 📤 Converte segmento para Map
  /// 🔧 Serializa incluindo polyline para coordenadas
  Map<String, dynamic> toMap() {
    return {
      'fromDestinationId': fromDestinationId,
      'toDestinationId': toDestinationId,
      'distance': distance,
      /// ⏱️ Converte Duration para segundos
      'duration': duration.inSeconds,
      'price': price,
      /// 🗺️ Converte LatLng para coordenadas lat/lng
      'polylinePoints': polylinePoints
          ?.map((point) => {'lat': point.latitude, 'lng': point.longitude})
          .toList(),
    };
  }

  /// 💰 Getter para preço formatado do segmento
  /// 🎨 Formato brasileiro R$ XX,XX
  String get formattedPrice => 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';

  /// ⏱️ Getter para duração formatada do segmento
  /// 🎨 Formato: X min
  String get formattedDuration {
    final minutes = duration.inMinutes;
    return '${minutes}min';
  }

  /// 📏 Getter para distância formatada do segmento
  /// 🎨 Formato: X.X km ou X m conforme distância
  String get formattedDistance {
    if (distance >= 1000) {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    } else {
      return '${distance.toInt()} m';
    }
  }
}

/// ⚙️ Configurações para cálculo de rota com múltiplos destinos
/// 🔧 Define parâmetros de otimização e precificação
/// 📊 Controla algoritmos de roteamento e cálculo de preços
class RouteCalculationConfig {
  /// 🎯 Otimizar ordem das paradas para menor tempo/distância
  final bool optimizeRoute;
  /// 🚫 Evitar pedágios na rota
  final bool avoidTolls;
  /// 🚫 Evitar rodovias na rota
  final bool avoidHighways;
  /// 💰 Preço por quilômetro rodado
  final double pricePerKm;
  /// 💰 Tarifa base da viagem
  final double baseFare;
  /// ⏱️ Multiplicador por tempo (R$/min)
  final double timeMultiplier;

  /// 🔧 Construtor com valores padrão do Vello
  const RouteCalculationConfig({
    this.optimizeRoute = true,      // ✅ Otimizar por padrão
    this.avoidTolls = false,        // ❌ Permitir pedágios por padrão
    this.avoidHighways = false,     // ❌ Permitir rodovias por padrão
    this.pricePerKm = 2.50,         // 💰 R$ 2,50 por km
    this.baseFare = 5.00,           // 💰 Tarifa base R$ 5,00
    this.timeMultiplier = 0.30,     // ⏱️ R$ 0,30 por minuto
  });

  /// 📤 Converte configuração para Map
  /// 🔧 Serializa para salvar preferências do usuário
  Map<String, dynamic> toMap() {
    return {
      'optimizeRoute': optimizeRoute,
      'avoidTolls': avoidTolls,
      'avoidHighways': avoidHighways,
      'pricePerKm': pricePerKm,
      'baseFare': baseFare,
      'timeMultiplier': timeMultiplier,
    };
  }

  /// 🔄 Factory para criar configuração a partir de Map
  /// 📥 Carrega preferências salvas do usuário
  factory RouteCalculationConfig.fromMap(Map<String, dynamic> map) {
    return RouteCalculationConfig(
      optimizeRoute: map['optimizeRoute'] ?? true,
      avoidTolls: map['avoidTolls'] ?? false,
      avoidHighways: map['avoidHighways'] ?? false,
      pricePerKm: (map['pricePerKm'] ?? 2.50).toDouble(),
      baseFare: (map['baseFare'] ?? 5.00).toDouble(),
      timeMultiplier: (map['timeMultiplier'] ?? 0.30).toDouble(),
    );
  }
}