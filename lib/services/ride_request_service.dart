import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// 🚗 Serviço de Solicitação de Corridas do Vello
/// 🎯 Gerencia todo o fluxo de solicitação e acompanhamento de corridas
/// 🔄 Singleton para evitar múltiplas instâncias ativas
/// 📱 Integração completa com Firebase para tempo real
/// 🐛 Debug: Logs detalhados de cada etapa do processo
class RideRequestService {
  /// 🔧 Instância singleton para controle centralizado
  /// 💡 Garante que apenas uma corrida pode estar ativa por vez
  static final RideRequestService _instance = RideRequestService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory RideRequestService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  RideRequestService._internal();

  /// 🔥 Instância do Firestore para operações de banco
  /// 📊 Core das operações de corrida em tempo real
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  /// 👤 Usado para obter dados do usuário atual
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 📊 Estado da solicitação atual
  /// 🆔 ID da corrida atualmente ativa
  /// 🎯 null = nenhuma corrida ativa
  /// 🐛 Debug: Verificar se não está null quando deveria ter corrida
  String? _currentRideId;
  
  /// 📡 Subscription para monitorar mudanças na corrida
  /// 🔄 Usado para cancelar monitoramento quando necessário
  /// 🔋 Importante para economizar recursos
  StreamSubscription<DocumentSnapshot>? _rideSubscription;

  // 📞 Callbacks para atualizações em tempo real
  /// 🔄 Callback executado quando status da corrida muda
  /// 📝 Parâmetros: rideId, status atual
  /// 🎯 Usado para: Atualizar UI, navegar entre telas
  Function(String rideId, String status)? onRideStatusUpdate;
  
  /// 👨‍✈️ Callback executado quando motorista é atribuído
  /// 📝 Parâmetro: Map com informações completas do motorista
  /// 🎯 Usado para: Mostrar dados do motorista, foto, avaliação
  Function(Map<String, dynamic> driverInfo)? onDriverAssigned;
  
  /// 📍 Callback executado quando localização do motorista atualiza
  /// 📝 Parâmetro: LatLng com coordenadas atuais
  /// 🎯 Usado para: Atualizar mapa, calcular tempo de chegada
  Function(LatLng driverLocation)? onDriverLocationUpdate;
  
  /// ❌ Callback executado quando ocorre erro na corrida
  /// 📝 Parâmetro: Mensagem de erro para o usuário
  /// 🎯 Usado para: Mostrar alertas, tratar falhas
  Function(String message)? onRideError;
  
  /// ✅ Callback executado quando corrida é finalizada
  /// 🎯 Usado para: Navegar para tela de avaliação, limpar estado
  Function()? onRideCompleted;

