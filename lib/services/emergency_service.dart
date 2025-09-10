import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 📞 Classe modelo para Contato de Emergência
/// 🎯 Representa um contato cadastrado para emergências
/// 📱 Inclui formatação automática de telefone brasileiro
/// 🏷️ Permite definir relacionamento (família, amigo, etc.)
class EmergencyContact {
  /// 🆔 ID único do contato no Firestore
  final String id;
  /// 📝 Nome completo do contato
  final String name;
  /// 📱 Telefone do contato (formato livre)
  final String phone;
  /// 👥 Tipo de relacionamento (Família, Amigo, Colega, etc.)
  final String relationship;
  /// ⭐ Se é o contato principal (apenas um pode ser)
  final bool isPrimary;
  /// 📅 Data de criação do contato
  final DateTime createdAt;
  
  /// 🏗️ Construtor da classe EmergencyContact
  /// 📝 Todos os parâmetros são obrigatórios exceto isPrimary (padrão false)
  EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationship,
    required this.isPrimary,
    required this.createdAt,
  });
  
  /// 🔄 Factory para criar EmergencyContact a partir do Firestore
  /// 📊 Converte DocumentSnapshot em objeto tipado
  /// 🛡️ Inclui valores padrão para campos opcionais
  /// 🐛 Debug: Se campos estão null, usar valores padrão
  factory EmergencyContact.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmergencyContact(
      id: doc.id, // 🆔 ID do documento
      name: data['name'] ?? '', // 📝 Nome ou vazio se null
      phone: data['phone'] ?? '', // 📱 Telefone ou vazio se null
      relationship: data['relationship'] ?? '', // 👥 Relacionamento ou vazio
      isPrimary: data['isPrimary'] ?? false, // ⭐ Primário ou false
      createdAt: (data['createdAt'] as Timestamp).toDate(), // 📅 Converte Timestamp
    );
  }
  
  /// 💾 Converte objeto para Map para salvar no Firestore
  /// 🔄 Serializa todos os campos para formato Firestore
  /// ⏰ Converte DateTime para Timestamp
  Map<String, dynamic> toFirestore() {
    return {
      'name': name, // 📝 Nome do contato
      'phone': phone, // 📱 Telefone
      'relationship': relationship, // 👥 Relacionamento
      'isPrimary': isPrimary, // ⭐ Se é principal
      'createdAt': Timestamp.fromDate(createdAt), // ⏰ Data como Timestamp
    };
  }
  
  /// 📱 Getter para telefone formatado brasileiro
  /// 🔢 Formata (XX) XXXXX-XXXX ou (XX) XXXX-XXXX
  /// 🎯 Remove todos os caracteres não numéricos primeiro
  /// 💡 Fallback: retorna telefone original se não conseguir formatar
  String get formattedPhone {
    // 🔢 Remove tudo que não é dígito
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // 📱 Celular: 11 dígitos (XX) XXXXX-XXXX
    if (digits.length == 11) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
    } 
    // ☎️ Fixo: 10 dígitos (XX) XXXX-XXXX
    else if (digits.length == 10) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
    }
    // 🔄 Fallback: retorna original se não conseguir formatar
    return phone;
  }
}

/// 🚨 Classe modelo para Alerta de Emergência
/// 🎯 Representa um alerta disparado pelo usuário
/// 📍 Inclui localização e contexto da emergência
/// 📊 Rastreia status do alerta (ativo, resolvido, cancelado)
class EmergencyAlert {
  /// 🆔 ID único do alerta no Firestore
  final String id;
  /// 👤 ID do usuário que disparou o alerta
  final String userId;
  /// ⏰ Timestamp de quando foi disparado
  final DateTime triggeredAt;
  /// 📍 Latitude da localização (pode ser null se GPS falhou)
  final double? latitude;
  /// 📍 Longitude da localização (pode ser null se GPS falhou)
  final double? longitude;
  /// 📍 Endereço atual formatado (se disponível)
  final String? currentAddress;
  /// 🚗 ID da corrida ativa (se emergência durante corrida)
  final String? rideId;
  /// 👨‍✈️ ID do motorista (se emergência durante corrida)
  final String? driverId;
  /// 🏷️ Tipo da emergência (geral, médica, segurança, etc.)
  final EmergencyType type;
  /// 📝 Observações adicionais do usuário
  final String? notes;
  /// 📊 Status atual do alerta
  final EmergencyStatus status;
  /// ⏰ Timestamp de resolução (se resolvido)
  final DateTime? resolvedAt;
  
