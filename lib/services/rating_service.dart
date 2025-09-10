import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// ⭐ Classe modelo para Avaliação de Corrida
/// 🎯 Representa uma avaliação feita pelo passageiro ao motorista
/// 📊 Inclui nota, comentário, tags e recomendação
/// 📅 Rastreia quando a avaliação foi feita
class RideRating {
  /// 🆔 ID único da avaliação no Firestore
  final String id;
  /// 🚗 ID da corrida que foi avaliada
  final String rideId;
  /// 👤 ID do passageiro que fez a avaliação
  final String passengerId;
  /// 👨‍✈️ ID do motorista que foi avaliado
  final String driverId;
  /// ⭐ Nota de 1 a 5 estrelas
  final int rating;
  /// 📝 Comentário opcional do passageiro
  final String? comment;
  /// 🏷️ Lista de tags positivas selecionadas
  final List<String> tags;
  /// 📅 Data e hora da avaliação
  final DateTime createdAt;
  /// 👍 Se recomendaria o motorista para outros passageiros
  final bool wouldRecommend;
  
  /// 🏗️ Construtor da classe RideRating
  /// 📝 Todos os parâmetros obrigatórios exceto comment
  RideRating({
    required this.id,
    required this.rideId,
    required this.passengerId,
    required this.driverId,
    required this.rating,
    this.comment,
    required this.tags,
    required this.createdAt,
    required this.wouldRecommend,
  });
  
  /// 🔄 Factory para criar RideRating a partir do Firestore
  /// 📊 Converte DocumentSnapshot em objeto tipado
  /// 🛡️ Inclui valores padrão para campos opcionais
  /// 🐛 Debug: Se campos estão null, usar valores padrão seguros
  factory RideRating.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RideRating(
      id: doc.id, // 🆔 ID do documento
      rideId: data['rideId'] ?? '', // 🚗 ID da corrida ou vazio
      passengerId: data['passengerId'] ?? '', // 👤 ID do passageiro ou vazio
      driverId: data['driverId'] ?? '', // 👨‍✈️ ID do motorista ou vazio
      rating: data['rating'] ?? 5, // ⭐ Nota ou 5 (máxima) como padrão
      comment: data['comment'], // 📝 Comentário ou null
      tags: List<String>.from(data['tags'] ?? []), // 🏷️ Lista de tags ou vazia
      createdAt: (data['createdAt'] as Timestamp).toDate(), // 📅 Converte timestamp
      wouldRecommend: data['wouldRecommend'] ?? true, // 👍 Padrão: sim, recomendaria
    );
  }
  
  /// 💾 Converte objeto para Map para salvar no Firestore
  /// 🔄 Serializa todos os campos para formato Firestore
  /// ⏰ Converte DateTime para Timestamp
  Map<String, dynamic> toFirestore() {
    return {
      'rideId': rideId, // 🚗 ID da corrida avaliada
      'passengerId': passengerId, // 👤 Quem avaliou
      'driverId': driverId, // 👨‍✈️ Quem foi avaliado
      'rating': rating, // ⭐ Nota de 1 a 5
      'comment': comment, // 📝 Comentário opcional
      'tags': tags, // 🏷️ Tags selecionadas
      'createdAt': Timestamp.fromDate(createdAt), // ⏰ Quando avaliou
      'wouldRecommend': wouldRecommend, // 👍 Se recomenda
    };
  }
  
  /// 📝 Getter para texto descritivo da nota
  /// 🔄 Retorna: String descrevendo a qualidade baseada na nota
  /// 🎯 Usado para: Mostrar texto amigável ao usuário
  /// 🐛 Debug: "Sem avaliação" = rating fora do range 1-5
  String get ratingText {
    switch (rating) {
      case 1:
        return 'Muito ruim'; // 😞 Experiência muito negativa
      case 2:
        return 'Ruim'; // 😕 Experiência negativa
      case 3:
        return 'Regular'; // 😐 Experiência neutra
      case 4:
        return 'Bom'; // 😊 Experiência positiva
      case 5:
        return 'Excelente'; // 🤩 Experiência excepcional
      default:
        return 'Sem avaliação'; // ❓ Valor inválido
    }
  }
}