  /// 🚗 Solicita uma nova corrida APÓS confirmação do pagamento
  /// 📝 Parâmetros obrigatórios: origem, destino, coordenadas, preço, pagamento
  /// 📝 Parâmetros opcionais: paradas extras, corrida compartilhada
  /// 🔄 Retorna: ID da corrida criada ou null se erro
  /// 🐛 Debug: Se retorna null, verificar logs de erro detalhados
  /// 💰 IMPORTANTE: Só chame após confirmar pagamento - evita corridas não pagas
  Future<String?> requestRide({
    required String origem, // 📍 Endereço de origem formatado
    required String destino, // 📍 Endereço de destino formatado
    required LatLng origemCoords, // 📍 Coordenadas exatas da origem
    required LatLng destinoCoords, // 📍 Coordenadas exatas do destino
    required double estimatedFare, // 💰 Valor estimado da corrida
    required String paymentMethod, // 💳 Método de pagamento (cartão, pix, etc.)
    required String paymentTransactionId, // 🆔 ID da transação confirmada
    List<String>? additionalStops, // 📍 Endereços das paradas extras (opcional)
    List<LatLng>? additionalStopsCoords, // 📍 Coordenadas das paradas extras (opcional)
    bool isSharedRide = false, // 👥 Se é corrida compartilhada (padrão: false)
    int maxPassengers = 1, // 👤 Máximo de passageiros (padrão: 1)
  }) async {
    try {
      // 👤 Verifica se usuário está autenticado
      final user = _auth.currentUser;
      if (user == null) {
        // ❌ Usuário não logado - não pode solicitar corrida
        onRideError?.call('Usuário não autenticado');
        return null; // 🚫 Falha na autenticação
      }

      // 📏 Calcula distância total da corrida
      double totalDistance = _calculateDistance(origemCoords, destinoCoords);

      // 📍 Adiciona distância das paradas extras se existirem
      if (additionalStops != null && additionalStopsCoords != null) {
        LatLng currentPoint = origemCoords; // 🎯 Ponto atual para cálculo
        // 🔄 Loop pelas paradas extras
        for (final stop in additionalStopsCoords) {
          totalDistance += _calculateDistance(currentPoint, stop);
          currentPoint = stop; // 🔄 Atualiza ponto atual
        }
        // ➕ Adiciona distância da última parada ao destino final
        totalDistance += _calculateDistance(currentPoint, destinoCoords);
      }

      // 📊 Cria documento da corrida com todos os dados
      final rideData = {
        // 👤 Dados do passageiro
        'passageiroId': user.uid, // 🆔 ID único do usuário
        'passageiroNome': user.displayName ?? 'Usuário', // 📝 Nome para exibição
        'passageiroEmail': user.email, // 📧 Email para contato
        'passageiroTelefone': user.phoneNumber ?? '', // 📱 Telefone (pode estar vazio)

        // 📍 Dados de localização
        'origem': origem, // 📍 Endereço de origem formatado
        'destino': destino, // 📍 Endereço de destino formatado
        'origemLat': origemCoords.latitude, // 📍 Latitude da origem
        'origemLon': origemCoords.longitude, // 📍 Longitude da origem
        'destinoLat': destinoCoords.latitude, // 📍 Latitude do destino
        'destinoLon': destinoCoords.longitude, // 📍 Longitude do destino

        // 📍 Paradas extras (arrays vazios se não houver)
        'paradasExtras': additionalStops ?? [], // 📍 Lista de endereços das paradas
        'paradasExtrasCoords': additionalStopsCoords?.map((coord) => {
          'lat': coord.latitude, // 📍 Latitude da parada
          'lon': coord.longitude, // 📍 Longitude da parada
        }).toList() ?? [], // 📍 Lista de coordenadas das paradas

        // 🚗 Informações da corrida
        'distanciaEstimada': totalDistance, // 📏 Distância total em km
        'valorEstimado': estimatedFare, // 💰 Valor estimado da corrida
        'isCorridaCompartilhada': isSharedRide, // 👥 Se permite compartilhamento
        'maxPassageiros': maxPassengers, // 👤 Limite de passageiros

        // 💳 Dados de pagamento (CRÍTICO - apenas corridas pagas)
        'metodoPagamento': paymentMethod, // 💳 Como será pago
        'transacaoPagamentoId': paymentTransactionId, // 🆔 ID da transação confirmada
        'pagamentoConfirmado': true, // ✅ Flag indicando pagamento confirmado

        // 📊 Status e controle temporal
        'status': 'pendente', // 📊 Status inicial (pendente -> aceita -> iniciada -> em_andamento -> concluida)
        'criadaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp de criação
        'motoristaId': '', // 👨‍✈️ Será preenchido quando motorista aceitar
        'motoristasRejeitados': [], // 📋 Lista de motoristas que rejeitaram (para não ofertar novamente)

        // 🔧 Metadados técnicos
        'versaoApp': '1.0.0', // 📱 Versão do app para compatibilidade
        'plataforma': 'android', // 📱 Plataforma para estatísticas
      };

      // 💾 Salva no Firestore e obtém referência
      final docRef = await _firestore.collection('corridas').add(rideData);
      _currentRideId = docRef.id; // 🆔 Armazena ID da corrida atual

      // 📡 Inicia monitoramento em tempo real da corrida
      _startRideMonitoring(docRef.id);

      // 🔍 Busca motoristas disponíveis próximos
      await _findAvailableDrivers(origemCoords, estimatedFare, docRef.id);

      // ✅ Retorna ID da corrida criada com sucesso
      return docRef.id;
    } catch (e) {
      // ❌ Log de erro detalhado para debug
      LoggerService.info('Erro ao solicitar corrida: $e', context: 'RideRequestService');
      // 📢 Notifica callback de erro
      onRideError?.call('Erro ao solicitar corrida: $e');
      // 🚫 Retorna null indicando falha
      return null;
    }
  }

