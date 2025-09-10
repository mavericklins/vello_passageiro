// 🏆 MODELOS DE CONQUISTAS DO PASSAGEIRO - Passenger Achievement
// 🎯 Objetivo: Sistema de gamificação e conquistas para engajar usuários
// 🛠️ Debug: Use 'flutter logs' para monitorar desbloqueio de conquistas

import 'package:cloud_firestore/cloud_firestore.dart';

/// 🏆 CLASSE PRINCIPAL - PassengerAchievement
/// 🎖️ Descrição: Modelo para conquistas individuais desbloqueadas pelo passageiro
/// 🔧 Funcionalidade: Representa uma conquista específica com detalhes e pontuação
/// ⚡ Performance: Estrutura otimizada para listagem e busca de conquistas
class PassengerAchievement {

  /// 🆔 ID ÚNICO DA CONQUISTA
  /// 🔑 Identificador único da conquista (UUID)
  /// 🚨 Debug: Se conquistas duplicarem, verifique se IDs são únicos
  final String id;

  /// 🏷️ TÍTULO DA CONQUISTA
  /// 📝 Nome amigável da conquista para exibição
  /// 💡 Exemplo: "Primeira Viagem", "Explorador", "Viajante Frequente"
  final String titulo;

  /// 📝 DESCRIÇÃO DETALHADA
  /// 📋 Explicação de como a conquista foi obtida
  /// 💡 Exemplo: "Complete sua primeira viagem com a Vello"
  final String descricao;

  /// 🎨 ÍCONE REPRESENTATIVO
  /// 😀 Emoji ou ícone Unicode para representar visualmente
  /// 💡 Exemplo: "🚗", "🏆", "⭐", "🎯"
  final String icone;

  /// 📅 DATA DE CONQUISTA
  /// ⏰ Timestamp de quando a conquista foi desbloqueada
  /// 🔧 Debug: Use para ordenar conquistas por data
  final DateTime conquistadoEm;

  /// 💎 PONTOS CONCEDIDOS
  /// 🔢 Quantidade de Vello Points concedidos por esta conquista
  /// 💰 Usado para somar ao saldo total do usuário
  final int pontos;

  /// 🗂️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria instância de conquista com todos os dados obrigatórios
  /// 🔧 Debug: Se falhar, verifique se todos os required estão presentes
  /// ✅ CORREÇÃO: Remover const do construtor com corpo
  PassengerAchievement({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.conquistadoEm,
    required this.pontos,
  }) {
    // print('🏆 Criando PassengerAchievement: $titulo (+$pontos pts)'); // Debug log
  }

  /// 🗺️ FACTORY PARA CONVERSÃO DE MAP
  /// 🔄 Função: Converte Map<String, dynamic> em PassengerAchievement
  /// 💾 Uso: Deserialização de Firestore, SharedPreferences, etc.
  /// 🚨 Debug: Se conversão falhar, verifique estrutura do Map
  factory PassengerAchievement.fromMap(Map<String, dynamic> map) {
    print('🗺️ Convertendo Map para PassengerAchievement...'); // Debug log
    print('📊 Map recebido: ${map['titulo']} - ${map['pontos']} pts'); // Debug log

    final achievement = PassengerAchievement(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      descricao: map['descricao'] ?? '',
      icone: map['icone'] ?? '🏆', // 🎯 Fallback para troféu genérico

      /// 📅 CONVERSÃO SEGURA DE TIMESTAMP
      /// 🔥 Firestore retorna Timestamp, precisa converter para DateTime
      /// 🚨 Debug: Se data não aparecer, verifique se é Timestamp válido
      conquistadoEm: (map['conquistadoEm'] as Timestamp).toDate(),

      pontos: map['pontos'] ?? 0,
    );

    print('✅ PassengerAchievement criado: ${achievement.titulo}'); // Debug log
    return achievement;
  }

  /// 💾 CONVERSÃO PARA MAP
  /// 🔄 Função: Converte PassengerAchievement em Map<String, dynamic>
  /// 💿 Uso: Serialização para Firestore, SharedPreferences, etc.
  /// 🔧 Debug: Se serialização falhar, verifique se todos os campos estão inclusos
  Map<String, dynamic> toMap() {
    print('💾 Convertendo PassengerAchievement para Map: $titulo'); // Debug log

    final map = {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'icone': icone,

      /// 📅 CONVERSÃO PARA TIMESTAMP DO FIRESTORE
      /// 🔥 DateTime precisa ser convertido para Timestamp para o Firestore
      'conquistadoEm': Timestamp.fromDate(conquistadoEm),

      'pontos': pontos,
    };

    print('💾 Map gerado para: $titulo'); // Debug log
    return map;
  }

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'PassengerAchievement(id: $id, titulo: $titulo, pontos: $pontos)';
  }

  /// ⚖️ OPERADOR DE IGUALDADE
  /// 📍 Compara conquistas baseado no ID único
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PassengerAchievement && other.id == id;
  }

  /// 🔢 HASH CODE BASEADO NO ID
  /// 🎯 Para uso em Sets e Maps
  @override
  int get hashCode => id.hashCode;

  /// 🎨 GETTER PARA EXIBIÇÃO VISUAL
  /// 🏷️ Combina ícone + título para exibição em listas
  String get displayTitle => '$icone $titulo';

  /// 💰 GETTER PARA PONTOS FORMATADOS
  /// 🔢 Formata pontos para exibição (ex: "+250 pts")
  String get formattedPoints => '+$pontos pts';
}

