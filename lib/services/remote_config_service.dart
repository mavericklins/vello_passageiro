import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🔧 Serviço de Configuração Remota do Vello
/// 🎯 Gerencia todas as configurações dinâmicas via Firebase Remote Config
/// 📊 Elimina hardcoding e permite ajustes sem deploy de app
/// 🔄 Cache local para performance e funcionamento offline
/// 🐛 Debug: Logs detalhados de carregamento e fallbacks
class RemoteConfigService {
  /// 🔒 Construtor privado para padrão singleton
  RemoteConfigService._();
  /// 🏭 Instância única compartilhada
  static final RemoteConfigService instance = RemoteConfigService._();

  /// 🔥 Instância do Firebase Remote Config
  late final FirebaseRemoteConfig _remoteConfig;

  /// ✅ Flag indicando se serviço foi inicializado
  bool _isInitialized = false;

  /// 📊 Getter para verificar inicialização
  bool get isInitialized => _isInitialized;

  /// 🚀 Inicializa o Firebase Remote Config
  Future<void> initialize() async {
    try {
      LoggerService.info('🔧 Inicializando Remote Config...', context: 'REMOTE_CONFIG');

      _remoteConfig = FirebaseRemoteConfig.instance;

      // ⚙️ Configurações do Remote Config
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(minutes: 1),
        ),
      );

      // 📊 Define valores padrão (fallbacks seguros)
      await _remoteConfig.setDefaults(_getDefaultValues());

      // 🔄 Busca configurações do servidor
      await _fetchAndActivate();