  /// 🏗️ Construtor da classe EmergencyAlert
  /// 📝 Parâmetros obrigatórios: id, userId, triggeredAt, type, status
  /// 📝 Parâmetros opcionais: dados de localização, corrida, notas, resolução
  EmergencyAlert({
    required this.id,
    required this.userId,
    required this.triggeredAt,
    this.latitude,
    this.longitude,
    this.currentAddress,
    this.rideId,
    this.driverId,
    required this.type,
    this.notes,
    required this.status,
    this.resolvedAt,
  });
  
  /// 🔄 Factory para criar EmergencyAlert a partir do Firestore
  /// 📊 Converte DocumentSnapshot em objeto tipado
  /// 🔍 Usa enums com fallback para valores inválidos
  /// 🐛 Debug: Se enum não encontrado, usa valor padrão
  factory EmergencyAlert.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmergencyAlert(
      id: doc.id, // 🆔 ID do documento
      userId: data['userId'] ?? '', // 👤 ID do usuário ou vazio
      triggeredAt: (data['triggeredAt'] as Timestamp).toDate(), // ⏰ Converte timestamp
      latitude: data['latitude']?.toDouble(), // 📍 Latitude como double ou null
      longitude: data['longitude']?.toDouble(), // 📍 Longitude como double ou null
      currentAddress: data['currentAddress'], // 📍 Endereço ou null
      rideId: data['rideId'], // 🚗 ID da corrida ou null
      driverId: data['driverId'], // 👨‍✈️ ID do motorista ou null
      // 🏷️ Busca enum do tipo, usa 'general' se não encontrar
      type: EmergencyType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => EmergencyType.general,
      ),
      notes: data['notes'], // 📝 Observações ou null
      // 📊 Busca enum do status, usa 'active' se não encontrar
      status: EmergencyStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => EmergencyStatus.active,
      ),
      // ⏰ Converte timestamp de resolução ou null
      resolvedAt: data['resolvedAt'] != null 
          ? (data['resolvedAt'] as Timestamp).toDate()
          : null,
    );
  }
  
  /// 💾 Converte objeto para Map para salvar no Firestore
  /// 🔄 Serializa todos os campos para formato Firestore
  /// 🏷️ Converte enums para strings
  /// ⏰ Converte DateTime para Timestamp
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId, // 👤 ID do usuário
      'triggeredAt': Timestamp.fromDate(triggeredAt), // ⏰ Quando disparou
      'latitude': latitude, // 📍 Coordenada Y
      'longitude': longitude, // 📍 Coordenada X
      'currentAddress': currentAddress, // 📍 Endereço formatado
      'rideId': rideId, // 🚗 Corrida relacionada
      'driverId': driverId, // 👨‍✈️ Motorista relacionado
      'type': type.name, // 🏷️ Tipo como string
      'notes': notes, // 📝 Observações
      'status': status.name, // 📊 Status como string
      // ⏰ Timestamp de resolução ou null
      'resolvedAt': resolvedAt != null 
          ? Timestamp.fromDate(resolvedAt!)
          : null,
    };
  }
}

/// 🏷️ Enum para tipos de emergência
/// 🎯 Categoriza diferentes tipos de situações de emergência
/// 📊 Usado para estatísticas e priorização de atendimento
enum EmergencyType { 
  general,    // 🚨 Emergência geral (padrão)
  medical,    // 🏥 Emergência médica
  safety,     // 🛡️ Segurança pessoal
  accident,   // 🚗 Acidente de trânsito
  harassment  // 😠 Assédio ou violência
}

/// 📊 Enum para status do alerta de emergência
/// 🔄 Controla ciclo de vida do alerta
/// 🎯 Usado para filtrar alertas ativos e histórico
enum EmergencyStatus { 
  active,     // 🔴 Alerta ativo - precisa de atenção
  resolved,   // ✅ Resolvido - situação normalizada
  cancelled   // ❌ Cancelado - falso alarme
}

