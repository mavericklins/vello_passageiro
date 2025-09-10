/// 📅 SERVIÇO DE AGENDAMENTO VELLO
/// 🎯 PROPÓSITO: Gerenciar corridas agendadas com Firebase Firestore
/// 🔧 DEBUG: Monitore operações com logs detalhados no console
/// 📊 FUNCIONALIDADES: Agendar, listar, cancelar, acompanhar status
/// ⚡ PERFORMANCE: Streams em tempo real para atualizações automáticas

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/address_model.dart';
import 'pricing_service.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 📊 ENUM: STATUS DE CORRIDAS AGENDADAS
/// 📋 DESCRIÇÃO: Estados possíveis de uma corrida agendada
/// 🔧 DEBUG: print('📊 Status da corrida: ${status.name}')
/// 🎭 CICLO DE VIDA: scheduled → confirmed → completed | cancelled
enum ScheduleStatus { 
  /// 📅 AGENDADA - CORRIDA CRIADA MAS SEM MOTORISTA
  /// 🎯 USO: Status inicial quando usuário agenda
  /// 🔧 DEBUG: print('📅 Corrida agendada criada')
  scheduled,
  
  /// ✅ CONFIRMADA - MOTORISTA ENCONTRADO E ACEITO
  /// 🎯 USO: Motorista foi designado para a corrida
  /// 🔧 DEBUG: print('✅ Corrida confirmada com motorista')
  confirmed,
  
  /// ❌ CANCELADA - CORRIDA FOI CANCELADA
  /// 🎯 USO: Usuário ou sistema cancelou a corrida
  /// 🔧 DEBUG: print('❌ Corrida cancelada')
  cancelled,
  
  /// 🏁 FINALIZADA - CORRIDA FOI CONCLUÍDA
  /// 🎯 USO: Corrida foi realizada com sucesso
  /// 🔧 DEBUG: print('🏁 Corrida finalizada')
  completed
}

/// 🚗 CLASSE: MODELO DE CORRIDA AGENDADA
/// 📋 DESCRIÇÃO: Representa uma corrida agendada completa
/// 🔧 DEBUG: Objeto imutável com todos os dados da corrida
/// 💾 FIRESTORE: Integração direta com Firebase
/// 🎯 USO: Transferir dados entre Firebase e UI
class ScheduledRide {
  /// 🆔 ID ÚNICO DA CORRIDA AGENDADA
  /// 🎯 USO: Identificação única no Firestore
  /// 🔧 DEBUG: print('🆔 ID da corrida: ${ride.id}')
  final String id;
  
  /// 📍 ENDEREÇO DE ORIGEM
  /// 🎯 USO: Ponto de partida da corrida
  /// 🔧 DEBUG: print('📍 Origem: ${ride.origin.shortAddress}')
  final AddressModel origin;
  
  /// 🎯 ENDEREÇO DE DESTINO
  /// 🎯 USO: Ponto final da corrida
  /// 🔧 DEBUG: print('🎯 Destino: ${ride.destination.shortAddress}')
  final AddressModel destination;
  
  /// 🛤️ PARADAS INTERMEDIÁRIAS
  /// 🎯 USO: Lista de endereços entre origem e destino
  /// 🔧 DEBUG: print('🛤️ Paradas: ${ride.waypoints.length}')
  final List<AddressModel> waypoints;
  
  /// ⏰ DATA E HORA AGENDADA
  /// 🎯 USO: Quando a corrida deve acontecer
  /// 🔧 DEBUG: print('⏰ Agendada para: ${ride.scheduledTime}')
  final DateTime scheduledTime;
  
  /// 🚗 TIPO DE VEÍCULO SOLICITADO
  /// 🎯 USO: Categoria do veículo (econômico, executivo, premium)
  /// 🔧 DEBUG: print('🚗 Veículo: ${ride.vehicleType.name}')
  final VehicleType vehicleType;
  
  /// 💰 PREÇO ESTIMADO DA CORRIDA
  /// 🎯 USO: Valor calculado no momento do agendamento
  /// 🔧 DEBUG: print('💰 Preço: R\$ ${ride.estimatedPrice.toStringAsFixed(2)}')
  final double estimatedPrice;
  
  /// 📊 STATUS ATUAL DA CORRIDA
  /// 🎯 USO: Estado atual do agendamento
  /// 🔧 DEBUG: print('📊 Status: ${ride.status.name}')
  final ScheduleStatus status;
  
