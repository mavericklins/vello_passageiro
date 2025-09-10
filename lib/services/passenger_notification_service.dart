import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';
import '../../core/app_navigator.dart'; // <-- ADICIONE

/// 🔔 Serviço de Notificações para Passageiros do Vello
/// 🎯 Gerencia push notifications e notificações locais
/// 📱 Integração completa com Firebase Cloud Messaging (FCM)
/// 🛎️ Canais específicos para diferentes tipos de notificação
/// 🔄 Callbacks personalizados para cada tipo de evento
/// 🐛 Debug: Logs detalhados de todas as operações de notificação
class PassengerNotificationService {
  /// 🔧 Instância singleton para controle centralizado
  /// 💡 Garante configuração única e consistente
  static final PassengerNotificationService _instance = PassengerNotificationService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory PassengerNotificationService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  PassengerNotificationService._internal();

  /// 🔥 Instância do Firebase Messaging para push notifications
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  /// 📱 Plugin para notificações locais nativas
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  /// 🔥 Instância do Firestore para salvar tokens
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 📞 Callbacks para diferentes tipos de notificação
  /// 👨‍✈️ Callback executado quando motorista é atribuído
  /// 📝 Parâmetros: driverId, driverInfo com dados completos
  /// 🎯 Usado para: Mostrar dados do motorista, iniciar rastreamento
  Function(String driverId, Map<String, dynamic> driverInfo)? onDriverAssigned;
  
  /// 🚗 Callback executado quando motorista está chegando
  /// 📝 Parâmetro: mensagem informativa
  /// 🎯 Usado para: Preparar usuário, mostrar alerta
  Function(String message)? onDriverArriving;
  
  /// 🏁 Callback executado quando corrida inicia
  /// 📝 Parâmetro: mensagem de início
  /// 🎯 Usado para: Navegar para tela de corrida ativa
  Function(String message)? onRideStarted;
  
  /// ✅ Callback executado quando corrida termina
  /// 📝 Parâmetro: mensagem de finalização
  /// 🎯 Usado para: Navegar para tela de avaliação
  Function(String message)? onRideCompleted;
  
  /// ❌ Callback executado quando corrida é cancelada
  /// 📝 Parâmetro: mensagem de cancelamento
  /// 🎯 Usado para: Voltar à tela inicial, mostrar motivo
  Function(String message)? onRideCancelled;
  
  /// 💳 Callback executado para atualizações de pagamento
  /// 📝 Parâmetro: mensagem de status do pagamento
  /// 🎯 Usado para: Mostrar status de cobrança, problemas com cartão
  Function(String message)? onPaymentUpdate;

  /// 🚀 Inicializa o serviço de notificações completo
  /// 🔄 Executa todas as etapas necessárias para funcionamento
  /// 🔐 Solicita permissões, configura canais, registra callbacks
  /// 🐛 Debug: Logs detalhados de cada etapa da inicialização
  Future<void> initialize() async {
    try {
      // 📋 Sequência de inicialização
      await _requestPermissions(); // 🔐 Solicita permissões do sistema
      await _setupLocalNotifications(); // 📱 Configura notificações locais
      await _setupFirebaseMessaging(); // 🔥 Configura Firebase Messaging
      await _subscribeToTopics(); // 📡 Inscreve em tópicos relevantes

      // ✅ Log de sucesso
      LoggerService.info(
        'PassengerNotificationService inicializado com sucesso',
        context: 'PASSENGER_NOTIFICATION_SERVICE',
      );
    } catch (e, st) {
      // ❌ Log de erro com stack trace
      LoggerService.error(
        'Erro ao inicializar PassengerNotificationService: $e',
        context: 'PASSENGER_NOTIFICATION_SERVICE',
        stackTrace: st,
      );
      rethrow; // 🔄 Propaga erro para tratamento superior
    }
  }