  /// 🔍 Busca motoristas disponíveis próximos
  /// 📝 Parâmetros: coordenadas de origem, valor da corrida, ID da corrida
  /// 🎯 Busca em raio de 10km e notifica os 5 mais próximos
  /// 🐛 Debug: Se não encontrar motoristas, verifica se há motoristas online
  /// ⏱️ Inicia timeout para busca estendida se necessário
  Future<void> _findAvailableDrivers(LatLng origin, double fare, String rideId) async {
    try {
      // 🔍 Query para buscar motoristas online e disponíveis
      final driversSnapshot = await _firestore
          .collection('motoristas')
          .where('status', isEqualTo: 'online') // 🟢 Apenas motoristas online
          .where('corridaAtiva', isEqualTo: null) // 🚫 Sem corrida ativa
          .get();

      // 📋 Lista de motoristas disponíveis com distância calculada
      final availableDrivers = <Map<String, dynamic>>[];

      // 🔄 Loop pelos motoristas encontrados
      for (final driverDoc in driversSnapshot.docs) {
        final driverData = driverDoc.data();
        final driverLocation = driverData['location']; // 📍 Localização do motorista

        if (driverLocation != null) {
          // 📍 Converte para coordenadas
          final driverCoords = LatLng(
            driverLocation['latitude'],
            driverLocation['longitude'],
          );

          // 📏 Calcula distância do motorista até origem
          final distance = _calculateDistance(origin, driverCoords);

          // 🎯 Motorista dentro do raio de 10km
          if (distance <= 10.0) {
            availableDrivers.add({
              'id': driverDoc.id, // 🆔 ID do motorista
              'data': driverData, // 📊 Dados completos do motorista
              'distance': distance, // 📏 Distância em km
            });
          }
        }
      }

      // 📊 Ordena motoristas por distância (mais próximos primeiro)
      availableDrivers.sort((a, b) => a['distance'].compareTo(b['distance']));

      // 🎯 Notifica os 5 motoristas mais próximos
      final driversToNotify = availableDrivers.take(5).toList();

      // 🚫 Verifica se encontrou motoristas
      if (driversToNotify.isEmpty) {
        // ❌ Nenhum motorista disponível - atualiza status
        await _updateRideStatus(rideId, 'sem_motoristas');
        // 📢 Notifica erro ao usuário
        onRideError?.call('Nenhum motorista disponível no momento');
        return; // 🚫 Sai da função
      }

      // 📢 Envia notificações para os motoristas selecionados
      for (final driver in driversToNotify) {
        await _notifyDriver(
          driverId: driver['id'],
          rideId: rideId,
          origin: origin,
          fare: fare,
          distance: driver['distance'],
        );
      }

      // ⏱️ Inicia timeout para buscar mais motoristas se necessário
      _startDriverSearchTimeout(rideId, origin, fare);

    } catch (e) {
      // ❌ Log de erro na busca de motoristas
      LoggerService.info('Erro ao buscar motoristas: $e', context: 'RideRequestService');
      // 📢 Notifica erro ao usuário
      onRideError?.call('Erro ao buscar motoristas disponíveis');
    }
  }

  /// 📢 Notifica um motorista sobre nova corrida disponível
  /// 📝 Parâmetros: ID do motorista, ID da corrida, origem, valor, distância
  /// 🎯 Cria notificação no Firestore para app do motorista
  /// 🔔 Em produção: integraria com FCM para push notifications
  /// 🐛 Debug: Verifique coleção 'notificacoes_motorista' no Firestore
  Future<void> _notifyDriver({
    required String driverId, // 👨‍✈️ ID único do motorista
    required String rideId, // 🚗 ID da corrida
    required LatLng origin, // 📍 Coordenadas de origem
    required double fare, // 💰 Valor da corrida
    required double distance, // 📏 Distância até o passageiro
  }) async {
    try {
      // 💾 Cria notificação no Firestore para o motorista
      await _firestore.collection('notificacoes_motorista').add({
        'motoristaId': driverId, // 👨‍✈️ Para qual motorista
        'corridaId': rideId, // 🚗 Qual corrida
        'tipo': 'nova_corrida', // 🏷️ Tipo da notificação
        'origem': origin, // 📍 Onde buscar o passageiro
        'valor': fare, // 💰 Quanto vai ganhar
        'distancia': distance, // 📏 Quão longe está
        'criadaEm': FieldValue.serverTimestamp(), // ⏰ Quando foi criada
        'lida': false, // 👁️ Se já foi visualizada
      });
    } catch (e) {
      // ❌ Log de erro na notificação
      LoggerService.info('Erro ao notificar motorista: $e', context: 'RideRequestService');
    }
  }

