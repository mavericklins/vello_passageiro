import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'dart:math' as math;
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🤝 Serviço de Matching do Vello
/// 🎯 Conecta passageiros com motoristas próximos em tempo real
/// 📍 Usa geolocalização para encontrar motoristas no raio de 10km
/// 📱 Monitoramento em tempo real do status das corridas
/// 🔔 Sistema de notificações para motoristas disponíveis
/// 🐛 Debug: Logs detalhados de todo o processo de matching
class MatchingService {
  /// 🔧 Instância singleton para controle centralizado
  /// 💡 Garante que apenas um matching pode estar ativo por vez
  static final MatchingService _instance = MatchingService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory MatchingService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  MatchingService._internal();

  /// 🔥 Instância do Firestore para operações de banco
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  /// 📡 Subscription para monitorar mudanças na corrida
  /// 🔄 Usado para cancelar monitoramento quando necessário
  StreamSubscription<DocumentSnapshot>? _corridaSubscription;
  /// 🆔 ID da corrida atualmente sendo monitorada
  /// 🎯 null = nenhuma corrida ativa
  String? _currentCorridaId;
  
  // 📞 Callbacks para atualizações em tempo real
  /// 📊 Callback executado quando status da corrida muda
  /// 📝 Parâmetros: status atual, dados do motorista (se atribuído)
  /// 🎯 Usado para: Atualizar UI, navegar entre telas
  Function(String status, Map<String, dynamic>? motoristaData)? onStatusUpdate;
  /// ❌ Callback executado quando ocorre erro no matching
  /// 📝 Parâmetro: mensagem de erro para o usuário
  /// 🎯 Usado para: Mostrar alertas, tratar falhas
  Function(String message)? onError;

  /// 📡 Iniciar monitoramento de uma corrida específica
  /// 📝 Parâmetro: corridaId - ID da corrida para monitorar
  /// 🔄 Cancela monitoramento anterior se existir
  /// 📱 Escuta mudanças em tempo real no Firestore
  /// 🐛 Debug: Logs indicam início do monitoramento
  void startMonitoring(String corridaId) {
    _currentCorridaId = corridaId; // 🆔 Armazena ID da corrida atual
    
    // ✅ Log de início do monitoramento
    LoggerService.info('🔍 MatchingService: Iniciando monitoramento da corrida $corridaId', context: 'MATCHING_SERVICE');
    
    // 🛑 Cancelar monitoramento anterior se existir
    _corridaSubscription?.cancel();
    
    // 📡 Monitorar mudanças na corrida em tempo real
    _corridaSubscription = _firestore
        .collection('corridas')
        .doc(corridaId)
        .snapshots() // 🔄 Stream de mudanças
        .listen(
          _onCorridaUpdate, // 📞 Callback para mudanças
          onError: (error) {
            // ❌ Log de erro no monitoramento
            LoggerService.error('❌ Erro no monitoramento da corrida: $error', context: 'MATCHING_SERVICE');
            // 📞 Notifica callback de erro
            onError?.call('Erro ao monitorar corrida: $error');
          },
        );
  }

  /// 🛑 Parar monitoramento
  /// 🧹 Cancela subscription ativa e limpa estado
  /// 🔋 Importante para economizar recursos
  /// 🐛 Debug: Log confirma parada do monitoramento
  void stopMonitoring() {
    // ✅ Log de parada
    LoggerService.info('🛑 MatchingService: Parando monitoramento', context: 'MATCHING_SERVICE');
    // 🛑 Cancela subscription ativa
    _corridaSubscription?.cancel();
    // 🧹 Limpa estado interno
    _corridaSubscription = null;
    _currentCorridaId = null;
  }

  /// 📱 Quando há atualização na corrida
  /// 📝 Parâmetro: snapshot - DocumentSnapshot com dados atualizados
  /// 🔄 Processa mudanças e dispara callbacks apropriados
  /// 🐛 Debug: Logs mostram cada mudança de status
  void _onCorridaUpdate(DocumentSnapshot snapshot) {
    // 🔍 Verifica se documento existe
    if (!snapshot.exists) {
      // ❌ Corrida não encontrada
      LoggerService.error('❌ Corrida não encontrada', context: 'MATCHING_SERVICE');
      onError?.call('Corrida não encontrada'); // 📞 Notifica erro
      return; // 🚫 Sai da função
    }

    // 📊 Extrai dados da corrida
    final data = snapshot.data() as Map<String, dynamic>;
    final status = data['status'] as String; // 📊 Status atual
    final motoristaId = data['motoristaId'] as String?; // 👨‍✈️ ID do motorista (pode ser null)
    
    // ✅ Log de mudança de status
    LoggerService.info('📱 MatchingService: Status atualizado para $status', context: 'MATCHING_SERVICE');
    
    Map<String, dynamic>? motoristaData; // 👨‍✈️ Dados do motorista
    
    // 👨‍✈️ Se motorista foi atribuído, buscar dados dele
    if (motoristaId != null && motoristaId.isNotEmpty) {
      // 🔍 Busca dados completos do motorista
      _buscarDadosMotorista(motoristaId).then((dados) {
        motoristaData = dados; // 📊 Armazena dados encontrados
        // 📞 Chama callback com status e dados do motorista
        onStatusUpdate?.call(status, motoristaData);
      });
    } else {
      // 📞 Chama callback apenas com status (sem motorista)
      onStatusUpdate?.call(status, null);
    }
  }