  /// 🔐 Solicita permissões necessárias do sistema
  /// 📱 Android: Notificações e sons
  /// 🍎 iOS: Alert, badge e som
  /// 🐛 Debug: Logs indicam se permissões foram concedidas
  Future<void> _requestPermissions() async {
    // 🔔 Solicita permissões do Firebase Messaging
    final messagingSettings = await _firebaseMessaging.requestPermission(
      alert: true, // 🔔 Mostrar alertas
      badge: true, // 📱 Badge no ícone do app
      sound: true, // 🔊 Reproduzir sons
      provisional: false, // 🚫 Não usar notificações provisórias
    );

    // 📊 Verifica se FCM foi autorizado
    if (messagingSettings.authorizationStatus == AuthorizationStatus.authorized) {
      // ✅ Permissões concedidas
      LoggerService.info('Permissões FCM concedidas', context: 'PASSENGER_NOTIFICATION_SERVICE');
    } else {
      // ⚠️ Permissões negadas - funcionalidade limitada
      LoggerService.warn('Permissões FCM negadas', context: 'PASSENGER_NOTIFICATION_SERVICE');
    }

    // 📱 Solicita permissões específicas do Android
    final localSettings = await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // 📊 Log do resultado das permissões locais
    LoggerService.info('Permissões locais: $localSettings', context: 'PASSENGER_NOTIFICATION_SERVICE');
  }

  /// 📱 Configura notificações locais nativas
  /// 🤖 Android: Usa ícone do launcher
  /// 🍎 iOS: Configurações Darwin para permissões
  /// 🔧 Registra callback para toque nas notificações
  /// 🐛 Debug: Falha aqui pode indicar problema com ícones ou configuração
  Future<void> _setupLocalNotifications() async {
    // 🤖 Configurações específicas do Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // 🍎 Configurações específicas do iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true, // 🔔 Solicita permissão para alertas
      requestBadgePermission: true, // 📱 Solicita permissão para badge
      requestSoundPermission: true, // 🔊 Solicita permissão para sons
    );