  /// ⏱️ Inicia timeout para buscar mais motoristas
  /// 🎯 Aguarda 2 minutos, se corrida ainda estiver pendente, busca em raio maior
  /// 💡 Estratégia: Primeiro tenta próximos, depois expande busca
  /// 🐛 Debug: Se timeout disparar, corrida não foi aceita rapidamente
  void _startDriverSearchTimeout(String rideId, LatLng origin, double fare) {
    // ⏱️ Timer de 2 minutos
    Timer(const Duration(minutes: 2), () async {
      // 🔍 Verifica se a corrida ainda está pendente
      final rideDoc = await _firestore.collection('corridas').doc(rideId).get();
      if (rideDoc.exists && rideDoc.data()!['status'] == 'pendente') {
        // 🔍 Busca motoristas em raio maior (15km) com valor aumentado
        await _findAvailableDriversExtended(origin, fare, rideId);
      }
    });
  }

  /// 🔍 Busca motoristas em raio estendido (15km)
  /// 💰 Aumenta valor da corrida em 20% para atrair motoristas
  /// 🎯 Última tentativa antes de cancelar por falta de motoristas
  /// 🐛 Debug: Se chegar aqui, demanda > oferta na região
  Future<void> _findAvailableDriversExtended(LatLng origin, double fare, String rideId) async {
    try {
      // 🔍 Busca TODOS os motoristas online (sem filtro de corrida ativa)
      final driversSnapshot = await _firestore
          .collection('motoristas')
          .where('status', isEqualTo: 'online') // 🟢 Apenas online
          .get();

      bool foundDrivers = false; // 🚩 Flag para controlar se encontrou algum

      // 🔄 Verifica cada motorista individualmente
      for (final driverDoc in driversSnapshot.docs) {
        final driverData = driverDoc.data();
        final driverLocation = driverData['location'];

        if (driverLocation != null) {
          // 📍 Converte coordenadas
          final driverCoords = LatLng(
            driverLocation['latitude'],
            driverLocation['longitude'],
          );

          // 📏 Calcula distância
          final distance = _calculateDistance(origin, driverCoords);

          // 🎯 Raio estendido de 15km
          if (distance <= 15.0) {
            // 📢 Notifica com valor aumentado (20% de bonus)
            await _notifyDriver(
              driverId: driverDoc.id,
              rideId: rideId,
              origin: origin,
              fare: fare * 1.2, // 💰 Aumenta 20% no valor
              distance: distance,
            );
            foundDrivers = true; // ✅ Encontrou pelo menos um
          }
        }
      }

      // 🚫 Se ainda não encontrou motoristas
      if (!foundDrivers) {
        // ❌ Cancela a corrida por falta de motoristas
        await _updateRideStatus(rideId, 'cancelada_sem_motoristas');
        // 📢 Notifica usuário da impossibilidade
        onRideError?.call('Não foi possível encontrar motoristas disponíveis');
      }
    } catch (e) {
      // ❌ Log de erro na busca estendida
      LoggerService.info('Erro na busca estendida: $e', context: 'RideRequestService');
    }
  }

