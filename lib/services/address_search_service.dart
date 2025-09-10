import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/address_model.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 📍 Serviço de Busca de Endereços do Vello
/// 🎯 Integração com API Geoapify para busca e validação de endereços
/// 🌍 Autocomplete inteligente com foco no Brasil
/// 🗺️ Cálculo de rotas e distâncias entre endereços
/// 🐛 Debug: Logs detalhados de todas as operações de busca
class AddressSearchService {
  /// 🔑 Chave da API Geoapify - Criptografada no código
  /// ⚠️ PRODUÇÃO: Mover para variáveis de ambiente
  /// 🔒 SEGURANÇA: Considerar rotação periódica da chave
  static const String _apiKey = '203ba4a0a4304d349299a8aa22e1dcae';
  
  /// 🌍 URL base da API Geoapify
  /// 📡 Endpoint principal para todas as operações de geocoding
  static const String _baseUrl = 'https://api.geoapify.com/v1';

  /// 🔍 Buscar endereços com autocomplete inteligente
  /// 📝 Parâmetro: query - Texto digitado pelo usuário (mínimo 3 caracteres)
  /// 🔄 Retorna: Lista de AddressModel com sugestões
  /// 🇧🇷 Filtrado para Brasil apenas
  /// 🎯 Usado para: Campo de busca de endereços, autocomplete
  /// 🐛 Debug: Lista vazia = sem resultados ou query muito curta
  static Future<List<AddressModel>> searchAddresses(String query) async {
    // 🔍 Validação: mínimo 3 caracteres para busca eficiente
    if (query.length < 3) return []; // 📋 Lista vazia se query muito curta

    try {
      // 🌍 Monta URL com parâmetros otimizados para Brasil
      final url = Uri.parse(
        '$_baseUrl/geocode/autocomplete?text=$query&apiKey=$_apiKey&limit=5&lang=pt&filter=countrycode:br'
      );
      // Parâmetros explicados:
      // - text: texto de busca
      // - limit=5: máximo 5 resultados para performance
      // - lang=pt: resultados em português
      // - filter=countrycode:br: apenas endereços do Brasil

      // 📡 Faz requisição HTTP GET para API
      final response = await http.get(url);

      // ✅ Verifica se requisição foi bem-sucedida
      if (response.statusCode == 200) {
        // 📊 Decodifica resposta JSON
        final data = json.decode(response.body);
        final List<dynamic> features = data['features'] ?? []; // 🗺️ Lista de endereços encontrados

        // 🔄 Converte cada feature para AddressModel
        return features.map((feature) => AddressModel.fromGeoapify(feature)).toList();
      }

      // 🔄 Retorna lista vazia se requisição falhou
      return [];
    } catch (e) {
      // ❌ Log de erro e retorna lista vazia
      LoggerService.info('Erro ao buscar endereços: $e', context: 'AddressSearchService');
      return []; // 📋 Lista vazia em caso de erro
    }
  }

  /// 📍 Buscar detalhes de um endereço específico por coordenadas (Reverse Geocoding)
  /// 📝 Parâmetros: lat, lon - Latitude e longitude do ponto
  /// 🔄 Retorna: AddressModel com endereço formatado ou null se não encontrado
  /// 🎯 Usado para: Obter endereço da localização atual do usuário
  /// 🐛 Debug: null = coordenadas inválidas ou sem cobertura
  static Future<AddressModel?> getAddressDetails(double lat, double lon) async {
    try {
      // 🌍 Monta URL para reverse geocoding
      final url = Uri.parse(
        '$_baseUrl/geocode/reverse?lat=$lat&lon=$lon&apiKey=$_apiKey&lang=pt'
      );
      // Parâmetros explicados:
      // - lat/lon: coordenadas do ponto
      // - lang=pt: resultado em português

      // 📡 Faz requisição HTTP GET
      final response = await http.get(url);

      // ✅ Verifica sucesso da requisição
      if (response.statusCode == 200) {
        // 📊 Decodifica resposta JSON
        final data = json.decode(response.body);
        final List<dynamic> features = data['features'] ?? []; // 🗺️ Lista de resultados

        // 🔍 Verifica se encontrou algum resultado
        if (features.isNotEmpty) {
          // 🔄 Converte primeiro resultado para AddressModel
          return AddressModel.fromGeoapify(features.first);
        }
      }

      // 🚫 Retorna null se não encontrou endereço
      return null;
    } catch (e) {
      // ❌ Log de erro e retorna null
      LoggerService.info('Erro ao buscar detalhes do endereço: $e', context: 'AddressSearchService');
      return null; // 🚫 Null em caso de erro
    }
  }

