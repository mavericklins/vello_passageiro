import 'package:geolocator/geolocator.dart';
import 'dart:async';

/// 📍 Serviço de Geolocalização do Vello
/// 🎯 Gerencia localização atual e rastreamento contínuo
/// 🔄 Singleton para evitar múltiplas instâncias
/// 📱 Otimizado para economia de bateria
/// 🐛 Debug: Logs automáticos de permissões e erros de GPS
class GeolocationService {
  /// 🔧 Instância singleton para economia de recursos
  /// 💡 Garante uma única instância ativa na aplicação
  static final GeolocationService _instance = GeolocationService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory GeolocationService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  GeolocationService._internal();

  /// 📊 Subscription para controlar stream de posição
  /// 🔄 Usado para cancelar rastreamento e economizar bateria
  StreamSubscription<Position>? _positionSubscription;
  
  /// 📡 Stream de posições em tempo real
  /// 💡 Lazy initialization - só cria quando necessário
  Stream<Position>? _positionStream;

  /// 📍 Busca localização atual uma única vez
  /// 🔄 Retorna: Position com coordenadas atuais
  /// 🎯 Precisão alta para melhor exatidão
  /// 🐛 Debug: Se falhar, verificar permissões e GPS ativo
  /// 🔋 Otimizado: Não mantém GPS ativo após busca
  Future<Position> buscarLocalizacaoAtual() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high, // 🎯 Alta precisão
    );
  }

  /// 📡 Stream contínuo da posição do usuário
  /// 🔄 Retorna: Stream<Position> com atualizações em tempo real
  /// 🎯 Lazy initialization - cria stream apenas quando acessada
  /// 🔋 Atualiza a cada 10 metros para economizar bateria
  /// 🐛 Debug: Se não atualizar, verificar filtro de distância
  /// 💡 Tip: Use apenas quando precisar de rastreamento contínuo
  Stream<Position> get positionStream {
    // 🏭 Cria stream apenas se não existir (lazy loading)
    _positionStream ??= Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high, // 🎯 Alta precisão
        distanceFilter: 10, // 🔋 Atualizar a cada 10 metros para economizar bateria
      ),
    );
    return _positionStream!;
  }

  /// 🔐 Verifica e solicita permissões de localização
  /// 🔄 Retorna: true se permitido, false se negado
  /// 🎯 Fluxo completo: GPS ativo > Permissão > Verificação final
  /// 🐛 Debug: Cada passo tem validação específica
  /// 📱 UX: Mostra diálogos de permissão automaticamente
  Future<bool> checkAndRequestPermissions() async {
    // 🔍 1. Verifica se serviço de localização está ativo
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // 🚫 GPS desabilitado nas configurações do dispositivo
      return false; // 🐛 Debug: Usuário precisa ativar GPS nas configurações
    }

    // 🔐 2. Verifica permissão atual
    LocationPermission permission = await Geolocator.checkPermission();
    
    // 🔐 3. Se negada, solicita permissão
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // 🚫 Usuário negou permissão na primeira solicitação
        return false; // 🐛 Debug: Mostrar explicação sobre necessidade da localização
      }
    }

    // 🔐 4. Verifica se permissão foi negada permanentemente
    if (permission == LocationPermission.deniedForever) {
      // 🚫 Usuário marcou "Não perguntar novamente"
      return false; // 🐛 Debug: Direcionar usuário para configurações do app
    }

    // ✅ Todas as verificações passaram
    return true; // 🎯 Pronto para usar localização
  }

  /// 🧹 Limpa recursos e cancela subscriptions
  /// 🔋 Importante para economizar bateria
  /// 🎯 Chame quando não precisar mais de localização
  /// 🐛 Debug: Sempre chame no dispose() do widget/service
  /// 💡 Tip: Use em onDispose() de StatefulWidgets
  void dispose() {
    // 🛑 Cancela subscription ativa para parar rastreamento
    _positionSubscription?.cancel();
    // 🧹 Remove referência para garbage collection
    _positionSubscription = null;
  }
}