    // 🔧 Configurações gerais de inicialização
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // 📱 Inicializa plugin com configurações
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped, // 👆 Callback para toque
    );

    // 🛎️ Cria canais específicos para Android
    await _createNotificationChannels();
  }

  /// 🛎️ Cria canais de notificação específicos (Android)
  /// 🎯 Cada tipo de notificação tem seu canal com configurações próprias
  /// 🔊 Sons personalizados para diferentes tipos de evento
  /// 📊 Importância adequada para cada tipo de notificação
  /// 🐛 Debug: Canais aparecem nas configurações de notificação do Android
  Future<void> _createNotificationChannels() async {
    // 🤖 Obtém implementação específica do Android
    final androidPlugin =
    _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // 👨‍✈️ Canal para notificações do motorista
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'driver_channel', // 🆔 ID único do canal
          'Motorista', // 📝 Nome amigável
          description: 'Notificações relacionadas ao motorista', // 📄 Descrição
          importance: Importance.high, // 📊 Importância alta (mostra como heads-up)
          sound: RawResourceAndroidNotificationSound('notification_driver'), // 🔊 Som personalizado
        ),
      );

      // 🚗 Canal para notificações da corrida
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'ride_channel', // 🆔 ID do canal de corrida
          'Corrida', // 📝 Nome do canal
          description: 'Notificações de status da corrida', // 📄 O que aparece neste canal
          importance: Importance.high, // 📊 Alta prioridade para updates de corrida
          sound: RawResourceAndroidNotificationSound('notification_ride'), // 🔊 Som específico de corrida
        ),
      );

      // 💳 Canal para notificações de pagamento
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'payment_channel', // 🆔 ID do canal de pagamento
          'Pagamento', // 📝 Nome do canal
          description: 'Notificações de pagamento', // 📄 Pagamentos e cobranças
          importance: Importance.high, // 📊 Alta importância para questões financeiras
        ),
      );

      // 📢 Canal para notificações gerais
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'general_channel', // 🆔 ID do canal geral
          'Geral', // 📝 Nome genérico
          description: 'Notificações gerais do Vello', // 📄 Notificações não categorizadas
          importance: Importance.defaultImportance, // 📊 Importância padrão (menos intrusiva)
        ),
      );
    }
  }

  /// 🔥 Configura Firebase Cloud Messaging
  /// 🆔 Obtém e salva token FCM no Firestore
  /// 📡 Registra listeners para mensagens recebidas
  /// 🔄 Atualiza token automaticamente quando necessário
  /// 🐛 Debug: Token null indica problema de conectividade ou configuração
  Future<void> _setupFirebaseMessaging() async {
    // 🆔 Obtém token único do dispositivo
    final token = await _firebaseMessaging.getToken();
    LoggerService.info('FCM Token: $token', context: 'PASSENGER_NOTIFICATION_SERVICE');

    // 👤 Verifica se usuário está logado
    final user = _auth.currentUser;
    if (user != null && token != null) {
      // 💾 Salva token no perfil do usuário
      await _firestore.collection('passageiros').doc(user.uid).update({
        'fcm_token': token, // 🆔 Token para envio de push notifications
        'last_token_update': FieldValue.serverTimestamp(), // ⏰ Quando foi atualizado
      });
    }

    // 📡 Registra listeners para diferentes situações
    // 📱 Mensagem recebida com app em foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    // 👆 App aberto através de toque em notificação
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // 📱 Verifica se app foi aberto por notificação inicial
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage); // 🔄 Processa mensagem inicial
    }

    // 🔄 Listener para renovação automática do token
    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      final user = _auth.currentUser;
      if (user != null) {
        // 💾 Atualiza token renovado no Firestore
        await _firestore.collection('passageiros').doc(user.uid).update({
          'fcm_token': newToken,
          'last_token_update': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  /// 📡 Inscreve em tópicos relevantes do FCM
  /// 📢 'passengers': Notificações gerais para todos os passageiros
  /// 👤 'passenger_{uid}': Notificações específicas para o usuário
  /// 🎯 Permite envio de notificações em massa ou individuais
  /// 🐛 Debug: Falha pode indicar problema de conectividade ou token
  Future<void> _subscribeToTopics() async {
    final user = _auth.currentUser;
    if (user != null) {
      // 📢 Tópico geral para todos os passageiros
      await _firebaseMessaging.subscribeToTopic('passengers');
      // 👤 Tópico específico para este usuário
      await _firebaseMessaging.subscribeToTopic('passenger_${user.uid}');
      // ✅ Log de confirmação
      LoggerService.info('Subscrito aos tópicos FCM', context: 'PASSENGER_NOTIFICATION_SERVICE');
    }
  }

  /// 📱 Trata mensagem recebida em foreground
  /// 🔔 App está aberto e ativo quando notificação chega
  /// 📱 Mostra notificação local para garantir que usuário veja
  /// 📊 Processa dados da mensagem para ações específicas
  /// 🐛 Debug: Se não aparecer notificação, verificar canais e permissões
  void _handleForegroundMessage(RemoteMessage message) {
    // ✅ Log da mensagem recebida
    LoggerService.info('Mensagem foreground: ${message.messageId}', context: 'PASSENGER_NOTIFICATION_SERVICE');

    final data = message.data; // 📊 Dados customizados da mensagem
    final notification = message.notification; // 🔔 Título e corpo da notificação

    // 🔔 Se tem notificação visual, mostra localmente
    if (notification != null) {
      _showLocalNotification(
        title: notification.title ?? 'Vello', // 📝 Título ou padrão
        body: notification.body ?? '', // 📄 Corpo ou vazio
        payload: data.toString(), // 📦 Dados para processamento posterior
        channelId: data['channel'] ?? 'general_channel', // 🛎️ Canal específico ou geral
      );
    }

    // 📊 Processa dados para ações específicas
    _processNotificationData(data);
  }

  /// 👆 Trata abertura do app via notificação
  /// 📱 App foi aberto através de toque na notificação
  /// 🎯 Usuário já viu a notificação, apenas processar ação
  /// 🔄 Navega para tela apropriada baseado no tipo
  /// 🐛 Debug: Se não navegar, verificar dados da notificação
  void _handleMessageOpenedApp(RemoteMessage message) {
    // ✅ Log da ação
    LoggerService.info('App aberto via notificação: ${message.messageId}', context: 'PASSENGER_NOTIFICATION_SERVICE');
    // 📊 Processa dados sem mostrar notificação (já foi vista)
    _processNotificationData(message.data);
  }

  /// 📊 Processa dados específicos da notificação
  /// 🔄 Switch baseado no tipo para executar ação apropriada
  /// 📞 Chama callbacks registrados para cada tipo de evento
  /// 🎯 Core do sistema de notificações - conecta push com funcionalidades
  /// 🐛 Debug: Logs mostram tipo processado e callback executado
  void _processNotificationData(Map<String, dynamic> data) {
    final type = data['type']; // 🏷️ Tipo da notificação

    // 🔄 Switch para diferentes tipos de notificação
    switch (type) {
      case 'driver_assigned':
        // 👨‍✈️ Motorista foi atribuído à corrida
        final driverId = data['driver_id'];
        final driverInfo = Map<String, dynamic>.from(data);
        onDriverAssigned?.call(driverId, driverInfo); // 📞 Executa callback
        break;

      case 'driver_arriving':
        // 🚗 Motorista está chegando ao local
        onDriverArriving?.call(data['message'] ?? 'Motorista chegando');
        break;

      case 'ride_started':
        // 🏁 Corrida foi iniciada
        onRideStarted?.call(data['message'] ?? 'Corrida iniciada');
        break;

      case 'ride_completed':
        // ✅ Corrida foi finalizada
        onRideCompleted?.call(data['message'] ?? 'Corrida finalizada');
        break;

      case 'ride_cancelled':
        // ❌ Corrida foi cancelada
        onRideCancelled?.call(data['message'] ?? 'Corrida cancelada');
        break;

      case 'payment_update':
        // 💳 Atualização de status do pagamento
        onPaymentUpdate?.call(data['message'] ?? 'Atualização de pagamento');
        break;

      default:
        // ⚠️ Tipo não reconhecido
        LoggerService.warn('Tipo de notificação desconhecido: $type', context: 'PASSENGER_NOTIFICATION_SERVICE');
    }
  }

  /// 👆 Trata toque em notificação local
  /// 📱 Usuário tocou numa notificação que apareceu no dispositivo
  /// 🧭 Navega para tela apropriada baseado no payload
  /// 📦 Payload contém dados para determinar destino
  /// 🐛 Debug: Se não navegar, verificar conteúdo do payload
  void _onNotificationTapped(NotificationResponse response) {
    // ✅ Log da ação
    LoggerService.info('Notificação tocada: ${response.payload}', context: 'PASSENGER_NOTIFICATION_SERVICE');

    // 📦 Extrai payload para processamento
    final payload = response.payload ?? '';
    
    // 🧭 Roteamento simples baseado no conteúdo do payload
    if (payload.contains('carteira')) {
      // 💰 Navega para carteira/pagamentos
      AppNavigator.pushNamed('/carteira');
    } else if (payload.contains('gamificacao')) {
      // 🏆 Navega para gamificação/pontos
      AppNavigator.pushNamed('/gamificacao');
    } else {
      // 🏠 Navega para tela principal como fallback
      AppNavigator.pushNamed('/mainNavigation');
    }
  }

  /// 🔔 Mostra notificação local nativa
  /// 📝 Parâmetros: título, corpo obrigatórios; payload, canal opcionais
  /// 📱 Usa configurações específicas do canal escolhido
  /// 🔊 Som e importância baseados no canal
  /// 🐛 Debug: Se não aparecer, verificar permissões e canais
  Future<void> _showLocalNotification({
    required String title, // 📝 Título da notificação
    required String body, // 📄 Texto principal
    String? payload, // 📦 Dados para processamento ao tocar
    String channelId = 'general_channel', // 🛎️ Canal específico ou geral
  }) async {
    // 🤖 Configurações específicas do Android
    final androidDetails = AndroidNotificationDetails(
      channelId, // 🛎️ ID do canal
      _getChannelName(channelId), // 📝 Nome amigável do canal
      channelDescription: _getChannelDescription(channelId), // 📄 Descrição do canal
      importance: Importance.high, // 📊 Alta importância
      priority: Priority.high, // 🔝 Alta prioridade na lista
    );

    // 🍎 Configurações específicas do iOS
    const iosDetails = DarwinNotificationDetails();

    // 🔧 Configurações combinadas
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // 🔔 Mostra a notificação
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // 🆔 ID único baseado em timestamp
      title, // 📝 Título
      body, // 📄 Corpo
      details, // 🔧 Configurações
      payload: payload, // 📦 Dados para callback
    );
  }

  /// 📝 Obtém nome amigável do canal
  /// 🔄 Retorna: String legível para o usuário
  /// 🎯 Usado nas configurações de notificação do Android
  String _getChannelName(String channelId) {
    switch (channelId) {
      case 'driver_channel':
        return 'Motorista'; // 👨‍✈️ Canal do motorista
      case 'ride_channel':
        return 'Corrida'; // 🚗 Canal da corrida
      case 'payment_channel':
        return 'Pagamento'; // 💳 Canal de pagamentos
      default:
        return 'Geral'; // 📢 Canal geral
    }
  }

  /// 📄 Obtém descrição detalhada do canal
  /// 🔄 Retorna: String explicativa sobre o que aparece no canal
  /// 🎯 Usado nas configurações de notificação do Android
  String _getChannelDescription(String channelId) {
    switch (channelId) {
      case 'driver_channel':
        return 'Notificações relacionadas ao motorista'; // 👨‍✈️ Sobre o motorista
      case 'ride_channel':
        return 'Notificações de status da corrida'; // 🚗 Status da corrida
      case 'payment_channel':
        return 'Notificações de pagamento'; // 💳 Questões financeiras
      default:
        return 'Notificações gerais do Vello'; // 📢 Notificações diversas
    }
  }

  /// 🔔 Método público para mostrar notificação
  /// 🎯 Interface externa para outros serviços mostrarem notificações
  /// 📝 Wrapper para _showLocalNotification com mesmos parâmetros
  /// 💡 Use este método ao invés do privado em outros serviços
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = 'general_channel',
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      payload: payload,
      channelId: channelId,
    );
  }

  /// 🧹 Cancela todas as notificações pendentes
  /// 🗑️ Remove notificações da barra de status
  /// 🎯 Usado em: Logout, limpeza de estado, reset do app
  /// 🐛 Debug: Barra de notificações deve ficar limpa após chamada
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// 🧹 Dispose do serviço
  /// 📡 Desinscreve de todos os tópicos FCM
  /// 🔋 Importante para liberar recursos
  /// 🎯 Chame quando usuário deslogar ou app for destruído
  /// 🐛 Debug: Logs confirmam desinscri​ção dos tópicos
  Future<void> dispose() async {
    final user = _auth.currentUser;
    if (user != null) {
      // 📡 Remove inscrição dos tópicos
      await _firebaseMessaging.unsubscribeFromTopic('passengers');
      await _firebaseMessaging.unsubscribeFromTopic('passenger_${user.uid}');
    }
  }
}