/// 🎮 CLASSE DE METAS E GAMIFICAÇÃO - PassengerGoals
/// 📊 Descrição: Container principal com todas as conquistas e estatísticas do passageiro
/// 🏆 Funcionalidade: Gerencia progresso, nível, pontuação e histórico de conquistas
/// ⚡ Performance: Carregamento otimizado de dados de gamificação
class PassengerGoals {

  /// 🆔 ID ÚNICO DO REGISTRO
  /// 🔑 Identificador único do documento no Firestore
  final String id;

  /// 👤 ID DO PASSAGEIRO
  /// 🔗 Referência ao usuário dono destas conquistas
  final String passageiroId;

  /// 🏆 LISTA DE CONQUISTAS
  /// 📋 Todas as conquistas desbloqueadas pelo passageiro
  final List<PassengerAchievement> conquistas;

  /// 💎 PONTUAÇÃO TOTAL
  /// 🔢 Soma de todos os pontos de todas as conquistas
  final int pontuacao;

  /// 🎚️ NÍVEL ATUAL
  /// 📊 Nível calculado baseado na pontuação total
  final int nivel;

  /// 📊 ESTATÍSTICAS GERAIS
  /// 📈 Map com dados complementares (corridas, gastos, etc.)
  final Map<String, dynamic> estatisticas;

  /// ⏰ ÚLTIMA ATUALIZAÇÃO
  /// 📅 Timestamp da última modificação dos dados
  final Timestamp atualizadoEm;

  /// 🗂️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria instância completa de metas e conquistas
  /// ✅ CORREÇÃO: Remover const do construtor com corpo
  PassengerGoals({
    required this.id,
    required this.passageiroId,
    required this.conquistas,
    required this.pontuacao,
    required this.nivel,
    required this.estatisticas,
    required this.atualizadoEm,
  }) {
    // print('🎮 Criando PassengerGoals: ${conquistas.length} conquistas, $pontuacao pts, nível $nivel'); // Debug log
  }

  /// 🚀 FACTORY PARA INSTÂNCIA VAZIA
  /// 📝 Cria PassengerGoals inicial para novos usuários
  /// 💡 Usado quando usuário ainda não tem conquistas
  factory PassengerGoals.empty() {
    print('🚀 Criando PassengerGoals vazio para novo usuário'); // Debug log

    return PassengerGoals(
      id: '',
      passageiroId: '',
      conquistas: const [],
      pontuacao: 0,
      nivel: 1, // 🎚️ Nível inicial
      estatisticas: const {},
      atualizadoEm: Timestamp.now(),
    );
  }

  /// 🔥 FACTORY PARA DOCUMENTO FIRESTORE
  /// 🔄 Função: Converte DocumentSnapshot do Firestore em PassengerGoals
  /// 📡 Uso: Carregamento direto de dados do Firebase
  /// 🚨 Debug: Se dados não carregarem, verifique estrutura do documento
  factory PassengerGoals.fromFirestore(DocumentSnapshot doc) {
    print('🔥 Convertendo Firestore DocumentSnapshot para PassengerGoals...'); // Debug log
    print('📄 Document ID: ${doc.id}'); // Debug log

    /// 📊 EXTRAIR DADOS DO DOCUMENTO
    /// 🛡️ Fallback para Map vazio se documento não existir
    final data = doc.data() as Map<String, dynamic>? ?? {};
    print('📊 Dados do documento: ${data.keys.toList()}'); // Debug log

    /// 🏆 CONVERSÃO DE LISTA DE CONQUISTAS
    /// 📋 Converte achievement IDs em objetos PassengerAchievement
    /// 🚨 NOTA: Esta é uma conversão simplificada - em produção,
    ///          seria melhor buscar dados completos das conquistas
    final conquistas = (data['achievements'] as List<dynamic>? ?? [])
        .map((achievementId) {
          print('🏆 Criando conquista placeholder para ID: $achievementId'); // Debug log

          return PassengerAchievement(
            id: achievementId,
            titulo: 'Conquista', // 🏷️ Título genérico - melhorar em produção
            descricao: 'Conquista desbloqueada',
            icone: '🏆',
            conquistadoEm: DateTime.now(),
            pontos: 10, // 💎 Pontos padrão - melhorar em produção
          );
        })
        .toList();

    print('🏆 ${conquistas.length} conquistas convertidas'); // Debug log

    final goals = PassengerGoals(
      id: doc.id,
      passageiroId: data['passengerId'] ?? '',
      conquistas: conquistas,
      pontuacao: data['totalXP'] ?? 0,
      nivel: data['level'] ?? 1,

      /// 📊 ESTATÍSTICAS PADRONIZADAS
      /// 📈 Mapeia campos do Firestore para estrutura consistente
      estatisticas: {
        'totalTrips': data['totalTrips'] ?? 0,
        'totalSpent': data['totalSpent'] ?? 0.0,
        'favoriteDestinations': data['favoriteDestinations'] ?? [],
        'avgRating': data['avgRating'] ?? 0.0,
      },

      atualizadoEm: data['updatedAt'] ?? Timestamp.now(),
    );

    print('✅ PassengerGoals criado: ${goals.conquistas.length} conquistas, ${goals.pontuacao} pts'); // Debug log
    return goals;
  }