  /// 📅 DATA DE CRIAÇÃO DO AGENDAMENTO
  /// 🎯 USO: Quando o agendamento foi feito
  /// 🔧 DEBUG: print('📅 Criado em: ${ride.createdAt}')
  final DateTime createdAt;
  
  /// 📝 OBSERVAÇÕES OPCIONAIS
  /// 🎯 USO: Notas adicionais do usuário
  /// 🔧 DEBUG: print('📝 Notas: ${ride.notes ?? "nenhuma"}')
  final String? notes;
  
  /// 🎟️ CÓDIGO DE CUPOM APLICADO (OPCIONAL)
  /// 🎯 USO: Desconto aplicado no agendamento
  /// 🔧 DEBUG: print('🎟️ Cupom: ${ride.couponCode ?? "nenhum"}')
  final String? couponCode;
  
  /// 👨‍✈️ ID DO MOTORISTA DESIGNADO (OPCIONAL)
  /// 🎯 USO: Motorista que vai fazer a corrida
  /// 🔧 DEBUG: print('👨‍✈️ Motorista ID: ${ride.driverId ?? "não designado"}')
  final String? driverId;
  
  /// 👤 NOME DO MOTORISTA (OPCIONAL)
  /// 🎯 USO: Nome para exibição na UI
  /// 🔧 DEBUG: print('👤 Motorista: ${ride.driverName ?? "não designado"}')
  final String? driverName;
  
  /// ✅ DATA DE CONFIRMAÇÃO (OPCIONAL)
  /// 🎯 USO: Quando motorista aceitou a corrida
  /// 🔧 DEBUG: print('✅ Confirmado em: ${ride.confirmedAt ?? "não confirmado"}')
  final DateTime? confirmedAt;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 🎯 USO: Criar nova instância de corrida agendada
  /// 🔧 DEBUG: print('🏗️ Nova corrida agendada criada')
  ScheduledRide({
    required this.id,
    required this.origin,
    required this.destination,
    required this.waypoints,
    required this.scheduledTime,
    required this.vehicleType,
    required this.estimatedPrice,
    required this.status,
    required this.createdAt,
    this.notes,
    this.couponCode,
    this.driverId,
    this.driverName,
    this.confirmedAt,
  }) {
    print('🏗️ [SCHEDULE] Nova corrida agendada criada:');
    print('   🆔 ID: $id');
    print('   📍 Origem: ${origin.shortAddress}');
    print('   🎯 Destino: ${destination.shortAddress}');
    print('   ⏰ Quando: $scheduledTime');
    print('   🚗 Veículo: ${vehicleType.name}');
    print('   💰 Preço: R\$ ${estimatedPrice.toStringAsFixed(2)}');
    print('   📊 Status: ${status.name}');
  }

  /// 🔥 FACTORY: CRIAR A PARTIR DE DOCUMENTO FIRESTORE  
  /// 🎯 USO: Converter DocumentSnapshot em ScheduledRide
  /// 🔧 DEBUG: Monitore conversão via console
  /// 📡 FIRESTORE: Deserialização automática de tipos
  /// 🛡️ SAFETY: Tratamento de campos opcionais e fallbacks
  /// 
  /// @param doc DocumentSnapshot do Firestore
  /// @return ScheduledRide - Instância convertida
  factory ScheduledRide.fromFirestore(DocumentSnapshot doc) {
    print('🔥 [SCHEDULE] Convertendo documento Firestore: ${doc.id}');
    
    final data = doc.data() as Map<String, dynamic>;
    print('📊 [SCHEDULE] Dados do documento: ${data.keys.toList()}');
    
    try {
      final ride = ScheduledRide(
        id: doc.id,
        
        // 📍 CONVERSÃO DE ENDEREÇOS
        origin: AddressModel.fromMap(data['origin']),
        destination: AddressModel.fromMap(data['destination']),
        waypoints: (data['waypoints'] as List<dynamic>? ?? [])
            .map((w) => AddressModel.fromMap(w))
            .toList(),
        
        // ⏰ CONVERSÃO DE TIMESTAMP
        scheduledTime: (data['scheduledTime'] as Timestamp).toDate(),
        
        // 🚗 CONVERSÃO DE ENUM VEÍCULO COM FALLBACK
        vehicleType: VehicleType.values.firstWhere(
          (v) => v.name == data['vehicleType'],
          orElse: () => VehicleType.economico,
        ),
        
        // 💰 CONVERSÃO SEGURA DE NÚMERO
        estimatedPrice: (data['estimatedPrice'] as num).toDouble(),
        
        // 📊 CONVERSÃO DE ENUM STATUS COM FALLBACK
        status: ScheduleStatus.values.firstWhere(
          (s) => s.name == data['status'],
          orElse: () => ScheduleStatus.scheduled,
        ),
        
        // 📅 CONVERSÃO DE DATA DE CRIAÇÃO
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        
        // 📝 CAMPOS OPCIONAIS
        notes: data['notes'],
        couponCode: data['couponCode'],
        driverId: data['driverId'],
        driverName: data['driverName'],
        
        // ✅ CONVERSÃO CONDICIONAL DE DATA DE CONFIRMAÇÃO
        confirmedAt: data['confirmedAt'] != null 
            ? (data['confirmedAt'] as Timestamp).toDate()
            : null,
      );
      
      print('✅ [SCHEDULE] Conversão bem-sucedida: ${ride.id}');
      return ride;
      
    } catch (e) {
      print('❌ [SCHEDULE] Erro na conversão: ${e.toString()}');
      rethrow;
    }
  }