  /// 📡 Inicia monitoramento em tempo real da corrida
  /// 🔄 Escuta mudanças no documento da corrida no Firestore
  /// 📞 Dispara callbacks apropriados para cada mudança de status
  /// 🐛 Debug: Se callbacks não dispararem, verificar conexão Firestore
  /// 🔋 Importante: Cancela subscription quando corrida termina
  void _startRideMonitoring(String rideId) {
    // 📡 Cria subscription para mudanças no documento
    _rideSubscription = _firestore
        .collection('corridas')
        .doc(rideId)
        .snapshots() // 🔄 Stream de mudanças em tempo real
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!; // 📊 Dados atualizados da corrida
        final status = data['status'] as String; // 📊 Status atual

        // 📞 Chama callback de atualização de status
        onRideStatusUpdate?.call(rideId, status);

        // 🔄 Switch para diferentes status da corrida
        switch (status) {
          case 'aceita':
            // ✅ Motorista aceitou a corrida
            _handleRideAccepted(data);
            break;
          case 'iniciada':
            // 🚀 Motorista chegou ao local de origem
            _handleRideStarted(data);
            break;
          case 'em_andamento':
            // 🚗 Corrida em andamento
            _handleRideInProgress(data);
            break;
          case 'concluida':
            // ✅ Corrida finalizada com sucesso
            _handleRideCompleted(data);
            break;
          case 'cancelada':
            // ❌ Corrida foi cancelada
            _handleRideCancelled(data);
            break;
        }
      }
    });
  }

  /// ✅ Manipula corrida aceita por motorista
  /// 🎯 Busca dados completos do motorista e inicia rastreamento
  /// 📞 Dispara callback com informações do motorista
  /// 🐛 Debug: Se callback não disparar, verificar se documento do motorista existe
  void _handleRideAccepted(Map<String, dynamic> rideData) {
    final driverId = rideData['motoristaId'] as String; // 👨‍✈️ ID do motorista

    // 🔍 Busca informações completas do motorista
    _firestore.collection('motoristas').doc(driverId).get().then((driverDoc) {
      if (driverDoc.exists) {
        // 📞 Chama callback com dados do motorista
        onDriverAssigned?.call(driverDoc.data()!);

        // 📍 Inicia monitoramento da localização do motorista
        _startDriverLocationMonitoring(driverId);
      }
    });
  }

  /// 🚀 Manipula corrida iniciada
  /// ℹ️ Motorista chegou ao local de origem e iniciou a corrida
  /// 🎯 Pode mostrar notificação ou atualizar UI
  /// 💡 Ponto para adicionar lógica específica quando corrida inicia
  void _handleRideStarted(Map<String, dynamic> rideData) {
    // 🚀 Motorista chegou ao local de origem
    // 💡 Aqui pode mostrar notificação ou atualizar UI
    // 🎯 Exemplo: "Seu motorista chegou!"
  }

  /// 🚗 Manipula corrida em andamento
  /// ℹ️ Passageiro embarcou e corrida está em movimento
  /// 📍 Continua monitorando localização do motorista
  /// 💡 Ponto para adicionar lógica durante o trajeto
  void _handleRideInProgress(Map<String, dynamic> rideData) {
    // 🚗 Corrida em andamento
    // 📍 Continua monitorando localização
    // 🎯 Exemplo: Mostrar progresso no mapa
  }

  /// ✅ Manipula corrida concluída
  /// 🧹 Para todos os monitoramentos
  /// 📞 Dispara callback de conclusão
  /// 🎯 Momento para navegar para tela de avaliação
  void _handleRideCompleted(Map<String, dynamic> rideData) {
    // 🛑 Para todos os monitoramentos ativos
    _stopMonitoring();
    // 📞 Notifica conclusão da corrida
    onRideCompleted?.call();
  }

  /// ❌ Manipula corrida cancelada
  /// 🧹 Para todos os monitoramentos
  /// 📞 Dispara callback de erro com motivo do cancelamento
  /// 🎯 Mostra motivo específico do cancelamento
  void _handleRideCancelled(Map<String, dynamic> rideData) {
    // 🛑 Para todos os monitoramentos
    _stopMonitoring();
    // 📝 Obtém motivo do cancelamento ou usa padrão
    final motivo = rideData['motivoCancelamento'] ?? 'Motivo não informado';
    // 📞 Notifica erro com motivo específico
    onRideError?.call('Corrida cancelada: $motivo');
  }

  /// 📍 Inicia monitoramento da localização do motorista
  /// 🔄 Escuta mudanças na localização em tempo real
  /// 📞 Dispara callback a cada atualização de posição
  /// 🎯 Usado para: Atualizar mapa, calcular ETA, mostrar progresso
  /// 🐛 Debug: Se localização não atualizar, verificar se motorista está enviando coordenadas
  void _startDriverLocationMonitoring(String driverId) {
    // 📡 Monitora documento do motorista para mudanças de localização
    _firestore
        .collection('motoristas')
        .doc(driverId)
        .snapshots() // 🔄 Stream de mudanças em tempo real
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        final location = data['location']; // 📍 Campo de localização

        if (location != null) {
          // 📍 Converte para coordenadas
          final driverLocation = LatLng(
            location['latitude'],
            location['longitude'],
          );
          // 📞 Chama callback com nova localização
          onDriverLocationUpdate?.call(driverLocation);
        }
      }
    });
  }

  /// ❌ Cancela a corrida atual
  /// 📝 Parâmetro: motivo do cancelamento
  /// 🔄 Retorna: true se cancelou com sucesso, false se erro
  /// 🐛 Debug: Se retorna false, verificar logs de erro
  /// 🧹 Para automaticamente todos os monitoramentos
  Future<bool> cancelRide(String reason) async {
    // 🔍 Verifica se há corrida ativa para cancelar
    if (_currentRideId == null) return false; // 🚫 Nenhuma corrida ativa

    try {
      // 📝 Atualiza documento da corrida com status de cancelamento
      await _firestore.collection('corridas').doc(_currentRideId).update({
        'status': 'cancelada', // 📊 Novo status
        'canceladaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp do cancelamento
        'motivoCancelamento': reason, // 📝 Motivo informado
        'canceladaPor': 'passageiro', // 👤 Quem cancelou
      });

      // 🧹 Para todos os monitoramentos
      _stopMonitoring();
      return true; // ✅ Cancelamento bem-sucedido
    } catch (e) {
      // ❌ Erro no cancelamento
      LoggerService.info('Erro ao cancelar corrida: $e', context: 'RideRequestService');
      return false; // 🚫 Falha no cancelamento
    }
  }

  /// ⭐ Avalia o motorista após corrida finalizada
  /// 📝 Parâmetros: ID da corrida, nota (1-5), comentário
  /// 🔄 Retorna: true se avaliou com sucesso, false se erro
  /// 🎯 Cria documento na coleção 'avaliacoes'
  /// 🐛 Debug: Verificar se documento foi criado com todos os campos
  Future<bool> rateDriver(String rideId, double rating, String comment) async {
    try {
      // 📝 Cria avaliação na coleção específica
      await _firestore.collection('avaliacoes').add({
        'corridaId': rideId, // 🚗 Qual corrida foi avaliada
        'passageiroId': _auth.currentUser?.uid, // 👤 Quem avaliou
        'motoristaId': '', // 👨‍✈️ Será preenchido com base na corrida
        'nota': rating, // ⭐ Nota de 1 a 5
        'comentario': comment, // 📝 Comentário opcional
        'tipo': 'passageiro_para_motorista', // 🏷️ Tipo da avaliação
        'criadaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp
      });

      return true; // ✅ Avaliação salva com sucesso
    } catch (e) {
      // ❌ Erro ao salvar avaliação
      LoggerService.info('Erro ao avaliar motorista: $e', context: 'RideRequestService');
      return false; // 🚫 Falha na avaliação
    }
  }

  /// 📊 Atualiza status da corrida
  /// 🔧 Método interno para mudanças de status
  /// 📝 Parâmetros: ID da corrida, novo status
  /// ⏰ Adiciona timestamp de atualização automaticamente
  Future<void> _updateRideStatus(String rideId, String status) async {
    await _firestore.collection('corridas').doc(rideId).update({
      'status': status, // 📊 Novo status
      'atualizadaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp da atualização
    });
  }

  /// 🛑 Para todos os monitoramentos ativos
  /// 🧹 Limpa estado interno e libera recursos
  /// 🔋 Importante para economizar bateria e memória
  /// 🐛 Debug: Sempre chame quando não precisar mais monitorar
  void _stopMonitoring() {
    // 🛑 Cancela subscription ativa
    _rideSubscription?.cancel();
    // 🧹 Limpa ID da corrida atual
    _currentRideId = null;
  }

  /// 📏 Calcula distância entre dois pontos em quilômetros
  /// 📝 Parâmetros: dois pontos LatLng
  /// 🔄 Retorna: distância em km (double)
  /// 🎯 Usado para: Calcular distância de corridas, buscar motoristas próximos
  /// 📐 Utiliza fórmula de Haversine via Geolocator
  double _calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    ) / 1000; // ➗ Converte metros para quilômetros
  }

  /// ⏱️ Estima tempo de chegada do motorista
  /// 📝 Parâmetros: localização do motorista, local de busca
  /// 🔄 Retorna: Duration com tempo estimado
  /// 🚗 Assume velocidade média de 25 km/h no trânsito urbano
  /// 🐛 Debug: Tempo real pode variar por trânsito, semáforos, etc.
  Duration estimateDriverArrival(LatLng driverLocation, LatLng pickupLocation) {
    // 📏 Calcula distância entre motorista e local de busca
    final distance = _calculateDistance(driverLocation, pickupLocation);
    // 🚗 Velocidade média assumida na cidade
    const averageSpeed = 25.0; // km/h velocidade média na cidade
    // ⏱️ Calcula tempo em horas
    final timeInHours = distance / averageSpeed;
    // 🔄 Converte para Duration em minutos
    return Duration(minutes: (timeInHours * 60).round());
  }

  /// 📋 Obtém histórico de corridas do usuário
  /// 📝 Parâmetro: limite de resultados (padrão: 20)
  /// 🔄 Retorna: Lista de Maps com dados das corridas
  /// 📅 Ordenado por data de criação (mais recentes primeiro)
  /// 🐛 Debug: Lista vazia = sem corridas ou usuário não autenticado
  Future<List<Map<String, dynamic>>> getRideHistory({int limit = 20}) async {
    try {
      // 👤 Verifica autenticação
      final user = _auth.currentUser;
      if (user == null) return []; // 🚫 Não autenticado

      // 📊 Query para buscar corridas do usuário
      final snapshot = await _firestore
          .collection('corridas')
          .where('passageiroId', isEqualTo: user.uid) // 👤 Apenas do usuário atual
          .orderBy('criadaEm', descending: true) // 📅 Mais recentes primeiro
          .limit(limit) // 🔢 Limita quantidade
          .get();

      // 🔄 Mapeia documentos para lista de Maps
      return snapshot.docs.map((doc) => {
        'id': doc.id, // 🆔 ID do documento
        ...doc.data(), // 📊 Espalha todos os dados da corrida
      }).toList();
    } catch (e) {
      // ❌ Erro ao buscar histórico
      LoggerService.info('Erro ao obter histórico: $e', context: 'RideRequestService');
      return []; // 📋 Lista vazia em caso de erro
    }
  }

  /// 🚗 Obtém corrida ativa do usuário (se houver)
  /// 🔄 Retorna: Map com dados da corrida ativa ou null
  /// 📊 Busca corridas com status: pendente, aceita, iniciada, em_andamento
  /// 🎯 Usado para: Verificar se usuário já tem corrida ativa, restaurar estado
  /// 🐛 Debug: null = sem corrida ativa, Map = corrida encontrada
  Future<Map<String, dynamic>?> getActiveRide() async {
    try {
      // 👤 Verifica autenticação
      final user = _auth.currentUser;
      if (user == null) return null; // 🚫 Não autenticado

      // 📊 Query para buscar corrida ativa
      final snapshot = await _firestore
          .collection('corridas')
          .where('passageiroId', isEqualTo: user.uid) // 👤 Do usuário atual
          .where('status', whereIn: ['pendente', 'aceita', 'iniciada', 'em_andamento']) // 📊 Status ativos
          .limit(1) // 🔢 Apenas uma corrida (deveria ser única)
          .get();

      // 🔍 Verifica se encontrou corrida ativa
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first; // 📄 Primeiro (e único) documento
        return {
          'id': doc.id, // 🆔 ID da corrida
          ...doc.data(), // 📊 Todos os dados da corrida
        };
      }

      return null; // 🚫 Nenhuma corrida ativa
    } catch (e) {
      // ❌ Erro ao buscar corrida ativa
      LoggerService.info('Erro ao obter corrida ativa: $e', context: 'RideRequestService');
      return null; // 🚫 Null em caso de erro
    }
  }

  // ========== 🔍 GETTERS ==========
  /// 🆔 Getter para ID da corrida atual
  /// 🔄 Retorna: ID da corrida ativa ou null
  /// 🎯 Usado para: Verificar se há corrida ativa, passar para outros métodos
  String? get currentRideId => _currentRideId;
}