/// ⭐ Serviço de Avaliações do Vello
/// 🎯 Gerencia todo o sistema de avaliações de corridas
/// 📊 Permite avaliar motoristas e obter estatísticas
/// 🔥 Integração completa com Firebase para dados em tempo real
/// 🐛 Debug: Logs detalhados de todas as operações de avaliação
class RatingService {
  /// 🔥 Instância do Firestore para operações de banco
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// 🔐 Instância do Firebase Auth para autenticação
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  /// 👤 Getter para UID do usuário atual
  /// 🔄 Retorna: UID string (nunca null - uso do operador !)
  /// ⚠️ CUIDADO: Pode gerar exception se usuário não estiver logado
  /// 🐛 Debug: Se der erro aqui, verificar autenticação antes de chamar métodos
  static String get _userId => _auth.currentUser!.uid;
  
  /// 📂 Getter para coleção de avaliações
  /// 🔄 Retorna: CollectionReference sempre válida
  /// 🎯 Coleção global de todas as avaliações do sistema
  static CollectionReference get _ratingsCollection =>
      _firestore.collection('avaliacoes');
  
  /// 🏷️ Tags pré-definidas para avaliação
  /// 📋 Lista de aspectos positivos que podem ser selecionados
  /// 🎯 Facilita avaliação rápida sem digitação
  /// 💡 Pode ser expandida conforme feedback dos usuários
  static const List<String> availableTags = [
    'Pontual', // ⏰ Chegou no horário combinado
    'Educado', // 😊 Tratamento respeitoso e cordial
    'Carro limpo', // 🧽 Veículo bem cuidado e higienizado
    'Direção segura', // 🛡️ Condução prudente e responsável
    'Música boa', // 🎵 Playlist agradável durante a viagem
    'Ar condicionado', // ❄️ Climatização adequada
    'Conversação agradável', // 💬 Papo interessante e respeitoso
    'Silencioso', // 🤫 Respeitou preferência por silêncio
    'Profissional', // 👔 Comportamento adequado ao serviço
    'Prestativo', // 🤝 Disposto a ajudar quando necessário
  ];
  
  /// ⭐ Avaliar motorista após corrida finalizada
  /// 📝 Parâmetros: rideId, driverId, rating obrigatórios; comment opcional
  /// 📝 tags e wouldRecommend obrigatórios para análise completa
  /// 🔄 Retorna: true se avaliou com sucesso, false se erro
  /// 📊 Atualiza também o status da corrida para incluir nota
  /// 🐛 Debug: false = erro de autenticação, Firestore ou corrida já avaliada
  static Future<bool> rateDriver({
    required String rideId, // 🚗 ID da corrida a avaliar
    required String driverId, // 👨‍✈️ ID do motorista a avaliar
    required int rating, // ⭐ Nota de 1 a 5 estrelas
    String? comment, // 📝 Comentário opcional
    required List<String> tags, // 🏷️ Tags positivas selecionadas
    required bool wouldRecommend, // 👍 Se recomendaria o motorista
  }) async {
    try {
      // 🏗️ Cria objeto da avaliação
      final rideRating = RideRating(
        id: '', // 🆔 Será preenchido pelo Firestore
        rideId: rideId,
        passengerId: _userId, // 👤 Usuário atual fazendo a avaliação
        driverId: driverId,
        rating: rating,
        comment: comment,
        tags: tags,
        createdAt: DateTime.now(), // ⏰ Timestamp atual
        wouldRecommend: wouldRecommend,
      );
      
      // 💾 Salva avaliação na coleção
      await _ratingsCollection.add(rideRating.toFirestore());
      
      // 📊 Atualiza status da corrida para indicar que foi avaliada
      await _firestore.collection('corridas').doc(rideId).update({
        'rated': true, // ✅ Flag indicando que corrida foi avaliada
        'rating': rating, // ⭐ Nota dada (para consulta rápida)
      });
      
      return true; // ✅ Avaliação salva com sucesso
    } catch (e) {
      // ❌ Log de erro detalhado
      // 🔧 CORREÇÃO: Usar string literal para context pois variável não existe
      LoggerService.info('Erro ao avaliar motorista: $e', context: 'RATING_SERVICE');
      return false; // 🚫 Falha na avaliação
    }
  }
  