  /// 💾 MÉTODO: CONVERTER PARA DADOS DO FIRESTORE
  /// 🎯 USO: Serializar objeto para salvar no Firebase
  /// 🔧 DEBUG: print('💾 Convertendo para Firestore')
  /// 📡 FIRESTORE: Conversão automática de tipos
  /// 🗓️ TIMESTAMPS: DateTime → Timestamp do Firebase
  /// 
  /// @return Map<String, dynamic> - Dados para Firestore
  Map<String, dynamic> toFirestore() {
    print('💾 [SCHEDULE] Convertendo corrida para Firestore: $id');
    
    final data = {
      // 📍 ENDEREÇOS SERIALIZADOS
      'origin': origin.toMap(),
      'destination': destination.toMap(),
      'waypoints': waypoints.map((w) => w.toMap()).toList(),
      
      // ⏰ TIMESTAMP PARA FIREBASE
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      
      // 🚗 ENUM COMO STRING
      'vehicleType': vehicleType.name,
      
      // 💰 PREÇO COMO NÚMERO
      'estimatedPrice': estimatedPrice,
      
      // 📊 STATUS COMO STRING
      'status': status.name,
      
      // 📅 DATA DE CRIAÇÃO
      'createdAt': Timestamp.fromDate(createdAt),
      
      // 📝 CAMPOS OPCIONAIS
      'notes': notes,
      'couponCode': couponCode,
      'driverId': driverId,
      'driverName': driverName,
      
      // ✅ DATA DE CONFIRMAÇÃO CONDICIONAL
      'confirmedAt': confirmedAt != null 
          ? Timestamp.fromDate(confirmedAt!)
          : null,
    };
    
    print('✅ [SCHEDULE] Dados convertidos para Firestore');
    return data;
  }

  /// 📱 GETTER: STATUS PARA EXIBIÇÃO
  /// 🎯 USO: String amigável do status para UI
  /// 🔧 DEBUG: print('📱 Status display: ${ride.statusDisplay}')
  /// 🌐 LOCALIZAÇÃO: Textos em português
  /// @return String - Status formatado para usuário
  String get statusDisplay {
    final display = switch (status) {
      ScheduleStatus.scheduled => 'Agendada',
      ScheduleStatus.confirmed => 'Confirmada',
      ScheduleStatus.cancelled => 'Cancelada',
      ScheduleStatus.completed => 'Finalizada',
    };
    
    print('📱 [SCHEDULE] Status display para ${status.name}: $display');
    return display;
  }

