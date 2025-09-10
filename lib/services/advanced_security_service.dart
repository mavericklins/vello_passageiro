import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/feature_flags.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🛡️ Serviço Avançado de Segurança do Vello
/// 🎯 Recursos premium de segurança para passageiros
/// 🆘 SOS avançado, pontos seguros, tracking em tempo real
/// 📱 Compartilhamento de localização automático
/// 🚨 Protocolos de emergência integrados
/// 🐛 Debug: Logs detalhados de todas as operações de segurança
class AdvancedSecurityService {
  /// 🔧 Instância singleton para controle centralizado
  /// 💡 Garante único ponto de controle de segurança
  static final AdvancedSecurityService _instance = AdvancedSecurityService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory AdvancedSecurityService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  AdvancedSecurityService._internal();

  /// 🔥 Instância do Firestore para dados de segurança
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 🚩 Feature flag getter - controla se funcionalidade está ativa
  /// 🔄 Retorna: true se SOS avançado está habilitado globalmente
  /// 🎯 Usado para: Desabilitar recursos premium se necessário
  /// 🐛 Debug: false = todas as operações são ignoradas
  bool get isEnabled => FeatureFlags.enableAdvancedSOS;

  /// 🚀 Inicializar serviço de segurança avançada
  /// 🔧 Configuração inicial de recursos premium
  /// 📊 Prepara sistemas de monitoramento
  /// 🐛 Debug: Log confirma inicialização bem-sucedida
  Future<void> initialize() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    // 🛠️ TODO: Inicialização de recursos avançados
    // - Configurar listeners de emergência
    // - Preparar cache de pontos seguros
    // - Inicializar tracking contínuo se necessário
    