/// 🚨 Serviço de Emergência do Vello
/// 🎯 Gerencia contatos de emergência e alertas de segurança
/// 📱 Integração com telefone e WhatsApp para comunicação
/// 🔥 Todas as operações são no Firebase para sincronização
/// 🐛 Debug: Logs detalhados de todas as operações críticas
class EmergencyService {
  /// 🔥 Instância do Firestore para operações de banco
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  /// 👤 Getter para UID do usuário atual
  /// 🔄 Retorna: UID string ou null se não autenticado
  /// 🐛 Debug: null = usuário não logado
  static String? get _userId => _auth.currentUser?.uid;
  
  /// 📂 Getter para coleção de contatos de emergência do usuário
  /// 🔄 Retorna: CollectionReference ou null se não autenticado
  /// 🎯 Estrutura: usuarios/{uid}/contatos_emergencia
  /// 🐛 Debug: null = usuário não autenticado
  static CollectionReference? get _contactsCollection {
    final uid = _userId;
    if (uid == null) return null; // 🚫 Não autenticado
    return _firestore.collection('usuarios').doc(uid).collection('contatos_emergencia');
  }
      
  /// 📂 Getter para coleção global de alertas de emergência
  /// 🔄 Retorna: CollectionReference sempre válida
  /// 🎯 Coleção global para monitoramento central
  static CollectionReference get _alertsCollection =>
      _firestore.collection('alertas_emergencia');
  
  /// 📞 Números de emergência padrão do Brasil
  /// 🚨 Números oficiais sempre disponíveis
  /// 🎯 Backup quando usuário não tem contatos cadastrados
  /// 💡 Funcionam em todo território nacional
  static const Map<String, String> defaultEmergencyNumbers = {
    'Polícia': '190', // 🚔 Polícia Militar
    'SAMU': '192', // 🚑 Serviço de Atendimento Móvel de Urgência
    'Bombeiros': '193', // 🚒 Corpo de Bombeiros
    'Polícia Rodoviária': '191', // 🛣️ Polícia Rodoviária Federal
  };
  