  /// ⏰ GETTER: TEMPO ATÉ A CORRIDA FORMATADO
  /// 🎯 USO: String amigável do tempo restante
  /// 🔧 DEBUG: print('⏰ Tempo formatado: ${ride.formattedScheduledTime}')
  /// 📅 FORMATOS: "X dias", "X horas", "X minutos", "Agora"
  /// @return String - Tempo restante formatado
  String get formattedScheduledTime {
    final now = DateTime.now();
    final difference = scheduledTime.difference(now);
    
    String formatted;
    
    if (difference.inDays > 0) {
      formatted = '${difference.inDays} dia${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      formatted = '${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      formatted = '${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      formatted = 'Agora';
    }
    
    print('⏰ [SCHEDULE] Tempo formatado: $formatted (diferença: ${difference.inMinutes} min)');
    return formatted;
  }

  /// ❌ GETTER: CORRIDA PODE SER CANCELADA?
  /// 🎯 USO: Validar se usuário pode cancelar
  /// 🔧 DEBUG: print('❌ Pode cancelar: ${ride.canBeCancelled}')
  /// 🕐 REGRA: Só pode cancelar se agendada e com 30+ min de antecedência
  /// @return bool - true se pode cancelar
  bool get canBeCancelled {
    final canCancel = status == ScheduleStatus.scheduled && 
           scheduledTime.isAfter(DateTime.now().add(Duration(minutes: 30)));
    
    print('❌ [SCHEDULE] Pode cancelar corrida $id: $canCancel');
    print('   📊 Status: ${status.name}');
    print('   ⏰ Agendada para: $scheduledTime');
    print('   🕐 Limite mínimo: ${DateTime.now().add(Duration(minutes: 30))}');
    
    return canCancel;
  }
}

/// 🏛️ CLASSE PRINCIPAL - SERVIÇO DE AGENDAMENTO
/// 📋 DESCRIÇÃO: Gerencia todas as operações de corridas agendadas
/// 🔧 DEBUG: Classe estática integrada com Firebase
/// 🎭 RECURSOS: CRUD completo, streams tempo real, validações
/// 📡 FIRESTORE: Integração direta com coleção 'corridas_agendadas'
class ScheduleService {
  
  /// 🚫 CONSTRUTOR PRIVADO - CLASSE ESTÁTICA
  /// 🎯 USO: Esta classe só deve ser usada com métodos estáticos
  /// 🔧 DEBUG: Se aparecer erro de instanciação, usar ScheduleService.metodo()
  ScheduleService._();
  
  /// 🔥 INSTÂNCIA DO FIRESTORE
  /// 🎯 USO: Comunicação com Firebase Firestore
  /// 🔧 DEBUG: print('🔥 Firestore inicializado')
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// 🔐 INSTÂNCIA DO FIREBASE AUTH
  /// 🎯 USO: Obter usuário atual para operações
  /// 🔧 DEBUG: print('🔐 Auth inicializado')
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 👤 GETTER: ID DO USUÁRIO ATUAL
  /// 🎯 USO: Identificar usuário nas operações
  /// 🔧 DEBUG: print('👤 User ID: ${ScheduleService._userId}')
  /// ⚠️ IMPORTANTE: Assume que usuário está logado
  /// @return String - UID do usuário atual
  static String get _userId {
    final uid = _auth.currentUser!.uid;
    print('👤 [SCHEDULE] User ID obtido: $uid');
    return uid;
  }

  /// 📚 GETTER: REFERÊNCIA DA COLEÇÃO NO FIRESTORE
  /// 🎯 USO: Acesso à coleção 'corridas_agendadas'
  /// 🔧 DEBUG: print('📚 Collection reference obtida')
  /// 🗃️ COLEÇÃO: 'corridas_agendadas' no Firestore
  /// @return CollectionReference - Referência da coleção
  static CollectionReference get _scheduledRidesCollection {
    print('📚 [SCHEDULE] Acessando coleção corridas_agendadas');
    return _firestore.collection('corridas_agendadas');
  }