  /// 🔍 Verificar se corrida já foi avaliada
  /// 📝 Parâmetro: rideId - ID da corrida a verificar
  /// 🔄 Retorna: true se já foi avaliada, false se ainda não
  /// 🎯 Usado para: Evitar avaliações duplas, mostrar/ocultar botão avaliar
  /// 🐛 Debug: false = corrida não avaliada ou erro na consulta
  static Future<bool> hasRatedRide(String rideId) async {
    try {
      // 🔍 Busca avaliações da corrida feitas pelo usuário atual
      final query = await _ratingsCollection
          .where('rideId', isEqualTo: rideId) // 🚗 Corrida específica
          .where('passengerId', isEqualTo: _userId) // 👤 Pelo usuário atual
          .get();
          
      // 🔄 Retorna true se encontrou alguma avaliação
      return query.docs.isNotEmpty;
    } catch (e) {
      // ❌ Log de erro
      LoggerService.info('Erro ao verificar avaliação: $e', context: 'RATING_SERVICE');
      return false; // 🚫 Assume não avaliado em caso de erro
    }
  }
  
  /// 📋 Obter avaliação específica de uma corrida
  /// 📝 Parâmetro: rideId - ID da corrida
  /// 🔄 Retorna: RideRating se encontrou, null se não existe
  /// 🎯 Usado para: Mostrar avaliação já feita, permitir edição
  /// 🐛 Debug: null = corrida não avaliada ou erro na consulta
  static Future<RideRating?> getRideRating(String rideId) async {
    try {
      // 🔍 Busca avaliação específica do usuário para a corrida
      final query = await _ratingsCollection
          .where('rideId', isEqualTo: rideId) // 🚗 Corrida específica
          .where('passengerId', isEqualTo: _userId) // 👤 Pelo usuário atual
          .limit(1) // 🔢 Apenas uma avaliação (deveria ser única)
          .get();
          
      // 🔍 Verifica se encontrou alguma avaliação
      if (query.docs.isNotEmpty) {
        return RideRating.fromFirestore(query.docs.first); // 🔄 Converte primeira
      }
      return null; // 🚫 Nenhuma avaliação encontrada
    } catch (e) {
      // ❌ Log de erro
      LoggerService.info('Erro ao buscar avaliação: $e', context: 'RATING_SERVICE');
      return null; // 🚫 Null em caso de erro
    }
  }
  
  /// 📋 Listar todas as avaliações do usuário
  /// 🔄 Retorna: Stream<List<RideRating>> com atualizações em tempo real
  /// 📅 Ordenado por data de criação (mais recentes primeiro)
  /// 💡 Use StreamBuilder para UI reativa
  /// 🐛 Debug: Stream vazio = sem avaliações ou erro de autenticação
  static Stream<List<RideRating>> getUserRatings() {
    return _ratingsCollection
        .where('passengerId', isEqualTo: _userId) // 👤 Apenas do usuário atual
        .orderBy('createdAt', descending: true) // 📅 Mais recentes primeiro
        .snapshots() // 🔄 Stream de mudanças em tempo real
        .map((snapshot) => snapshot.docs
            .map((doc) => RideRating.fromFirestore(doc)) // 🔄 Converte documentos
            .toList());
  }
  