  /// ➕ Adicionar contato de emergência
  /// 📝 Parâmetros: name, phone, relationship obrigatórios; isPrimary opcional
  /// 🔄 Retorna: true se adicionou com sucesso, false se erro
  /// ⭐ Se isPrimary=true, desmarca outros contatos primários
  /// 🐛 Debug: false = erro de autenticação ou Firestore
  static Future<bool> addEmergencyContact({
    required String name, // 📝 Nome completo do contato
    required String phone, // 📱 Telefone com DDD
    required String relationship, // 👥 Tipo de relacionamento
    bool isPrimary = false, // ⭐ Se é o contato principal
  }) async {
    try {
      // 📂 Obtém coleção do usuário
      final collection = _contactsCollection;
      if (collection == null) {
        // ⚠️ Usuário não autenticado
        LoggerService.warning('Usuário não autenticado para adicionar contato', context: 'EMERGENCY_SERVICE');
        return false; // 🚫 Falha na autenticação
      }

      // ⭐ Se for contato primário, desmarcar outros existentes
      if (isPrimary) {
        // 🔍 Busca contatos primários existentes
        final existingPrimary = await collection
            .where('isPrimary', isEqualTo: true)
            .get();
            
        // 🔄 Desmarca todos os primários existentes
        for (final doc in existingPrimary.docs) {
          await doc.reference.update({'isPrimary': false});
        }
      }
      
      // 🏗️ Cria objeto do contato
      final contact = EmergencyContact(
        id: '', // 🆔 Será preenchido pelo Firestore
        name: name,
        phone: phone,
        relationship: relationship,
        isPrimary: isPrimary,
        createdAt: DateTime.now(), // ⏰ Timestamp atual
      );
      
      // 💾 Salva no Firestore
      await collection.add(contact.toFirestore());
      return true; // ✅ Sucesso
    } catch (e) {
      // ❌ Log de erro detalhado
      LoggerService.error('Erro ao adicionar contato: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha
    }
  }
  
  /// 📋 Listar contatos de emergência do usuário
  /// 🔄 Retorna: Stream<List<EmergencyContact>> com atualizações em tempo real
  /// 📊 Ordenado por: primário primeiro, depois por data de criação
  /// 💡 Use StreamBuilder para UI reativa
  /// 🐛 Debug: Stream vazio = sem contatos ou não autenticado
  static Stream<List<EmergencyContact>> getEmergencyContacts() {
    // 📂 Verifica coleção do usuário
    final collection = _contactsCollection;
    if (collection == null) {
      return Stream.value([]); // 📋 Stream vazio se não autenticado
    }
    
    // 📊 Query ordenada
    return collection
        .orderBy('isPrimary', descending: true) // ⭐ Primários primeiro
        .orderBy('createdAt') // 📅 Depois por data de criação
        .snapshots() // 🔄 Stream de mudanças
        .map((snapshot) => snapshot.docs
            .map((doc) => EmergencyContact.fromFirestore(doc)) // 🔄 Converte documentos
            .toList());
  }
  
  /// 🗑️ Remover contato de emergência
  /// 📝 Parâmetro: contactId - ID do contato no Firestore
  /// 🔄 Retorna: true se removeu com sucesso, false se erro
  /// 🐛 Debug: false = contato não existe ou erro de permissão
  static Future<bool> removeEmergencyContact(String contactId) async {
    try {
      // 📂 Verifica coleção do usuário
      final collection = _contactsCollection;
      if (collection == null) return false; // 🚫 Não autenticado
      
      // 🗑️ Remove documento específico
      await collection.doc(contactId).delete();
      return true; // ✅ Removido com sucesso
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao remover contato: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha na remoção
    }
  }
  
  /// ✏️ Atualizar contato de emergência existente
  /// 📝 Parâmetros: contactId obrigatório, demais dados para atualização
  /// 🔄 Retorna: true se atualizou com sucesso, false se erro
  /// ⭐ Se isPrimary=true, desmarca outros contatos primários
  /// 🐛 Debug: false = contato não existe ou erro de permissão
  static Future<bool> updateEmergencyContact({
    required String contactId, // 🆔 ID do contato a atualizar
    required String name, // 📝 Novo nome
    required String phone, // 📱 Novo telefone
    required String relationship, // 👥 Novo relacionamento
    bool isPrimary = false, // ⭐ Se deve ser primário
  }) async {
    try {
      // 📂 Verifica coleção do usuário
      final collection = _contactsCollection;
      if (collection == null) return false; // 🚫 Não autenticado
      
      // ⭐ Se for tornar primário, desmarcar outros
      if (isPrimary) {
        // 🔍 Busca outros contatos primários
        final existingPrimary = await collection
            .where('isPrimary', isEqualTo: true)
            .get();
            
        // 🔄 Desmarca outros (exceto o atual)
        for (final doc in existingPrimary.docs) {
          if (doc.id != contactId) { // 🚫 Não atualiza o próprio contato
            await doc.reference.update({'isPrimary': false});
          }
        }
      }
      
      // ✏️ Atualiza o contato específico
      await collection.doc(contactId).update({
        'name': name,
        'phone': phone,
        'relationship': relationship,
        'isPrimary': isPrimary,
      });
      
      return true; // ✅ Atualizado com sucesso
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao atualizar contato: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha na atualização
    }
  }
  
  /// 🚨 Disparar alerta de emergência
  /// 📝 Parâmetros: type obrigatório; notes, rideId, driverId opcionais
  /// 🔄 Retorna: ID do alerta criado ou null se erro
  /// 📍 Tenta obter localização atual automaticamente
  /// 📞 Notifica automaticamente todos os contatos cadastrados
  /// 🐛 Debug: null = erro de autenticação ou falha na criação
  static Future<String?> triggerEmergencyAlert({
    required EmergencyType type, // 🏷️ Tipo da emergência
    String? notes, // 📝 Observações adicionais
    String? rideId, // 🚗 ID da corrida (se durante corrida)
    String? driverId, // 👨‍✈️ ID do motorista (se durante corrida)
  }) async {
    try {
      // 👤 Verifica autenticação
      final uid = _userId;
      if (uid == null) {
        // ⚠️ Usuário não autenticado
        LoggerService.warning('Usuário não autenticado para disparar alerta', context: 'EMERGENCY_SERVICE');
        return null; // 🚫 Falha na autenticação
      }

      // 📍 Tenta obter localização atual
      Position? position;
      String? currentAddress;
      
      try {
        // 📍 Busca localização com timeout de 10 segundos
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high, // 🎯 Alta precisão
          timeLimit: const Duration(seconds: 10), // ⏱️ Timeout para não travar
        );
        
        // 📍 Converte coordenadas para string legível
        // 💡 Em produção: fazer reverse geocoding para endereço real
        currentAddress = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      } catch (e) {
        // ⚠️ Erro na localização - continua sem coordenadas
        LoggerService.error('Erro ao obter localização: $e', context: 'EMERGENCY_SERVICE');
        // 💡 Alerta ainda é criado mesmo sem localização
      }
      
      // 🏗️ Cria objeto do alerta
      final alert = EmergencyAlert(
        id: '', // 🆔 Será preenchido pelo Firestore
        userId: uid, // 👤 Usuário que disparou
        triggeredAt: DateTime.now(), // ⏰ Timestamp atual
        latitude: position?.latitude, // 📍 Latitude ou null
        longitude: position?.longitude, // 📍 Longitude ou null
        currentAddress: currentAddress, // 📍 Endereço formatado ou null
        rideId: rideId, // 🚗 Corrida relacionada ou null
        driverId: driverId, // 👨‍✈️ Motorista relacionado ou null
        type: type, // 🏷️ Tipo da emergência
        notes: notes, // 📝 Observações ou null
        status: EmergencyStatus.active, // 📊 Status inicial sempre ativo
      );
      
      // 💾 Salva alerta na coleção global
      final docRef = await _alertsCollection.add(alert.toFirestore());
      
      // 📞 Notifica todos os contatos de emergência
      await _notifyEmergencyContacts(docRef.id, alert);
      
      // ✅ Retorna ID do alerta criado
      return docRef.id;
    } catch (e) {
      // ❌ Log de erro detalhado
      LoggerService.error('Erro ao disparar alerta: $e', context: 'EMERGENCY_SERVICE');
      return null; // 🚫 Falha na criação
    }
  }
  