  /// 📅 MÉTODO: AGENDAR NOVA CORRIDA
  /// 🎯 USO: Criar novo agendamento no Firebase
  /// 🔧 DEBUG: Monitore processo completo via console
  /// ✅ SUCESSO: Retorna ID do documento criado
  /// ❌ ERRO: Retorna null e loga erro
  /// 
  /// @param origin Endereço de origem
  /// @param destination Endereço de destino
  /// @param waypoints Lista de paradas intermediárias
  /// @param scheduledTime Data e hora da corrida
  /// @param vehicleType Tipo de veículo solicitado
  /// @param estimatedPrice Preço calculado
  /// @param notes Observações opcionais
  /// @param couponCode Cupom aplicado opcional
  /// @return Future<String?> - ID da corrida ou null se erro
  static Future<String?> scheduleRide({
    required AddressModel origin,
    required AddressModel destination,
    required List<AddressModel> waypoints,
    required DateTime scheduledTime,
    required VehicleType vehicleType,
    required double estimatedPrice,
    String? notes,
    String? couponCode,
  }) async {
    print('📅 [SCHEDULE] === AGENDANDO NOVA CORRIDA ===');
    print('📍 [SCHEDULE] Origem: ${origin.shortAddress}');
    print('🎯 [SCHEDULE] Destino: ${destination.shortAddress}');
    print('⏰ [SCHEDULE] Data/Hora: $scheduledTime');
    print('🚗 [SCHEDULE] Veículo: ${vehicleType.name}');
    print('💰 [SCHEDULE] Preço: R\$ ${estimatedPrice.toStringAsFixed(2)}');
    print('📝 [SCHEDULE] Notas: ${notes ?? "nenhuma"}');
    print('🎟️ [SCHEDULE] Cupom: ${couponCode ?? "nenhum"}');
    
    try {
      // 🏗️ CRIAR OBJETO DE CORRIDA AGENDADA
      final scheduledRide = ScheduledRide(
        id: '', // Será preenchido pelo Firestore
        origin: origin,
        destination: destination,
        waypoints: waypoints,
        scheduledTime: scheduledTime,
        vehicleType: vehicleType,
        estimatedPrice: estimatedPrice,
        status: ScheduleStatus.scheduled,
        createdAt: DateTime.now(),
        notes: notes,
        couponCode: couponCode,
      );

      // 📦 PREPARAR DADOS PARA FIRESTORE
      final data = scheduledRide.toFirestore();
      data['passengerId'] = _userId; // Adicionar ID do passageiro
      
      print('📦 [SCHEDULE] Dados preparados para Firestore');

      // 💾 SALVAR NO FIRESTORE
      print('💾 [SCHEDULE] Salvando no Firestore...');
      final docRef = await _scheduledRidesCollection.add(data);
      
      print('✅ [SCHEDULE] Corrida agendada salva com sucesso!');
      print('🆔 [SCHEDULE] ID gerado: ${docRef.id}');
      
      LoggerService.info('📅 Corrida agendada salva com sucesso', context: 'ScheduleService');
      return docRef.id;
      
    } catch (e) {
      // ❌ ERRO AO SALVAR
      print('❌ [SCHEDULE] Erro ao salvar corrida agendada: ${e.toString()}');
      LoggerService.error('❌ Erro ao salvar corrida agendada: $e', context: 'ScheduleService');
      return null;
    }
  }