  /// 📊 Obter estatísticas das avaliações do usuário
  /// 🔄 Retorna: RatingStats com análise completa
  /// 📈 Inclui: total, média, distribuição, tags mais usadas
  /// 🎯 Usado para: Tela de estatísticas, análise de padrões
  /// 🐛 Debug: RatingStats vazio = sem avaliações ou erro na consulta
  static Future<RatingStats> getUserRatingStats() async {
    try {
      // 📊 Busca todas as avaliações do usuário
      final query = await _ratingsCollection
          .where('passengerId', isEqualTo: _userId) // 👤 Apenas do usuário
          .get();
          
      // 🔍 Verifica se tem avaliações
      if (query.docs.isEmpty) {
        // 📊 Retorna estatísticas vazias
        return RatingStats(
          totalRatings: 0,
          averageRating: 0,
          ratingDistribution: {},
          commonTags: [],
        );
      }
      
      // 🔄 Converte documentos para objetos
      final ratings = query.docs.map((doc) => RideRating.fromFirestore(doc)).toList();
      
      // 📊 Inicializa contadores para estatísticas
      Map<int, int> distribution = {}; // 📈 Distribuição por nota (1-5)
      double totalRating = 0; // 📊 Soma das notas para média
      Map<String, int> tagCount = {}; // 🏷️ Contador de tags usadas
      
      // 🔄 Loop pelas avaliações para calcular estatísticas
      for (final rating in ratings) {
        // 📈 Conta quantas vezes cada nota foi dada
        distribution[rating.rating] = (distribution[rating.rating] ?? 0) + 1;
        // 📊 Soma as notas para calcular média
        totalRating += rating.rating;
        
        // 🏷️ Conta quantas vezes cada tag foi usada
        for (final tag in rating.tags) {
          tagCount[tag] = (tagCount[tag] ?? 0) + 1;
        }
      }
      
      // 🏷️ Identifica tags mais comuns (top 5)
      final commonTags = tagCount.entries
          .toList() // 🔄 Converte para lista
          ..sort((a, b) => b.value.compareTo(a.value)) // 📊 Ordena por frequência
          ..take(5); // 🔢 Pega apenas as 5 mais usadas
      
      // 📊 Retorna estatísticas calculadas
      return RatingStats(
        totalRatings: ratings.length, // 🔢 Total de avaliações feitas
        averageRating: totalRating / ratings.length, // 📊 Média das notas
        ratingDistribution: distribution, // 📈 Distribuição das notas
        commonTags: commonTags.map((e) => e.key).toList(), // 🏷️ Tags mais usadas
      );
    } catch (e) {
      // ❌ Log de erro detalhado
      LoggerService.info('Erro ao calcular estatísticas: $e', context: 'RATING_SERVICE');
      // 📊 Retorna estatísticas vazias em caso de erro
      return RatingStats(
        totalRatings: 0,
        averageRating: 0,
        ratingDistribution: {},
        commonTags: [],
      );
    }
  }
}

/// 📊 Classe para estatísticas de avaliações
/// 🎯 Representa análise das avaliações feitas pelo usuário
/// 📈 Inclui totais, médias e padrões de uso
/// 🏷️ Mostra quais aspectos são mais valorizados
class RatingStats {
  /// 🔢 Total de avaliações feitas pelo usuário
  final int totalRatings;
  /// 📊 Média das notas dadas (0.0 a 5.0)
  final double averageRating;
  /// 📈 Distribuição das notas (quantas vezes cada nota foi dada)
  /// Exemplo: {5: 10, 4: 5, 3: 2, 2: 1, 1: 0}
  final Map<int, int> ratingDistribution;
  /// 🏷️ Tags mais utilizadas pelo usuário
  final List<String> commonTags;
  
  /// 🏗️ Construtor da classe RatingStats
  /// 📝 Todos os parâmetros são obrigatórios
  RatingStats({
    required this.totalRatings,
    required this.averageRating,
    required this.ratingDistribution,
    required this.commonTags,
  });
  
  /// 📊 Getter para média formatada
  /// 🔄 Retorna: String com uma casa decimal
  /// 🎯 Usado para: Exibir média de forma amigável na UI
  /// 💡 Exemplo: 4.7, 3.2, 5.0
  String get formattedAverage => averageRating.toStringAsFixed(1);
}