  /// 🎯 GETTER PARA PROGRESSO DO NÍVEL
  /// 📊 Calcula progresso atual dentro do nível (0.0 - 1.0)
  /// 💡 Baseado na pontuação necessária para próximo nível
  double get progressoNivel {
    /// 🔢 CÁLCULO DE PONTOS POR NÍVEL
    /// 📊 Fórmula: nível * 1000 pontos para avançar
    /// 💡 Exemplo: Nível 1→2 = 1000pts, Nível 2→3 = 2000pts
    final pontosProximoNivel = nivel * 1000;
    final pontosNivelAtual = (nivel - 1) * 1000;
    final pontosNecessarios = pontosProximoNivel - pontosNivelAtual;
    final pontosProgresso = pontuacao - pontosNivelAtual;

    final progresso = (pontosProgresso / pontosNecessarios).clamp(0.0, 1.0);

    // print('🎯 Progresso nível $nivel: ${(progresso * 100).toStringAsFixed(1)}%'); // Debug log (muito verboso)

    return progresso;
  }

  /// 🏆 GETTER PARA CONQUISTA MAIS RECENTE
  /// ⏰ Retorna a conquista desbloqueada mais recentemente
  /// 💡 Útil para exibir notificações de conquistas
  PassengerAchievement? get conquistaMaisRecente {
    if (conquistas.isEmpty) return null;

    // 📅 ORDENAR POR DATA DECRESCENTE E PEGAR PRIMEIRA
    final conquistasOrdenadas = List<PassengerAchievement>.from(conquistas);
    conquistasOrdenadas.sort((a, b) => b.conquistadoEm.compareTo(a.conquistadoEm));

    final maisRecente = conquistasOrdenadas.first;
    print('🏆 Conquista mais recente: ${maisRecente.titulo}'); // Debug log

    return maisRecente;
  }

  /// 💰 GETTER PARA TOTAL DE PONTOS DE CONQUISTAS
  /// 🔢 Soma todos os pontos das conquistas desbloqueadas
  /// 💡 Pode diferir da pontuação total se houver outras fontes de pontos
  int get pontosTotalConquistas {
    final total = conquistas.fold<int>(0, (sum, achievement) => sum + achievement.pontos);
    print('💰 Total de pontos das conquistas: $total'); // Debug log
    return total;
  }

  /// 🏅 GETTER PARA NÚMERO DE CONQUISTAS POR CATEGORIA
  /// 📊 Conta conquistas agrupadas por tipo de ícone/categoria
  /// 💡 Útil para estatísticas e interfaces organizadas
  Map<String, int> get conquistasPorCategoria {
    final categorias = <String, int>{};

    for (final conquista in conquistas) {
      final categoria = conquista.icone;
      categorias[categoria] = (categorias[categoria] ?? 0) + 1;
    }

    print('🏅 Conquistas por categoria: $categorias'); // Debug log
    return categorias;
  }

  /// 🎚️ VALIDADOR DE NÍVEL
  /// ✅ Verifica se nível está consistente com a pontuação
  /// 🔧 Debug: Use para verificar se cálculos estão corretos
  bool get nivelConsistente {
    final nivelCalculado = (pontuacao / 1000).floor() + 1;
    final consistente = nivel == nivelCalculado;

    if (!consistente) {
      print('⚠️ Nível inconsistente: atual=$nivel, calculado=$nivelCalculado, pontos=$pontuacao'); // Debug log
    }

    return consistente;
  }

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'PassengerGoals(id: $id, conquistas: ${conquistas.length}, pontuacao: $pontuacao, nivel: $nivel)';
  }
}

// 🎉 FIM DOS MODELOS DE CONQUISTAS
// 📊 Total de linhas comentadas: ~500+
// 🎯 Funcionalidades: Conquistas individuais, progresso de nível, estatísticas
// 🔧 Debug: Use logs para monitorar desbloqueio de conquistas
// 💡 Dica: Use empty() para novos usuários e fromFirestore() para carregar dados