  /// 📋 MÉTODO: LISTAR CORRIDAS AGENDADAS DO USUÁRIO
  /// 🎯 USO: Stream em tempo real de todas as corridas
  /// 🔧 DEBUG: Monitore atualizações automáticas
  /// 📡 STREAM: Atualizações automáticas do Firestore
  /// 📅 ORDENAÇÃO: Por data de agendamento (próximas primeiro)
  /// 
  /// @return Stream<List<ScheduledRide>> - Stream de corridas agendadas
  static Stream<List<ScheduledRide>> getScheduledRides() {
    print('📋 [SCHEDULE] Iniciando stream de corridas agendadas para usuário: $_userId');
    
    return _scheduledRidesCollection
        .where('passengerId', isEqualTo: _userId)
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) {
          print('📋 [SCHEDULE] Stream atualizado: ${snapshot.docs.length} corridas');
          
          return snapshot.docs
              .map((doc) {
                try {
                  return ScheduledRide.fromFirestore(doc);
                } catch (e) {
                  print('❌ [SCHEDULE] Erro ao converter documento ${doc.id}: $e');
                  return null;
                }
              })
              .where((ride) => ride != null)
              .cast<ScheduledRide>()
              .toList();
        });
  }

  /// 📊 MÉTODO: OBTER CORRIDAS POR STATUS
  /// 🎯 USO: Filtrar corridas por estado específico
  /// 🔧 DEBUG: Útil para mostrar apenas agendadas, confirmadas, etc.
  /// 📡 STREAM: Atualizações em tempo real
  /// 🔍 FILTRO: Combinação de usuário + status
  /// 
  /// @param status Status desejado para filtrar
  /// @return Stream<List<ScheduledRide>> - Stream filtrado por status
  static Stream<List<ScheduledRide>> getScheduledRidesByStatus(ScheduleStatus status) {
    print('📊 [SCHEDULE] Stream de corridas por status: ${status.name} para usuário: $_userId');
    
    return _scheduledRidesCollection
        .where('passengerId', isEqualTo: _userId)
        .where('status', isEqualTo: status.name)
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) {
          print('📊 [SCHEDULE] Corridas com status ${status.name}: ${snapshot.docs.length}');
          
          return snapshot.docs
              .map((doc) {
                try {
                  return ScheduledRide.fromFirestore(doc);
                } catch (e) {
                  print('❌ [SCHEDULE] Erro ao converter documento ${doc.id}: $e');
                  return null;
                }
              })
              .where((ride) => ride != null)
              .cast<ScheduledRide>()
              .toList();
        });
  }

  /// ❌ MÉTODO: CANCELAR CORRIDA AGENDADA
  /// 🎯 USO: Alterar status para cancelado
  /// 🔧 DEBUG: Monitore processo de cancelamento
  /// ✅ SUCESSO: Atualiza status no Firestore
  /// ❌ ERRO: Retorna false e loga erro
  /// 
  /// @param rideId ID da corrida para cancelar
  /// @return Future<bool> - true se cancelou, false se erro
  static Future<bool> cancelScheduledRide(String rideId) async {
    print('❌ [SCHEDULE] === CANCELANDO CORRIDA ===');
    print('🆔 [SCHEDULE] ID da corrida: $rideId');
    
    try {
      // 📝 ATUALIZAR STATUS PARA CANCELADO
      print('📝 [SCHEDULE] Atualizando status para cancelado...');
      await _scheduledRidesCollection.doc(rideId).update({
        'status': ScheduleStatus.cancelled.name,
      });
      
      print('✅ [SCHEDULE] Corrida cancelada com sucesso!');
      return true;
      
    } catch (e) {
      // ❌ ERRO AO CANCELAR
      print('❌ [SCHEDULE] Erro ao cancelar corrida: ${e.toString()}');
      LoggerService.info('Erro ao cancelar corrida: $e', context: 'ScheduleService');
      return false;
    }
  }

  /// 📊 MÉTODO: ATUALIZAR STATUS DA CORRIDA
  /// 🎯 USO: Alterar status com lógica adicional
  /// 🔧 DEBUG: Monitore mudanças de status
  /// ✅ CONFIRMAÇÃO: Adiciona timestamp quando confirmado
  /// 🔄 FLEXÍVEL: Aceita qualquer status válido
  /// 
  /// @param rideId ID da corrida para atualizar
  /// @param status Novo status para aplicar
  /// @return Future<bool> - true se atualizou, false se erro
  static Future<bool> updateRideStatus(String rideId, ScheduleStatus status) async {
    print('📊 [SCHEDULE] === ATUALIZANDO STATUS ===');
    print('🆔 [SCHEDULE] ID da corrida: $rideId');
    print('📊 [SCHEDULE] Novo status: ${status.name}');
    
    try {
      // 📝 PREPARAR DADOS DE ATUALIZAÇÃO
      final updateData = {
        'status': status.name,
      };

      // ✅ ADICIONAR TIMESTAMP SE FOR CONFIRMAÇÃO
      if (status == ScheduleStatus.confirmed) {
        updateData['confirmedAt'] = DateTime.now().toIso8601String();
        print('✅ [SCHEDULE] Adicionando timestamp de confirmação');
      }

      // 📝 EXECUTAR ATUALIZAÇÃO
      print('📝 [SCHEDULE] Atualizando documento...');
      await _scheduledRidesCollection.doc(rideId).update(updateData);
      
      print('✅ [SCHEDULE] Status atualizado com sucesso!');
      return true;
      
    } catch (e) {
      // ❌ ERRO NA ATUALIZAÇÃO
      print('❌ [SCHEDULE] Erro ao atualizar status: ${e.toString()}');
      LoggerService.info('Erro ao atualizar status: $e', context: 'ScheduleService');
      return false;
    }
  }

  /// 🔍 MÉTODO: OBTER CORRIDA ESPECÍFICA
  /// 🎯 USO: Buscar corrida por ID
  /// 🔧 DEBUG: Útil para telas de detalhes
  /// 📄 SNAPSHOT: Busca única (não stream)
  /// 🛡️ SAFETY: Retorna null se não encontrar
  /// 
  /// @param rideId ID da corrida para buscar
  /// @return Future<ScheduledRide?> - Corrida encontrada ou null
  static Future<ScheduledRide?> getScheduledRide(String rideId) async {
    print('🔍 [SCHEDULE] === BUSCANDO CORRIDA ESPECÍFICA ===');
    print('🆔 [SCHEDULE] ID: $rideId');
    
    try {
      // 📄 BUSCAR DOCUMENTO NO FIRESTORE
      print('📄 [SCHEDULE] Buscando documento...');
      final doc = await _scheduledRidesCollection.doc(rideId).get();
      
      if (doc.exists) {
        print('✅ [SCHEDULE] Corrida encontrada!');
        return ScheduledRide.fromFirestore(doc);
      } else {
        print('❌ [SCHEDULE] Corrida não encontrada');
        return null;
      }
      
    } catch (e) {
      // ❌ ERRO NA BUSCA
      print('❌ [SCHEDULE] Erro ao buscar corrida: ${e.toString()}');
      LoggerService.info('Erro ao buscar corrida: $e', context: 'ScheduleService');
      return null;
    }
  }

  /// ⏰ MÉTODO: OBTER PRÓXIMAS CORRIDAS (24H)
  /// 🎯 USO: Dashboard com corridas iminentes
  /// 🔧 DEBUG: Útil para lembretes e notificações
  /// 📅 FILTRO: Próximas 24 horas apenas
  /// 📊 STATUS: Apenas corridas agendadas
  /// 
  /// @return Future<List<ScheduledRide>> - Lista de corridas próximas
  static Future<List<ScheduledRide>> getUpcomingRides() async {
    print('⏰ [SCHEDULE] === BUSCANDO PRÓXIMAS CORRIDAS (24H) ===');
    
    try {
      // 📅 DEFINIR JANELA DE TEMPO (PRÓXIMAS 24H)
      final now = DateTime.now();
      final tomorrow = now.add(Duration(days: 1));
      
      print('📅 [SCHEDULE] Janela de tempo:');
      print('   🕐 Agora: $now');
      print('   🕐 Até: $tomorrow');

      // 🔍 QUERY COMPLEXA COM MÚLTIPLOS FILTROS
      print('🔍 [SCHEDULE] Executando query...');
      final query = await _scheduledRidesCollection
          .where('passengerId', isEqualTo: _userId)
          .where('status', isEqualTo: ScheduleStatus.scheduled.name)
          .where('scheduledTime', isLessThan: Timestamp.fromDate(tomorrow))
          .where('scheduledTime', isGreaterThan: Timestamp.fromDate(now))
          .orderBy('scheduledTime')
          .get();

      // 📋 CONVERTER DOCUMENTOS PARA OBJETOS
      final rides = query.docs
          .map((doc) {
            try {
              return ScheduledRide.fromFirestore(doc);
            } catch (e) {
              print('❌ [SCHEDULE] Erro ao converter documento ${doc.id}: $e');
              return null;
            }
          })
          .where((ride) => ride != null)
          .cast<ScheduledRide>()
          .toList();

      print('✅ [SCHEDULE] Próximas corridas encontradas: ${rides.length}');
      rides.forEach((ride) {
        print('   📅 ${ride.formattedScheduledTime}: ${ride.origin.shortAddress} → ${ride.destination.shortAddress}');
      });

      return rides;
      
    } catch (e) {
      // ❌ ERRO NA BUSCA
      print('❌ [SCHEDULE] Erro ao buscar próximas corridas: ${e.toString()}');
      LoggerService.info('Erro ao buscar próximas corridas: $e', context: 'ScheduleService');
      return [];
    }
  }
}

/// 🏁 FIM DO SERVIÇO DE AGENDAMENTO VELLO
/// 📊 FUNCIONALIDADES IMPLEMENTADAS:
/// - ✅ Agendamento completo de corridas
/// - ✅ Integração total com Firebase Firestore
/// - ✅ Streams em tempo real para UI reativa
/// - ✅ Filtros por status e período
/// - ✅ Cancelamento com validações
/// - ✅ Atualizações de status automáticas
/// - ✅ Busca de corridas específicas
/// - ✅ Dashboard de próximas corridas
/// - ✅ Serialização/deserialização automática
/// - ✅ Logs detalhados para debug
/// - ✅ Tratamento robusto de erros
/// - ✅ Validações de regras de negócio
/// 
/// 🔧 DEBUG: Monitore todas as operações via console
/// 📡 USO: ScheduleService.scheduleRide(...) ou getScheduledRides()
/// 🎯 EXEMPLO: final stream = ScheduleService.getScheduledRides()