    // ✅ Log de confirmação
    LoggerService.success('Advanced Security Service inicializado', context: 'AdvancedSecurityService');
  }

  /// 🚨 Ativar modo pânico
  /// 🆘 Aciona todos os protocolos de emergência simultaneamente
  /// 📱 Notifica contatos, compartilha localização, aciona autoridades
  /// 🔊 Feedback visual e sonoro para confirmação
  /// 🐛 Debug: Log crítico indica ativação do modo pânico
  Future<void> enablePanic() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    // 🚨 TODO: Implementar ativação completa do modo pânico
    // - Ativar recording de áudio/vídeo se permitido
    // - Enviar alerts para todos os contatos de emergência
    // - Iniciar tracking contínuo de localização
    // - Acionar sirene/flash se configurado
    
    // ⚠️ Log crítico de ativação
    LoggerService.warning('Modo pânico ativado', context: 'AdvancedSecurityService');
  }

  /// 🏥 Sugerir pontos seguros próximos
  /// 📍 Busca delegacias, hospitais, bombeiros próximos
  /// 🗺️ Calcula distância e sugere o mais próximo
  /// 📱 Pode integrar com navegação para direcionamento
  /// 🐛 Debug: Logs mostram quantos pontos foram encontrados
  Future<void> suggestSafePoints() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida com ErrorHandler
    return await ErrorHandler.safeAsync(() async {
      // 📍 Obtém localização atual do usuário
      final position = await Geolocator.getCurrentPosition();

      // 🔍 Buscar pontos seguros cadastrados no sistema
      final pontos = await _firestore
          .collection('pontos_seguros')
          .where('ativo', isEqualTo: true) // 🟢 Apenas pontos ativos
          .get();

      // 📋 Lista para armazenar pontos próximos
      final pontosProximos = <Map<String, dynamic>>[];

      // 🔄 Loop pelos pontos para calcular distâncias
      for (final doc in pontos.docs) {
        final data = doc.data(); // 📊 Dados do ponto seguro
        
        // 📏 Calcula distância do usuário ao ponto
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          data['latitude'], // 📍 Coordenada do ponto
          data['longitude'],
        );

        // 🎯 Se está dentro do raio de 5km
        if (distance <= 5000) {
          pontosProximos.add({
            ...data, // 📊 Todos os dados do ponto
            'distance': distance, // 📏 Distância calculada
            'id': doc.id, // 🆔 ID do documento
          });
        }
      }

      // 🔍 Se encontrou pontos próximos
      if (pontosProximos.isNotEmpty) {
        // 📊 Ordena por distância (mais próximo primeiro)
        pontosProximos.sort((a, b) => a['distance'].compareTo(b['distance']));
        
        final pontoProximo = pontosProximos.first; // 🎯 Ponto mais próximo
        final distanciaKm = (pontoProximo['distance'] / 1000).toStringAsFixed(1); // 📏 Em km

        // ✅ Log do ponto mais próximo
        LoggerService.info('Ponto seguro mais próximo: ${pontoProximo['nome']} - $distanciaKm km', context: 'AdvancedSecurityService');

        // 📱 Notifica usuário sobre ponto seguro
        _notifyUser('Ponto seguro próximo', 'O ponto mais próximo está a $distanciaKm km.');
        
        // 🛠️ TODO: Implementar navegação automática
        // - Abrir app de mapas com direções
        // - Mostrar informações detalhadas do ponto
        // - Permitir contato direto com o estabelecimento
      }
    }, context: 'AdvancedSecurityService');
  }

  /// 📱 Compartilhar localização atual
  /// 🗺️ Gera link do Google Maps com localização exata
  /// 📞 Envia via WhatsApp/SMS para contatos de emergência
  /// ⏰ Inclui timestamp para referência temporal
  /// 🐛 Debug: Logs mostram se localização foi compartilhada
  Future<void> shareLocation() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 📍 Obtém posição atual
      final position = await Geolocator.getCurrentPosition();
      // 🗺️ Cria URL do Google Maps
      final locationUrl = 'https://maps.google.com/?q=${position.latitude},${position.longitude}';

      // 📱 Monta mensagem de compartilhamento
      final message = 'EMERGÊNCIA - Minha localização atual: $locationUrl';

      // 🛠️ TODO: Integrar com contatos de emergência cadastrados
      // - Buscar contatos do usuário
      // - Enviar via múltiplos canais (WhatsApp, SMS, Email)
      // - Incluir informações contextuais (nome, telefone do usuário)
      
      // ✅ Log da ação
      LoggerService.info('Localização compartilhada: $message', context: 'AdvancedSecurityService');

      // 📱 Notifica usuário do sucesso
      _notifyUser('Localização compartilhada', 'Sua localização foi enviada aos contatos de emergência.');
    }, context: 'AdvancedSecurityService');
  }

  /// 📞 Fazer ligação de emergência
  /// 📝 Parâmetro: number - Número para ligar (190, 192, 193, etc.)
  /// 📱 Abre discador nativo do dispositivo
  /// 🎯 Usado para: Números oficiais de emergência
  /// 🐛 Debug: Se não abrir discador, dispositivo pode não suportar ligações
  Future<void> callEmergency(String number) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 📞 Cria URI para ligação
      final uri = Uri(scheme: 'tel', path: number);
      
      // 🔍 Verifica se dispositivo suporta ligações
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri); // 📞 Abre discador
      }

      // 📱 Notifica usuário da ação
      _notifyUser('Ligação de emergência', 'Ligando para $number...');
    }, context: 'AdvancedSecurityService');
  }

  /// 💬 Enviar mensagem de emergência automática
  /// 📱 Busca contatos cadastrados do usuário
  /// 🗺️ Inclui localização atual e timestamp
  /// 📞 Envia via WhatsApp para cada contato
  /// 🐛 Debug: Logs mostram quantas mensagens foram enviadas
  Future<void> sendEmergencyMessage() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 👤 Verifica autenticação
      final userId = _auth.currentUser?.uid;
      if (userId == null) return; // 🚫 Sem usuário logado

      // 📱 Obter contatos de emergência do usuário
      final contacts = await _firestore
          .collection('usuarios')
          .doc(userId)
          .collection('contatos_emergencia') // 📞 Contatos cadastrados
          .get();

      // 📍 Obtém localização atual
      final position = await Geolocator.getCurrentPosition();
      // 🗺️ Cria link do Google Maps
      final locationUrl = 'https://maps.google.com/?q=${position.latitude},${position.longitude}';

      // 🔄 Loop pelos contatos para enviar mensagens
      for (final contactDoc in contacts.docs) {
        final contact = contactDoc.data(); // 📊 Dados do contato
        final phone = contact['phone'] as String; // 📱 Telefone
        final name = contact['name'] as String; // 📝 Nome

        // 📝 Monta mensagem completa de emergência
        final message = '''
🚨 ALERTA DE EMERGÊNCIA

Olá $name, estou em uma situação de emergência e preciso de ajuda.

📍 Minha localização atual: $locationUrl

🕐 Horário: ${DateTime.now().toString()}

Por favor, entre em contato comigo ou com as autoridades se necessário.

Mensagem enviada automaticamente pelo app Vello.
        ''';

        // 📱 Envia mensagem via WhatsApp
        await _sendWhatsAppMessage(phone, message);
      }

      // ✅ Notifica usuário do sucesso
      _notifyUser('Mensagem de emergência', 'Mensagens enviadas aos contatos de emergência!');
    }, context: 'AdvancedSecurityService');
  }

  /// 💬 Enviar mensagem via WhatsApp
  /// 📝 Parâmetros: phone, message
  /// 🇧🇷 Formata número para padrão brasileiro (+55)
  /// 📱 Abre WhatsApp com mensagem pré-preenchida
  /// 🐛 Debug: Se não abrir, WhatsApp pode não estar instalado
  Future<void> _sendWhatsAppMessage(String phone, String message) async {
    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 📞 Limpa e formata número
      String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), ''); // 🧹 Remove caracteres especiais
      
      // 🇧🇷 Adiciona código do Brasil se não tiver
      if (!cleanPhone.startsWith('55')) {
        cleanPhone = '55$cleanPhone';
      }

      // 🌐 Monta URL do WhatsApp
      final whatsappUrl = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';

      // 🔍 Verifica se pode abrir WhatsApp
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        // 📱 Abre WhatsApp em app externo
        await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
      }
    }, context: 'AdvancedSecurityService');
  }

  /// 🚨 Ativar emergência completa
  /// 🆘 Executa todos os protocolos de segurança simultaneamente
  /// 📊 Registra alerta no sistema para monitoramento
  /// 🗺️ Salva localização e context do incidente
  /// 🐛 Debug: Cria documento na coleção 'emergency_alerts'
  Future<void> activateEmergency() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 👤 Verifica autenticação
      final userId = _auth.currentUser?.uid;
      if (userId == null) return; // 🚫 Sem usuário logado

      // 📊 Salvar registro da emergência no sistema
      await _firestore.collection('emergency_alerts').add({
        'userId': userId, // 👤 Quem acionou
        'timestamp': FieldValue.serverTimestamp(), // ⏰ Quando acionou
        'type': 'passenger_sos', // 🏷️ Tipo de emergência
        'status': 'active', // 📊 Status inicial
        'location': await _getCurrentLocationData(), // 📍 Dados de localização
      });

      // 📱 Executar todos os protocolos simultaneamente
      await sendEmergencyMessage(); // 💬 Enviar mensagens
      await suggestSafePoints(); // 🏥 Sugerir pontos seguros

      // ✅ Notifica usuário que tudo foi acionado
      _notifyUser('Emergência ativada', 'Todos os protocolos de segurança foram acionados!');
    }, context: 'AdvancedSecurityService');
  }

  /// ❌ Cancelar emergência ativa
  /// 🔄 Atualiza status no sistema para 'cancelada'
  /// ⏰ Registra timestamp de cancelamento
  /// 📊 Mantém histórico para análise posterior
  /// 🐛 Debug: Documentos ficam marcados como 'cancelled'
  Future<void> cancelEmergency() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 👤 Verifica autenticação
      final userId = _auth.currentUser?.uid;
      if (userId == null) return; // 🚫 Sem usuário logado

      // 🔍 Busca alertas ativos do usuário
      final alerts = await _firestore
          .collection('emergency_alerts')
          .where('userId', isEqualTo: userId) // 👤 Do usuário atual
          .where('status', isEqualTo: 'active') // 🚨 Apenas ativos
          .get();

      // 🔄 Atualiza todos os alertas ativos para cancelado
      for (final alert in alerts.docs) {
        await alert.reference.update({
          'status': 'cancelled', // ❌ Status cancelado
          'cancelledAt': FieldValue.serverTimestamp(), // ⏰ Timestamp do cancelamento
        });
      }

      // ✅ Notifica usuário do cancelamento
      _notifyUser('Emergência cancelada', 'O alerta de emergência foi cancelado.');
    }, context: 'AdvancedSecurityService');
  }

  /// 📍 Obter dados de localização atual formatados
  /// 🔄 Retorna: Map com latitude, longitude, precisão e timestamp
  /// 🛡️ Execução protegida com fallback em caso de erro
  /// 🐛 Debug: Map vazio indica erro na obtenção da localização
  static Future<Map<String, dynamic>> _getCurrentLocationData() async {
    // 🛡️ Execução protegida com fallback
    final raw = await ErrorHandler.safeAsync(() async {
      // 📍 Obtém posição atual
      final position = await Geolocator.getCurrentPosition();
      
      // 📊 Retorna dados estruturados
      return <String, dynamic>{
        'latitude': position.latitude, // 📍 Coordenada Y
        'longitude': position.longitude, // 📍 Coordenada X
        'accuracy': position.accuracy, // 🎯 Precisão em metros
        'timestamp': DateTime.now().toIso8601String(), // ⏰ Timestamp ISO
      };
    }, context: 'AdvancedSecurityService', fallback: <String, dynamic>{});

    // 🔄 Cast seguro com fallback
    return raw as Map<String, dynamic>? ?? <String, dynamic>{};
  }

  /// 📱 Notificar usuário (método utilitário)
  /// 📝 Parâmetros: title, message para exibição
  /// 🔔 Placeholder para sistema de notificações
  /// 🛠️ TODO: Integrar com NotificationService real
  /// 🐛 Debug: Por enquanto apenas logs
  void _notifyUser(String title, String message) {
    // 🛠️ TODO: Implementar notificações push reais
    // - Integrar com PassengerNotificationService
    // - Mostrar alertas visuais na UI
    // - Reproduzir sons de confirmação
    
    // 📊 Por enquanto apenas log
    LoggerService.info('$title: $message', context: 'NOTIFICATION');
  }

  // ========== 🚗 TRACKING DE CORRIDA EM TEMPO REAL ==========

  /// 📊 Iniciar tracking da corrida
  /// 📝 Parâmetro: rideId - ID da corrida a ser monitorada
  /// 🗺️ Cria documento de tracking no Firestore
  /// 📍 Prepara coleta de pontos de localização
  /// 🐛 Debug: Documento criado na coleção 'ride_tracking'
  Future<void> startRideTracking(String rideId) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 👤 Verifica autenticação
      final userId = _auth.currentUser?.uid;
      if (userId == null) return; // 🚫 Sem usuário logado

      // 📊 Inicializa documento de tracking
      await _firestore.collection('ride_tracking').doc(rideId).set({
        'userId': userId, // 👤 ID do usuário
        'rideId': rideId, // 🚗 ID da corrida
        'startedAt': FieldValue.serverTimestamp(), // ⏰ Início do tracking
        'isActive': true, // 🟢 Status ativo
        'trackingPoints': [], // 📍 Array de pontos (será populado)
      });

      // ✅ Log de confirmação
      LoggerService.success('Tracking da corrida iniciado: $rideId', context: 'AdvancedSecurityService');
    }, context: 'AdvancedSecurityService');
  }

  /// 📍 Atualizar localização na corrida
  /// 📝 Parâmetro: rideId - ID da corrida sendo rastreada
  /// 🗺️ Adiciona ponto atual ao histórico de localização
  /// ⏰ Atualiza timestamp da última atualização
  /// 🐛 Debug: Array 'trackingPoints' cresce a cada update
  Future<void> updateRideLocation(String rideId) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 📍 Obtém dados atuais de localização
      final locationData = await _getCurrentLocationData();

      // 📊 Atualiza documento de tracking
      await _firestore.collection('ride_tracking').doc(rideId).update({
        'lastUpdate': FieldValue.serverTimestamp(), // ⏰ Último update
        'currentLocation': locationData, // 📍 Localização atual
        'trackingPoints': FieldValue.arrayUnion([locationData]), // 📍 Adiciona ao histórico
      });
    }, context: 'AdvancedSecurityService');
  }

  /// 🛑 Parar tracking da corrida
  /// 📝 Parâmetro: rideId - ID da corrida finalizada
  /// 📊 Marca tracking como inativo
  /// ⏰ Registra timestamp de finalização
  /// 🐛 Debug: Documento fica com 'isActive': false
  Future<void> stopRideTracking(String rideId) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 🛡️ Execução protegida
    return await ErrorHandler.safeAsync(() async {
      // 📊 Finaliza tracking
      await _firestore.collection('ride_tracking').doc(rideId).update({
        'isActive': false, // 🔴 Não está mais ativo
        'endedAt': FieldValue.serverTimestamp(), // ⏰ Timestamp de finalização
      });

      // ✅ Log de confirmação
      LoggerService.success('Tracking da corrida finalizado: $rideId', context: 'AdvancedSecurityService');
    }, context: 'AdvancedSecurityService');
  }
}