  /// 📞 Notificar contatos de emergência sobre alerta
  /// 🔧 Método interno chamado automaticamente após criar alerta
  /// 📝 Parâmetros: ID do alerta, objeto do alerta
  /// 🎯 Em produção: integraria com SMS/WhatsApp API
  /// 🐛 Debug: Por enquanto apenas logs - verificar integração futura
  static Future<void> _notifyEmergencyContacts(String alertId, EmergencyAlert alert) async {
    try {
      // 📂 Verifica coleção do usuário
      final collection = _contactsCollection;
      if (collection == null) return; // 🚫 Não autenticado
      
      // 📋 Busca todos os contatos do usuário
      final contacts = await collection.get();
      
      // 🔄 Loop pelos contatos para notificação
      for (final contactDoc in contacts.docs) {
        final contact = EmergencyContact.fromFirestore(contactDoc);
        
        // 📞 Log da notificação (em produção: enviar SMS/WhatsApp real)
        LoggerService.info('Notificando ${contact.name} (${contact.phone}) sobre emergência', context: 'EMERGENCY_SERVICE');
        
        // 💡 Integração futura com serviços de mensagem:
        // await SmsService.sendEmergencyAlert(contact.phone, alert);
        // await WhatsAppService.sendEmergencyAlert(contact.phone, alert);
      }
    } catch (e) {
      // ❌ Log de erro na notificação
      LoggerService.error('Erro ao notificar contatos: $e', context: 'EMERGENCY_SERVICE');
    }
  }
  
  /// ✅ Resolver alerta de emergência
  /// 📝 Parâmetro: alertId - ID do alerta a resolver
  /// 🔄 Retorna: true se resolveu com sucesso, false se erro
  /// 📊 Atualiza status para 'resolved' e adiciona timestamp
  /// 🐛 Debug: false = alerta não existe ou sem permissão
  static Future<bool> resolveEmergencyAlert(String alertId) async {
    try {
      // 📝 Atualiza documento do alerta
      await _alertsCollection.doc(alertId).update({
        'status': EmergencyStatus.resolved.name, // 📊 Status resolvido
        'resolvedAt': Timestamp.fromDate(DateTime.now()), // ⏰ Timestamp de resolução
      });
      return true; // ✅ Resolvido com sucesso
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao resolver alerta: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha na resolução
    }
  }
  