  /// 👨‍✈️ Buscar dados completos do motorista
  /// 📝 Parâmetro: motoristaId - ID do motorista no Firestore
  /// 🔄 Retorna: Map com dados do motorista ou null se não encontrado
  /// 🐛 Debug: Logs indicam se motorista foi encontrado
  Future<Map<String, dynamic>?> _buscarDadosMotorista(String motoristaId) async {
    try {
      // ✅ Log de busca
      LoggerService.info('👤 Buscando dados do motorista $motoristaId', context: 'MATCHING_SERVICE');
      
      // 🔍 Busca documento do motorista na coleção
      final motoristaDoc = await _firestore
          .collection('motoristas')
          .doc(motoristaId)
          .get();
      
      // 🔍 Verifica se motorista existe
      if (motoristaDoc.exists) {
        final dados = motoristaDoc.data()!; // 📊 Dados do motorista
        // ✅ Log de sucesso
        LoggerService.success('Dados do motorista encontrados: ${dados['nome']}', context: 'MATCHING');
        return dados; // 📊 Retorna dados encontrados
      } else {
        // ❌ Motorista não encontrado
        LoggerService.error('❌ Motorista não encontrado', context: 'MATCHING_SERVICE');
        return null; // 🚫 Retorna null
      }
    } catch (e) {
      // ❌ Erro na busca
      LoggerService.error('❌ Erro ao buscar dados do motorista: $e', context: 'MATCHING_SERVICE');
      return null; // 🚫 Retorna null em caso de erro
    }
  }

  /// 📢 Notificar motoristas próximos sobre nova corrida
  /// 📝 Parâmetro: corridaId - ID da corrida para notificar
  /// 🎯 Busca motoristas online em raio de 10km
  /// 🔔 Cria notificações para motoristas elegíveis
  /// 🐛 Debug: Logs mostram quantos motoristas foram notificados
  static Future<void> notifyNearbyDrivers(String corridaId) async {
    try {
      // ✅ Log de início da notificação
      LoggerService.info('📢 Notificando motoristas sobre corrida $corridaId', context: 'MATCHING_SERVICE');
      
      // 🔍 Buscar dados da corrida
      final corridaDoc = await FirebaseFirestore.instance
          .collection('corridas')
          .doc(corridaId)
          .get();
      
      // 🔍 Verifica se corrida existe
      if (!corridaDoc.exists) {
        // ❌ Corrida não encontrada
        LoggerService.error('❌ Corrida não encontrada para notificação', context: 'MATCHING_SERVICE');
        return; // 🚫 Sai da função
      }
      
      // 📊 Extrai dados da corrida
      final corridaData = corridaDoc.data()!;
      final origem = corridaData['origem'] as Map<String, dynamic>; // 📍 Dados da origem
      final origemLat = origem['latitude'] as double; // 📍 Latitude da origem
      final origemLng = origem['longitude'] as double; // 📍 Longitude da origem
      
      // 🔍 Buscar motoristas online próximos (raio de 10km)
      final motoristasQuery = await FirebaseFirestore.instance
          .collection('motoristas')
          .where('status', isEqualTo: 'online') // 🟢 Apenas motoristas online
          .get();
      
      // 📦 Batch para operações em lote (mais eficiente)
      final batch = FirebaseFirestore.instance.batch();
      int notificacoesEnviadas = 0; // 📊 Contador de notificações
      
      // 🔄 Loop pelos motoristas encontrados
      for (final motoristaDoc in motoristasQuery.docs) {
        final motoristaData = motoristaDoc.data(); // 📊 Dados do motorista
        final motoristaId = motoristaDoc.id; // 🆔 ID do motorista
        
        // 📍 Verificar se motorista tem localização válida
        if (motoristaData['latitude'] != null && motoristaData['longitude'] != null) {
          final motoristaLat = motoristaData['latitude'] as double; // 📍 Latitude do motorista
          final motoristaLng = motoristaData['longitude'] as double; // 📍 Longitude do motorista
          
          // 📏 Calcular distância entre origem e motorista
          final distancia = _calcularDistancia(
            origemLat, origemLng, 
            motoristaLat, motoristaLng
          );
          
          // 🎯 Se está dentro do raio de 10km
          if (distancia <= 10.0) {
            // 🚫 Verificar se motorista não rejeitou esta corrida
            final rejeitados = corridaData['motoristasRejeitados'] as List<dynamic>? ?? [];
            if (!rejeitados.contains(motoristaId)) {
              // 📝 Criar notificação para o motorista
              final notificacaoRef = FirebaseFirestore.instance
                  .collection('notificacoes_motorista')
                  .doc(); // 📄 Novo documento
              
              // 📦 Adiciona notificação ao batch
              batch.set(notificacaoRef, {
                'motoristaId': motoristaId, // 👨‍✈️ Para qual motorista
                'corridaId': corridaId, // 🚗 Qual corrida
                'tipo': 'nova_corrida', // 🏷️ Tipo da notificação
                'lida': false, // 👁️ Ainda não foi lida
                'criadaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp de criação
                'distancia': distancia, // 📏 Distância até origem
                'origem': origem, // 📍 Dados da origem
                'destino': corridaData['destino'], // 📍 Dados do destino
                'valor': corridaData['valor'], // 💰 Valor da corrida
                'nomePassageiro': corridaData['nomePassageiro'], // 👤 Nome do passageiro
              });
              
              notificacoesEnviadas++; // 📊 Incrementa contador
            }
          }
        }
      }
      
      // 📦 Executar batch de notificações (todas de uma vez)
      if (notificacoesEnviadas > 0) {
        await batch.commit(); // 💾 Salva todas as notificações
        // ✅ Log de sucesso
        LoggerService.success('✅ $notificacoesEnviadas notificações enviadas para motoristas', context: 'MATCHING_SERVICE');
      } else {
        // ⚠️ Nenhum motorista disponível
        LoggerService.warning('⚠️ Nenhum motorista disponível encontrado', context: 'MATCHING_SERVICE');
      }
      
    } catch (e) {
      // ❌ Erro no processo de notificação
      LoggerService.error('❌ Erro ao notificar motoristas: $e', context: 'MATCHING_SERVICE');
    }
  }

