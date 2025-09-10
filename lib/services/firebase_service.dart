import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/logger_service.dart';
import '../models/address_model.dart';

/// 🔥 Serviço Firebase do Vello
/// 🎯 Gerencia todas as operações do Firestore
/// 📊 Histórico, favoritos, preferências e agendamentos
/// 🔒 Singleton para evitar múltiplas conexões
/// 🐛 Debug: Logs detalhados de todas as operações
class FirebaseService {
  /// 🔒 Construtor privado para padrão singleton
  FirebaseService._();
  /// 🏭 Instância única compartilhada
  static final FirebaseService instance = FirebaseService._();

  /// 🔥 Instância do Firestore
  /// 📊 Core do banco de dados NoSQL
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 👤 UID do usuário atual autenticado
  /// 🔒 Getter privado com validação de autenticação
  /// 🚨 Throws StateError se usuário não está logado
  /// 🐛 Debug: Erro aqui indica problema de autenticação
  String get _uid {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Usuário não autenticado'); // 🚫 Falha de auth
    }
    return uid; // ✅ UID válido
  }

  // ===================== 📍 HISTÓRICO DE ENDEREÇOS =====================
  
  /// 💾 Salva endereço no histórico do usuário
  /// 📝 Parâmetro: endereco - String do endereço completo
  /// 🎯 Usado em: Após confirmação de destino
  /// 🔒 Verifica autenticação antes de salvar
  /// 🐛 Debug: Logs de warning se usuário não autenticado
  Future<void> salvarEnderecoNoHistorico(String endereco) async {
    // 👤 Verifica se usuário está logado
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // ⚠️ Log de aviso para debug
      LoggerService.warning('Usuário não autenticado para salvar histórico', context: 'FirebaseService');
      return; // 🚫 Sai sem salvar
    }

    // 📂 Referência para coleção de histórico do usuário
    final historicoRef = _db
        .collection('passageiros') // 👥 Coleção principal
        .doc(user.uid) // 👤 Documento do usuário
        .collection('historico_enderecos'); // 📍 Subcoleção de histórico

    // 💾 Adiciona novo endereço com timestamp
    await historicoRef.add({
      'endereco': endereco, // 📍 Endereço completo
      'timestamp': FieldValue.serverTimestamp(), // ⏰ Timestamp do servidor
    });
  }

  /// 📋 Busca últimos endereços do histórico
  /// 📝 Parâmetro: limite - Quantidade máxima (padrão: 2)
  /// 🔄 Retorna: List<String> com endereços ordenados por data
  /// 🎯 Usado em: Sugestões de destino, autocomplete
  /// 🐛 Debug: Lista vazia = sem histórico ou não autenticado
  Future<List<String>> buscarUltimosEnderecos({int limite = 2}) async {
    // 👤 Verifica autenticação
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // ⚠️ Log de warning e retorna lista vazia
      LoggerService.warning('Usuário não autenticado para buscar histórico', context: 'FirebaseService');
      return []; // 🚫 Lista vazia
    }

    // 📊 Query ordenada por timestamp decrescente
    final querySnapshot = await _db
        .collection('passageiros')
        .doc(user.uid)
        .collection('historico_enderecos')
        .orderBy('timestamp', descending: true) // 📅 Mais recentes primeiro
        .limit(limite) // 🔢 Limita quantidade de resultados
        .get();

    // 🔍 Mapeia documentos para strings e filtra vazios
    return querySnapshot.docs
        .map((doc) {
          final data = doc.data();
          return data['endereco'] as String? ?? ''; // 🛡️ Null safety
        })
        .where((endereco) => endereco.isNotEmpty) // 🚫 Remove endereços vazios
        .toList(); // 📋 Converte para lista
  }

  // ===================== 🚨 INCIDENTES =====================
  
  /// 🚨 Reporta incidente de segurança ou problema
  /// 📝 Parâmetros: type, description, lat, lng obrigatórios
  /// 🎯 Usado em: Botão de emergência, reportar problemas
  /// 📊 Salva na coleção global de incidentes
  /// 🐛 Debug: Todos os incidentes ficam disponíveis para admin
  Future<void> reportIncident({
    required String type, // 🏷️ Tipo do incidente (emergência, problema, etc.)
    required String description, // 📝 Descrição detalhada
    required double lat, // 📍 Latitude da ocorrência
    required double lng, // 📍 Longitude da ocorrência
  }) async {
    // 💾 Adiciona à coleção global de incidentes
    await _db.collection('incidents').add({
      'userId': _uid, // 👤 ID do usuário que reportou
      'type': type, // 🏷️ Categoria do incidente
      'description': description, // 📝 Descrição detalhada
      'location': {
        'latitude': lat, // 📍 Coordenada Y
        'longitude': lng, // 📍 Coordenada X
      },
      'createdAt': FieldValue.serverTimestamp(), // ⏰ Timestamp de criação
      'status': 'open', // 🔓 Status inicial como aberto
    });
  }

  // ===================== ⭐ ENDEREÇOS FAVORITOS =====================
  
  /// ⭐ Adiciona endereço aos favoritos
  /// 📝 Parâmetros: label, address, lat, lng obrigatórios
  /// 🎯 Usado em: "Adicionar aos favoritos" em endereços
  /// 🏷️ Label personalizada (Casa, Trabalho, Academia, etc.)
  /// 🐛 Debug: Favoritos aparecem na subcoleção do usuário
  Future<void> addFavoriteAddress({
    required String label, // 🏷️ Nome personalizado (Casa, Trabalho, etc.)
    required String address, // 📍 Endereço completo
    required double lat, // 📍 Latitude
    required double lng, // 📍 Longitude
  }) async {
    // 📂 Referência para favoritos do usuário
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('favorite_addresses'); // ⭐ Subcoleção de favoritos
    
    // 💾 Adiciona novo favorito
    await ref.add({
      'label': label, // 🏷️ Nome personalizado
      'address': address, // 📍 Endereço completo
      'location': {'latitude': lat, 'longitude': lng}, // 📍 Coordenadas
      'createdAt': FieldValue.serverTimestamp(), // ⏰ Data de criação
    });
  }

  /// 🗑️ Remove endereço dos favoritos
  /// 📝 Parâmetro: addressId - ID do documento no Firestore
  /// 🎯 Usado em: Botão "Remover dos favoritos"
  /// 🐛 Debug: Se não remover, verificar se addressId está correto
  Future<void> deleteFavoriteAddress(String addressId) async {
    // 📂 Referência direta para o documento do favorito
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('favorite_addresses')
        .doc(addressId); // 🎯 ID específico do favorito
    
    // 🗑️ Remove documento
    await ref.delete();
  }

  /// 📡 Stream de endereços favoritos em tempo real
  /// 🔄 Retorna: Stream que atualiza automaticamente
  /// 🎯 Usado em: Lista de favoritos com updates automáticos
  /// 💡 Tip: Use StreamBuilder para UI reativa
  /// 🐛 Debug: Stream vazio = sem favoritos ou erro de auth
  Stream<QuerySnapshot<Map<String, dynamic>>> getFavoriteAddresses() {
    // 📂 Query ordenada por data de criação
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('favorite_addresses')
        .orderBy('createdAt', descending: true); // 📅 Mais recentes primeiro
    
    // 📡 Retorna stream de snapshots
    return ref.snapshots();
  }

  // ===================== 👨‍✈️ MOTORISTAS PREFERIDOS =====================
  
  /// ⭐ Adiciona motorista aos preferidos
  /// 📝 Parâmetros: driverId, name obrigatórios
  /// 🎯 Usado em: "Adicionar aos preferidos" após viagem
  /// 💡 Merge true = atualiza se já existir
  /// 🐛 Debug: Preferidos ficam na subcoleção do usuário
  Future<void> addPreferredDriver({
    required String driverId, // 👨‍✈️ ID único do motorista
    required String name, // 📝 Nome do motorista
  }) async {
    // 📂 Referência com ID do motorista como documento
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('preferred_drivers')
        .doc(driverId); // 🎯 Usa driverId como ID do documento
    
    // 💾 Salva/atualiza dados do motorista preferido
    await ref.set({
      'driverId': driverId, // 👨‍✈️ ID do motorista
      'name': name, // 📝 Nome para exibição
      'addedAt': FieldValue.serverTimestamp(), // ⏰ Quando foi adicionado
    }, SetOptions(merge: true)); // 🔄 Merge = atualiza se já existir
  }

  /// 🗑️ Remove motorista dos preferidos
  /// 📝 Parâmetro: driverId - ID do motorista
  /// 🎯 Usado em: "Remover dos preferidos"
  /// 🐛 Debug: Se não remover, verificar se driverId existe
  Future<void> removePreferredDriver(String driverId) async {
    // 📂 Referência direta para documento do motorista
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('preferred_drivers')
        .doc(driverId); // 🎯 ID específico do motorista
    
    // 🗑️ Remove documento
    await ref.delete();
  }

  /// 📡 Stream de motoristas preferidos em tempo real
  /// 🔄 Retorna: Stream com atualizações automáticas
  /// 🎯 Usado em: Lista de motoristas preferidos
  /// 💡 Tip: Use StreamBuilder para UI reativa
  /// 🐛 Debug: Stream vazio = sem preferidos ou erro de auth
  Stream<QuerySnapshot<Map<String, dynamic>>> getPreferredDrivers() {
    // 📂 Query ordenada por data de adição
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('preferred_drivers')
        .orderBy('addedAt', descending: true); // 📅 Mais recentes primeiro
    
    // 📡 Retorna stream de snapshots
    return ref.snapshots();
  }

  // ===================== ⚙️ PREFERÊNCIAS DE VIAGEM =====================
  
  /// 📋 Busca preferências de viagem do usuário
  /// 🔄 Retorna: Map com todas as preferências ou vazio
  /// 🎯 Usado em: Carregar configurações do usuário
  /// 🐛 Debug: Map vazio = preferências não definidas ainda
  Future<Map<String, dynamic>> getTravelPreferences() async {
    // 📄 Busca documento específico de preferências
    final doc = await _db
        .collection('passageiros')
        .doc(_uid)
        .collection('profile')
        .doc('travel_preferences') // 📄 Documento fixo para preferências
        .get();
    
    // 🔄 Retorna dados ou map vazio se não existir
    return doc.data() ?? <String, dynamic>{}; // 🛡️ Null safety
  }

  /// 💾 Salva preferências de viagem
  /// 📝 Parâmetro: prefs - Map com preferências do usuário
  /// 🎯 Usado em: Tela de configurações
  /// 🔄 Merge true = mantém campos não alterados
  /// 🐛 Debug: updatedAt mostra última modificação
  Future<void> saveTravelPreferences(Map<String, dynamic> prefs) async {
    // 📂 Referência para documento de preferências
    final ref = _db
        .collection('passageiros')
        .doc(_uid)
        .collection('profile')
        .doc('travel_preferences'); // 📄 Documento fixo
    
    // 💾 Salva preferências com timestamp de atualização
    await ref.set(
      {
        ...prefs, // 📊 Espalha todas as preferências recebidas
        'updatedAt': FieldValue.serverTimestamp(), // ⏰ Timestamp de atualização
      },
      SetOptions(merge: true), // 🔄 Merge = preserva campos não alterados
    );
  }

  // ===================== 📅 CORRIDAS AGENDADAS =====================
  
  /// 📅 Salva corrida agendada no Firestore
  /// 📝 Parâmetros: origin, destination, waypoints, scheduledAt, vehicleType, priceEstimate obrigatórios
  /// 📝 Opcionais: notes, couponCode
  /// 🔄 Retorna: ID da corrida salva ou null se erro
  /// 🎯 Usado em: Agendar corrida para data/hora futura
  /// 🐛 Debug: Logs detalhados de sucesso/erro
  Future<String?> saveScheduledRide({
    required AddressModel origin, // 📍 Endereço de origem
    required AddressModel destination, // 📍 Endereço de destino
    required List<AddressModel> waypoints, // 📍 Paradas intermediárias
    required DateTime scheduledAt, // ⏰ Data/hora agendada
    required String vehicleType, // 🚗 Tipo de veículo
    required double priceEstimate, // 💰 Estimativa de preço
    String? notes, // 📝 Observações opcionais
    String? couponCode, // 🎫 Código de cupom opcional
  }) async {
    try {
      // 📊 Monta objeto de dados para salvamento
      final data = {
        'passengerId': _uid, // 👤 ID do passageiro
        'origin': origin.toMap(), // 📍 Origem serializada
        'destination': destination.toMap(), // 📍 Destino serializado
        'waypoints': waypoints.map((w) => w.toMap()).toList(), // 📍 Waypoints serializados
        'scheduledAt': Timestamp.fromDate(scheduledAt), // ⏰ DateTime para Timestamp
        'vehicleType': vehicleType, // 🚗 Tipo do veículo
        'priceEstimate': priceEstimate, // 💰 Estimativa de preço
        'status': 'scheduled', // 📊 Status inicial
        'createdAt': FieldValue.serverTimestamp(), // ⏰ Timestamp de criação
        'notes': notes, // 📝 Observações (pode ser null)
        'couponCode': couponCode, // 🎫 Cupom (pode ser null)
      };

      // 💾 Adiciona à coleção global de corridas agendadas
      final docRef = await _db.collection('corridas_agendadas').add(data);
      
      // ✅ Log de sucesso
      LoggerService.info('📅 Corrida agendada salva com sucesso', context: 'FirebaseService');
      
      // 🔄 Retorna ID do documento criado
      return docRef.id;
    } catch (e) {
      // ❌ Log de erro com detalhes
      LoggerService.error('❌ Erro ao salvar corrida agendada: $e', context: 'FirebaseService');
      
      // 🚫 Retorna null indicando falha
      return null;
    }
  }
}