  /// ❌ Cancelar alerta de emergência
  /// 📝 Parâmetro: alertId - ID do alerta a cancelar
  /// 🔄 Retorna: true se cancelou com sucesso, false se erro
  /// 📊 Atualiza status para 'cancelled' (falso alarme)
  /// 🐛 Debug: false = alerta não existe ou sem permissão
  static Future<bool> cancelEmergencyAlert(String alertId) async {
    try {
      // 📝 Atualiza documento do alerta
      await _alertsCollection.doc(alertId).update({
        'status': EmergencyStatus.cancelled.name, // 📊 Status cancelado
        'resolvedAt': Timestamp.fromDate(DateTime.now()), // ⏰ Timestamp de cancelamento
      });
      return true; // ✅ Cancelado com sucesso
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao cancelar alerta: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha no cancelamento
    }
  }
  
  /// 📋 Listar alertas do usuário
  /// 🔄 Retorna: Stream<List<EmergencyAlert>> com atualizações em tempo real
  /// 📅 Ordenado por data de disparo (mais recentes primeiro)
  /// 💡 Use StreamBuilder para UI reativa
  /// 🐛 Debug: Stream vazio = sem alertas ou não autenticado
  static Stream<List<EmergencyAlert>> getUserAlerts() {
    // 👤 Verifica autenticação
    final uid = _userId;
    if (uid == null) {
      return Stream.value([]); // 📋 Stream vazio se não autenticado
    }
    
    // 📊 Query para alertas do usuário ordenados por data
    return _alertsCollection
        .where('userId', isEqualTo: uid) // 👤 Apenas do usuário atual
        .orderBy('triggeredAt', descending: true) // 📅 Mais recentes primeiro
        .snapshots() // 🔄 Stream de mudanças
        .map((snapshot) => snapshot.docs
            .map((doc) => EmergencyAlert.fromFirestore(doc)) // 🔄 Converte documentos
            .toList());
  }
  
  /// 📞 Fazer ligação de emergência
  /// 📝 Parâmetro: phoneNumber - Número para ligar
  /// 🔄 Retorna: true se conseguiu abrir discador, false se erro
  /// 📱 Abre app nativo de telefone do dispositivo
  /// 🐛 Debug: false = dispositivo não suporta ligações ou número inválido
  static Future<bool> makeEmergencyCall(String phoneNumber) async {
    try {
      // 📞 Cria URI para ligação
      final uri = Uri(scheme: 'tel', path: phoneNumber);
      // 🔍 Verifica se dispositivo suporta ligações
      if (await canLaunchUrl(uri)) {
        // 📞 Abre discador com número preenchido
        return await launchUrl(uri);
      }
      return false; // 🚫 Dispositivo não suporta
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao fazer ligação: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha na ligação
    }
  }
  
  /// 📱 Enviar localização via WhatsApp
  /// 📝 Parâmetros: phoneNumber, lat, lng - Contato e coordenadas
  /// 🔄 Retorna: true se conseguiu abrir WhatsApp, false se erro
  /// 🌍 Cria link do Google Maps com localização
  /// 🐛 Debug: false = WhatsApp não instalado ou número inválido
  static Future<bool> shareLocationWhatsApp(String phoneNumber, double lat, double lng) async {
    try {
      // 📝 Monta mensagem de emergência com localização
      final message = 'EMERGÊNCIA - Minha localização atual: https://maps.google.com/?q=$lat,$lng';
      // 📱 Cria URI para WhatsApp
      final uri = Uri(
        scheme: 'https',
        host: 'wa.me',
        path: '/$phoneNumber', // 📱 Número do contato
        queryParameters: {'text': message}, // 📝 Mensagem pré-preenchida
      );
      
      // 🔍 Verifica se WhatsApp está disponível
      if (await canLaunchUrl(uri)) {
        // 📱 Abre WhatsApp com mensagem pronta
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false; // 🚫 WhatsApp não disponível
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao compartilhar no WhatsApp: $e', context: 'EMERGENCY_SERVICE');
      return false; // 🚫 Falha no compartilhamento
    }
  }
}