  /// 📏 Calcular distância aproximada entre dois pontos (em km)
  /// 📝 Parâmetros: lat1, lng1, lat2, lng2 - Coordenadas dos dois pontos
  /// 🔄 Retorna: Distância em quilômetros (double)
  /// 🌍 Usa fórmula de Haversine para cálculo esférico preciso
  /// 🎯 Usado para: Determinar se motorista está no raio de atuação
  /// 🐛 Debug: Resultado sempre positivo, 0 se pontos idênticos
  static double _calcularDistancia(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // 🌍 Raio da Terra em quilômetros
    
    // 📐 Converte diferenças para radianos
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);
    
    // 📐 Fórmula de Haversine para distância esférica
    final double a = 
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) * 
        math.sin(dLng / 2) * math.sin(dLng / 2);
    
    final double c = 2 * math.asin(math.sqrt(a));
    
    // 📏 Retorna distância em quilômetros
    return earthRadius * c;
  }

  /// 📐 Converte graus para radianos
  /// 📝 Parâmetro: degrees - Valor em graus
  /// 🔄 Retorna: Valor em radianos
  /// 🎯 Usado internamente pelos cálculos de distância
  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180); // 📐 Conversão padrão
  }

  /// ❌ Cancelar corrida
  /// 📝 Parâmetros: corridaId - ID da corrida, motivo - Razão do cancelamento
  /// 📊 Atualiza status para 'cancelada' no Firestore
  /// 🛑 Para monitoramento automaticamente
  /// 🐛 Debug: Logs confirmam cancelamento bem-sucedido
  Future<void> cancelRide(String corridaId, String motivo) async {
    try {
      // ⚠️ Log de cancelamento
      LoggerService.error('❌ Cancelando corrida $corridaId', context: 'MATCHING_SERVICE');
      
      // 📝 Atualiza documento da corrida com dados de cancelamento
      await _firestore.collection('corridas').doc(corridaId).update({
        'status': 'cancelada', // 📊 Novo status
        'motivoCancelamento': motivo, // 📝 Motivo informado
        'canceladaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp do cancelamento
        'atualizadaEm': FieldValue.serverTimestamp(), // ⏰ Timestamp da atualização
      });
      
      // 🛑 Parar monitoramento da corrida cancelada
      stopMonitoring();
      
      // ✅ Log de sucesso
      LoggerService.success('✅ Corrida cancelada com sucesso', context: 'MATCHING_SERVICE');
    } catch (e) {
      // ❌ Erro no cancelamento
      LoggerService.error('❌ Erro ao cancelar corrida: $e', context: 'MATCHING_SERVICE');
      // 📞 Notifica callback de erro
      onError?.call('Erro ao cancelar corrida: $e');
    }
  }

  /// 🧹 Dispose do serviço
  /// 🛑 Para todos os monitoramentos ativos
  /// 🔋 Importante para economizar recursos quando não precisar mais
  /// 🎯 Chame quando widget/service for destruído
  void dispose() {
    stopMonitoring(); // 🛑 Para monitoramento ativo
  }
}