import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/analytics_models.dart';

class MLAnalyticsService {
  static const String _baseUrl = 'http://localhost:8001/api/analytics';
  
  Future<AnalyticsDashboardData> getDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/dashboard'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AnalyticsDashboardData.fromJson(data);
      } else {
        throw Exception('Falha ao carregar dados do dashboard: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na comunicação com servidor: $e');
    }
  }
  
  Future<DemandPredictionResponse> predictDemand({
    required double latitude,
    required double longitude,
    DateTime? timestamp,
  }) async {
    try {
      final requestBody = {
        'latitude': latitude,
        'longitude': longitude,
        if (timestamp != null) 'timestamp': timestamp.toIso8601String(),
      };
      
      final response = await http.post(
        Uri.parse('$_baseUrl/demand/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DemandPredictionResponse.fromJson(data);
      } else {
        throw Exception('Falha na predição de demanda: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na predição de demanda: $e');
    }
  }
  
  Future<RouteOptimizationResponse> optimizeRoute({
    required double originLat,
    required double originLon,
    required double destLat,
    required double destLon,
    DateTime? departureTime,
  }) async {
    try {
      final requestBody = {
        'origin_lat': originLat,
        'origin_lon': originLon,
        'dest_lat': destLat,
        'dest_lon': destLon,
        if (departureTime != null) 'departure_time': departureTime.toIso8601String(),
      };
      
      final response = await http.post(
        Uri.parse('$_baseUrl/route/optimize'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return RouteOptimizationResponse.fromJson(data);
      } else {
        throw Exception('Falha na otimização de rota: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na otimização de rota: $e');
    }
  }
  
  Future<UserBehaviorResponse> analyzeUserBehavior(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user/$userId/behavior'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserBehaviorResponse.fromJson(data);
      } else {
        throw Exception('Falha na análise de comportamento: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na análise de comportamento: $e');
    }
  }
  
  Future<List<AnomalyResponse>> detectAnomalies({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/anomalies?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => AnomalyResponse.fromJson(item)).toList();
      } else {
        throw Exception('Falha na detecção de anomalias: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na detecção de anomalias: $e');
    }
  }
  
  Future<Map<String, dynamic>> getHealthStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha no health check: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro no health check: $e');
    }
  }
  
  Future<Map<String, dynamic>> getInsightsSummary({int days = 7}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/insights/summary?days=$days'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha no resumo de insights: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro no resumo de insights: $e');
    }
  }
  
  Future<Map<String, dynamic>> batchPredictions({
    required List<Map<String, double>> locations,
    int hoursAhead = 1,
  }) async {
    try {
      // Converte localizações para string no formato esperado
      final locationsString = locations
          .map((loc) => '${loc['lat']},${loc['lon']}')
          .join(';');
      
      final response = await http.get(
        Uri.parse('$_baseUrl/predictions/batch?locations=$locationsString&hours_ahead=$hoursAhead'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha nas predições em lote: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro nas predições em lote: $e');
    }
  }
  
  Future<Map<String, dynamic>> retrainModels() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/models/retrain'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha no retreinamento: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro no retreinamento: $e');
    }
  }
}