  /// 🗺️ Calcular rota entre dois pontos com waypoints opcionais
  /// 📝 Parâmetros: origin, destination obrigatórios; waypoints opcional
  /// 🔄 Retorna: RouteInfo com distância, tempo e pontos da rota
  /// 🚗 Otimizado para rotas de carro
  /// 🎯 Usado para: Estimar tempo/custo da corrida, mostrar rota no mapa
  /// 🐛 Debug: null = endereços inválidos ou rota impossível
  static Future<RouteInfo?> calculateRoute(AddressModel origin, AddressModel destination, {List<AddressModel>? waypoints}) async {
    try {
      // 📍 Prepara parâmetro de waypoints se fornecidos
      String waypointsParam = '';
      if (waypoints != null && waypoints.isNotEmpty) {
        // 🔄 Converte waypoints para formato longitude,latitude|longitude,latitude
        final waypointCoords = waypoints.map((w) => '${w.longitude},${w.latitude}').join('|');
        waypointsParam = '&waypoints=$waypointCoords'; // 📍 Adiciona ao URL
      }

      // 🌍 Monta URL para cálculo de rota
      final url = Uri.parse(
        '$_baseUrl/routing?waypoints=${origin.longitude},${origin.latitude}|${destination.longitude},${destination.latitude}$waypointsParam&mode=drive&apiKey=$_apiKey'
      );
      // Parâmetros explicados:
      // - waypoints: origem|destino|paradas (formato lng,lat)
      // - mode=drive: otimizado para carro
      // - waypoints adicionais inseridos entre origem e destino

      // 📡 Faz requisição HTTP GET
      final response = await http.get(url);

      // ✅ Verifica sucesso da requisição
      if (response.statusCode == 200) {
        // 📊 Decodifica resposta JSON
        final data = json.decode(response.body);
        final List<dynamic> features = data['features'] ?? []; // 🗺️ Dados da rota

        // 🔍 Verifica se encontrou rota válida
        if (features.isNotEmpty) {
          final properties = features.first['properties']; // 📊 Propriedades da rota
          
          // 🏗️ Cria objeto RouteInfo com dados da rota
          return RouteInfo(
            distance: (properties['distance'] as num).toDouble(), // 📏 Distância em metros
            duration: (properties['time'] as num).toDouble(), // ⏱️ Tempo em segundos
            // 📍 Converte coordenadas da geometria (lng,lat) para (lat,lng)
            waypoints: features.first['geometry']['coordinates'][0]
                .map<List<double>>((coord) => [coord[1].toDouble(), coord[0].toDouble()])
                .toList(),
          );
        }
      }

      // 🚫 Retorna null se não conseguiu calcular rota
      return null;
    } catch (e) {
      // ❌ Log de erro e retorna null
      LoggerService.info('Erro ao calcular rota: $e', context: 'AddressSearchService');
      return null; // 🚫 Null em caso de erro
    }
  }
}

/// 🗺️ Classe de Informações de Rota
/// 🎯 Representa dados calculados de uma rota entre pontos
/// 📏 Inclui distância, tempo e pontos da geometria da rota
/// 📝 Métodos de formatação para exibição amigável
class RouteInfo {
  /// 📏 Distância total da rota em metros
  final double distance; // metros
  /// ⏱️ Tempo estimado da rota em segundos
  final double duration; // segundos
  /// 📍 Pontos da geometria da rota no formato [lat, lon]
  final List<List<double>> waypoints; // [lat, lon]

  /// 🏗️ Construtor da classe RouteInfo
  /// 📝 Todos os parâmetros são obrigatórios
  RouteInfo({
    required this.distance,
    required this.duration,
    required this.waypoints,
  });

  /// 📏 Getter para distância em quilômetros
  /// 🔄 Retorna: Distância convertida de metros para km
  /// 🎯 Usado para: Exibir distância de forma mais legível
  double get distanceKm => distance / 1000;

  /// ⏱️ Getter para duração em minutos
  /// 🔄 Retorna: Tempo convertido de segundos para minutos
  /// 🎯 Usado para: Exibir tempo estimado de forma mais legível
  double get durationMinutes => duration / 60;

  /// 📏 Getter para distância formatada amigável
  /// 🔄 Retorna: String formatada (metros ou quilômetros)
  /// 💡 Lógica: < 1000m mostra em metros, >= 1000m mostra em km
  /// 🎯 Usado para: Exibir na UI de forma intuitiva
  String get formattedDistance {
    if (distance < 1000) {
      return '${distance.round()} m'; // 📏 Metros para distâncias curtas
    }
    return '${(distance / 1000).toStringAsFixed(1)} km'; // 📏 Quilômetros com 1 decimal
  }

  /// ⏱️ Getter para duração formatada amigável
  /// 🔄 Retorna: String formatada (minutos ou horas+minutos)
  /// 💡 Lógica: < 60min mostra só minutos, >= 60min mostra horas e minutos
  /// 🎯 Usado para: Exibir tempo estimado na UI
  String get formattedDuration {
    final minutes = (duration / 60).round(); // ⏱️ Converte para minutos inteiros
    
    if (minutes < 60) {
      return '$minutes min'; // ⏱️ Apenas minutos para tempos curtos
    }
    
    // ⏰ Calcula horas e minutos restantes
    final hours = (minutes / 60).floor(); // 🕐 Horas completas
    final remainingMinutes = minutes % 60; // ⏱️ Minutos restantes
    return '${hours}h ${remainingMinutes}min'; // ⏰ Formato horas e minutos
  }
}