      _isInitialized = true;
      LoggerService.success('✅ Remote Config inicializado com sucesso', context: 'REMOTE_CONFIG');
    } catch (e) {
      LoggerService.error('❌ Erro ao inicializar Remote Config: $e', context: 'REMOTE_CONFIG');
      _isInitialized = true; // Marca como inicializado mesmo com erro
    }
  }

  Future<void> _fetchAndActivate() async {
    try {
      LoggerService.info('📡 Buscando configurações do servidor...', context: 'REMOTE_CONFIG');
      await _remoteConfig.fetchAndActivate();
      LoggerService.success('✅ Configurações atualizadas do servidor', context: 'REMOTE_CONFIG');
    } catch (e) {
      LoggerService.warning('⚠️ Falha ao buscar do servidor, usando cache: $e', context: 'REMOTE_CONFIG');
    }
  }

  Map<String, dynamic> _getDefaultValues() {
    return {
      'ml_analytics_base_url': 'https://api.vello.com.br/analytics',
      'backend_base_url': 'https://api.vello.com.br',
      'maps_api_url': 'https://maps.googleapis.com/maps/api',

      'openai_model': 'gpt-3.5-turbo',
      'openai_max_tokens': 500,
      'openai_temperature': 0.7,
      'ai_response_timeout': 30,

      'driver_search_radius_km': 10.0,
      'driver_search_extended_radius_km': 15.0,
      'driver_search_timeout_minutes': 2,
      'driver_matching_max_candidates': 5,

      'average_city_speed_kmh': 25.0,
      'average_highway_speed_kmh': 80.0,
      'traffic_multiplier_rush_hour': 0.6,
      'traffic_multiplier_normal': 1.0,

      'price_multiplier_surge': 1.2,
      'price_multiplier_extended_search': 1.2,
      'price_multiplier_rush_hour': 1.3,
      'price_multiplier_night': 1.1,
      'price_multiplier_weekend': 1.05,

      'rush_hour_morning': '07:00-09:30',
      'rush_hour_evening': '17:30-20:00',
      'night_period': '22:00-06:00',

      'app_version': '1.0.0',
      'min_supported_version': '1.0.0',
      'force_update_enabled': false,

      'xp_per_completed_ride': 15,
      'xp_bonus_long_distance': 10,
      'xp_bonus_premium_ride': 15,
      'xp_bonus_rating_given': 5,
      'level_xp_multiplier': 100,

      'analytics_batch_size': 50,
      'analytics_flush_interval_minutes': 5,
      'crash_reporting_enabled': true,
      'performance_monitoring_enabled': true,

      'max_ride_requests_per_hour': 10,
      'session_timeout_minutes': 30,
      'require_phone_verification': true,

      'max_waypoints_per_ride': 3,
      'max_ride_distance_km': 100.0,
      'min_ride_distance_km': 0.5,
      'cancellation_window_minutes': 5,

      'payment_timeout_seconds': 120,
      'retry_payment_attempts': 3,
      'payment_methods_enabled': ['card', 'pix', 'wallet'],

      'push_notification_enabled': true,
      'email_notification_enabled': true,
      'sms_notification_enabled': false,
    };
  }

  // 🌐 URLs e Endpoints
  String get mlAnalyticsBaseUrl => _getString('ml_analytics_base_url');
  String get backendBaseUrl => _getString('backend_base_url');
  String get mapsApiUrl => _getString('maps_api_url');

  // 🤖 IA
  String get openAiModel => _getString('openai_model');
  int get openAiMaxTokens => _getInt('openai_max_tokens');
  double get openAiTemperature => _getDouble('openai_temperature');
  int get aiResponseTimeout => _getInt('ai_response_timeout');

  // 🚗 Matching
  double get driverSearchRadius => _getDouble('driver_search_radius_km');
  double get driverSearchExtendedRadius => _getDouble('driver_search_extended_radius_km');
  int get driverSearchTimeout => _getInt('driver_search_timeout_minutes');
  int get driverMatchingMaxCandidates => _getInt('driver_matching_max_candidates');

  // 🏃‍♂️ Velocidades
  double get averageCitySpeed => _getDouble('average_city_speed_kmh');
  double get averageHighwaySpeed => _getDouble('average_highway_speed_kmh');
  double get trafficMultiplierRushHour => _getDouble('traffic_multiplier_rush_hour');
  double get trafficMultiplierNormal => _getDouble('traffic_multiplier_normal');

  // 💰 Preços
  double get priceMultiplierSurge => _getDouble('price_multiplier_surge');
  double get priceMultiplierExtendedSearch => _getDouble('price_multiplier_extended_search');
  double get priceMultiplierRushHour => _getDouble('price_multiplier_rush_hour');
  double get priceMultiplierNight => _getDouble('price_multiplier_night');
  double get priceMultiplierWeekend => _getDouble('price_multiplier_weekend');

  // ⏰ Horários
  String get rushHourMorning => _getString('rush_hour_morning');
  String get rushHourEvening => _getString('rush_hour_evening');
  String get nightPeriod => _getString('night_period');

  // 🎮 Gamificação
  int get xpPerCompletedRide => _getInt('xp_per_completed_ride');
  int get xpBonusLongDistance => _getInt('xp_bonus_long_distance');
  int get xpBonusPremiumRide => _getInt('xp_bonus_premium_ride');
  int get xpBonusRatingGiven => _getInt('xp_bonus_rating_given');
  int get levelXpMultiplier => _getInt('level_xp_multiplier');

  // 🎯 Limites
  int get maxWaypointsPerRide => _getInt('max_waypoints_per_ride');
  double get maxRideDistance => _getDouble('max_ride_distance_km');
  double get minRideDistance => _getDouble('min_ride_distance_km');
  int get cancellationWindow => _getInt('cancellation_window_minutes');

  // 💳 Pagamentos
  int get paymentTimeout => _getInt('payment_timeout_seconds');
  int get retryPaymentAttempts => _getInt('retry_payment_attempts');
  List<String> get paymentMethodsEnabled {
    final value = _remoteConfig.getValue('payment_methods_enabled');
    if (value.source == ValueSource.valueStatic) {
      return ['card', 'pix', 'wallet']; // Fallback
    }
    try {
      return List<String>.from(value.asString().split(','));
    } catch (_) {
      return ['card', 'pix', 'wallet'];
    }
  }

  // 🔔 Notificações
  bool get pushNotificationEnabled => _getBool('push_notification_enabled');
  bool get emailNotificationEnabled => _getBool('email_notification_enabled');
  bool get smsNotificationEnabled => _getBool('sms_notification_enabled');

  // 📱 App
  String get appVersion => _getString('app_version');
  String get minSupportedVersion => _getString('min_supported_version');
  bool get forceUpdateEnabled => _getBool('force_update_enabled');

  // 🔒 Segurança
  int get maxRideRequestsPerHour => _getInt('max_ride_requests_per_hour');
  int get sessionTimeout => _getInt('session_timeout_minutes');
  bool get requirePhoneVerification => _getBool('require_phone_verification');

  // Métodos auxiliares
  String _getString(String key) => !_isInitialized
      ? _getDefaultValues()[key]?.toString() ?? ''
      : _remoteConfig.getString(key);

  int _getInt(String key) => !_isInitialized
      ? _getDefaultValues()[key] ?? 0
      : _remoteConfig.getInt(key);

  double _getDouble(String key) => !_isInitialized
      ? ( _getDefaultValues()[key] ?? 0.0 ).toDouble()
      : _remoteConfig.getDouble(key);

  bool _getBool(String key) => !_isInitialized
      ? _getDefaultValues()[key] ?? false
      : _remoteConfig.getBool(key);

  Future<void> refresh() async {
    if (!_isInitialized) return;
    try {
      LoggerService.info('🔄 Atualizando configurações...', context: 'REMOTE_CONFIG');
      await _fetchAndActivate();
    } catch (e) {
      LoggerService.error('❌ Erro ao atualizar configurações: $e', context: 'REMOTE_CONFIG');
    }
  }

  Map<String, dynamic> getDebugInfo() {
    if (!_isInitialized) return {'status': 'not_initialized'};
    return {
      'status': 'initialized',
      'last_fetch_status': _remoteConfig.lastFetchStatus.toString(),
      'last_fetch_time': _remoteConfig.lastFetchTime.toIso8601String(),
      'sample_configs': {
        'ml_analytics_base_url': mlAnalyticsBaseUrl,
        'openai_model': openAiModel,
        'driver_search_radius': driverSearchRadius,
        'price_multiplier_surge': priceMultiplierSurge,
      }
    };
  }

  bool isRushHourMorning() => _isInTimeRange(rushHourMorning);
  bool isRushHourEvening() => _isInTimeRange(rushHourEvening);
  bool isNightPeriod() => _isInTimeRange(nightPeriod);

  bool _isInTimeRange(String timeRange) {
    try {
      final parts = timeRange.split('-');
      if (parts.length != 2) return false;

      final now = DateTime.now();
      final startParts = parts[0].split(':');
      final endParts = parts[1].split(':');

      final start = DateTime(now.year, now.month, now.day,
          int.parse(startParts[0]), int.parse(startParts[1]));
      final end = DateTime(now.year, now.month, now.day,
          int.parse(endParts[0]), int.parse(endParts[1]));

      if (end.isBefore(start)) {
        return now.isAfter(start) || now.isBefore(end);
      }
      return now.isAfter(start) && now.isBefore(end);
    } catch (e) {
      LoggerService.error('❌ Erro ao verificar time range: $e', context: 'REMOTE_CONFIG');
      return false;
    }
  }

  double getCurrentPriceMultiplier() {
    double multiplier = 1.0;
    if (isRushHourMorning() || isRushHourEvening()) {
      multiplier *= priceMultiplierRushHour;
    }
    if (isNightPeriod()) {
      multiplier *= priceMultiplierNight;
    }
    final now = DateTime.now();
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      multiplier *= priceMultiplierWeekend;
    }
    return multiplier;
  }
}
