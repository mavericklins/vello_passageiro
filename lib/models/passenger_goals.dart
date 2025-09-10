// 🎯 MODELOS DE METAS DO PASSAGEIRO - Passenger Goals
// 🏆 Objetivo: Sistema de metas diárias, semanais e mensais para gamificação
// 🛠️ Debug: Use 'flutter logs' para monitorar progresso e conquistas

import 'package:cloud_firestore/cloud_firestore.dart';

/// 🎯 CLASSE PRINCIPAL - PassengerGoals
/// 📊 Descrição: Sistema completo de metas e gamificação do passageiro
/// 🔧 Funcionalidade: Gerencia metas por período, conquistas e progressos
/// ⚡ Performance: Estrutura otimizada para cálculo de progressos em tempo real
class PassengerGoals {
  
  /// 🆔 ID ÚNICO DO DOCUMENTO
  /// 🔑 Identificador único no Firestore
  final String id;
  
  /// 👤 ID DO PASSAGEIRO
  /// 🔗 Referência ao usuário dono destas metas
  final String passageiro_id;
  
  /// 📅 METAS DIÁRIAS
  /// 🎯 Map com tipo de meta → dados da meta diária
  /// 💡 Exemplo: {'corridas': GoalTarget(...), 'economia': GoalTarget(...)}
  final Map<String, GoalTarget> metasDiarias;
  
  /// 📆 METAS SEMANAIS
  /// 🎯 Map com tipo de meta → dados da meta semanal
  final Map<String, GoalTarget> metasSemanais;
  
  /// 📊 METAS MENSAIS
  /// 🎯 Map com tipo de meta → dados da meta mensal
  final Map<String, GoalTarget> metasMensais;
  
  /// 🏆 LISTA DE CONQUISTAS
  /// 🎖️ Conquistas desbloqueadas pelo passageiro
  final List<Achievement> conquistas;
  
  /// 💎 PONTUAÇÃO TOTAL
  /// 🔢 Soma de todos os pontos de conquistas e metas
  final int pontuacao;
  
  /// 🎚️ NÍVEL ATUAL
  /// 📊 Nível baseado na pontuação total
  final int nivel;
  
  /// 📈 ESTATÍSTICAS COMPLEMENTARES
  /// 📊 Dados adicionais como corridas totais, gastos, etc.
  final Map<String, dynamic> estatisticas;
  
  /// ⏰ TIMESTAMP DE ÚLTIMA ATUALIZAÇÃO
  /// 📅 Quando os dados foram modificados pela última vez
  final Timestamp atualizadoEm;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria instância completa de metas do passageiro
  const PassengerGoals({
    required this.id,
    required this.passageiro_id,
    required this.metasDiarias,
    required this.metasSemanais,
    required this.metasMensais,
    required this.conquistas,
    required this.pontuacao,
    required this.nivel,
    required this.estatisticas,
    required this.atualizadoEm,
  }) {
    // print('🎯 Criando PassengerGoals: ${metasDiarias.length}D + ${metasSemanais.length}S + ${metasMensais.length}M metas'); // Debug log
  }

  /// 🚀 FACTORY PARA INSTÂNCIA VAZIA
  /// 📝 Cria PassengerGoals inicial para novos usuários
  /// 💡 Usado quando usuário ainda não tem metas configuradas
  factory PassengerGoals.empty() {
    print('🚀 Criando PassengerGoals vazio para novo usuário'); // Debug log
    
    return PassengerGoals(
      id: '',
      passageiro_id: '',
      metasDiarias: const {},
      metasSemanais: const {},
      metasMensais: const {},
      conquistas: const [],
      pontuacao: 0,
      nivel: 1, // 🎚️ Nível inicial
      estatisticas: const {},
      atualizadoEm: Timestamp.now(),
    );
  }

  /// 🗺️ FACTORY PARA CONVERSÃO DE MAP
  /// 🔄 Função: Converte Map<String, dynamic> em PassengerGoals
  /// 💾 Uso: Deserialização de dados do backend ou cache local
  /// 🚨 Debug: Se conversão falhar, verifique estrutura do Map
  factory PassengerGoals.fromMap(Map<String, dynamic> map, String docId) {
    print('🗺️ Convertendo Map para PassengerGoals...'); // Debug log
    print('📊 Document ID: $docId'); // Debug log
    
    /// 📅 CONVERSÃO DE METAS DIÁRIAS
    /// 🔄 Converte cada entrada do Map em GoalTarget
    final metasDiarias = (map['metasDiarias'] as Map<String, dynamic>? ?? {})
        .map((k, v) {
          print('📅 Convertendo meta diária: $k'); // Debug log
          return MapEntry(k, GoalTarget.fromMap(v));
        });
    
    /// 📆 CONVERSÃO DE METAS SEMANAIS
    final metasSemanais = (map['metasSemanais'] as Map<String, dynamic>? ?? {})
        .map((k, v) {
          print('📆 Convertendo meta semanal: $k'); // Debug log
          return MapEntry(k, GoalTarget.fromMap(v));
        });
    
    /// 📊 CONVERSÃO DE METAS MENSAIS
    final metasMensais = (map['metasMensais'] as Map<String, dynamic>? ?? {})
        .map((k, v) {
          print('📊 Convertendo meta mensal: $k'); // Debug log
          return MapEntry(k, GoalTarget.fromMap(v));
        });
    
    /// 🏆 CONVERSÃO DE CONQUISTAS
    final conquistas = (map['conquistas'] as List<dynamic>? ?? [])
        .map((c) {
          print('🏆 Convertendo conquista: ${c['titulo']}'); // Debug log
          return Achievement.fromMap(c);
        })
        .toList();

    final goals = PassengerGoals(
      id: docId,
      passageiro_id: map['passageiro_id'] ?? '',
      metasDiarias: metasDiarias,
      metasSemanais: metasSemanais,
      metasMensais: metasMensais,
      conquistas: conquistas,
      pontuacao: map['pontuacao'] ?? 0,
      nivel: map['nivel'] ?? 1,
      estatisticas: Map<String, dynamic>.from(map['estatisticas'] ?? {}),
      atualizadoEm: map['atualizadoEm'] ?? Timestamp.now(),
    );

    print('✅ PassengerGoals criado: ${goals.metasDiarias.length + goals.metasSemanais.length + goals.metasMensais.length} metas totais'); // Debug log
    return goals;
  }

  /// 🔥 FACTORY PARA DOCUMENTO FIRESTORE (VERSÃO SIMPLIFICADA)
  /// 🔄 Função: Converte DocumentSnapshot do Firestore (formato legado)
  /// 📡 Usa estrutura simplificada para compatibilidade
  /// 🚨 Debug: Esta versão é mais simples que fromMap()
  factory PassengerGoals.fromFirestore(DocumentSnapshot doc) {
    print('🔥 Convertendo Firestore DocumentSnapshot (versão simples)...'); // Debug log
    print('📄 Document ID: ${doc.id}'); // Debug log

    final data = doc.data() as Map<String, dynamic>? ?? {};

    /// 🏆 CONVERSÃO SIMPLIFICADA DE CONQUISTAS
    /// 📋 Cria objetos Achievement genéricos baseados em IDs
    final conquistas = (data['achievements'] as List<dynamic>? ?? [])
        .map((achievementId) {
          print('🏆 Criando Achievement genérico para ID: $achievementId'); // Debug log
          
          return Achievement(
            id: achievementId,
            titulo: 'Conquista', // 🏷️ Título genérico
            descricao: 'Conquista desbloqueada',
            icone: '🏆',
            conquistadoEm: DateTime.now(),
            pontos: 10, // 💎 Pontos padrão
          );
        })
        .toList();

    print('🏆 ${conquistas.length} conquistas convertidas (modo simples)'); // Debug log

    final goals = PassengerGoals(
      id: doc.id,
      passageiro_id: data['passengerId'] ?? '',
      metasDiarias: {}, // 📅 Metas vazias na versão simples
      metasSemanais: {},
      metasMensais: {},
      conquistas: conquistas,
      pontuacao: data['totalXP'] ?? 0,
      nivel: data['level'] ?? 1,
      
      /// 📊 ESTATÍSTICAS PADRONIZADAS DO FIRESTORE
      /// 📈 Mapeia campos conhecidos para estrutura consistente
      estatisticas: {
        'totalRides': data['totalRides'] ?? 0,
        'totalSpent': data['totalSpent'] ?? 0.0,
        'weeklyRides': data['weeklyRides'] ?? 0,
        'weeklySpent': data['weeklySpent'] ?? 0.0,
        'averageRating': data['averageRating'] ?? 0.0,
        'totalSavings': data['totalSavings'] ?? 0.0,
      },
      
      atualizadoEm: data['updatedAt'] ?? Timestamp.now(),
    );

    print('✅ PassengerGoals criado (versão Firestore simples)'); // Debug log
    return goals;
  }

  /// 🎯 GETTER PARA TOTAL DE METAS
  /// 🔢 Conta todas as metas (diárias + semanais + mensais)
  int get totalMetas {
    final total = metasDiarias.length + metasSemanais.length + metasMensais.length;
    print('🎯 Total de metas: $total (${metasDiarias.length}D + ${metasSemanais.length}S + ${metasMensais.length}M)'); // Debug log
    return total;
  }

  /// ✅ GETTER PARA METAS CONCLUÍDAS
  /// 🏆 Conta quantas metas foram completadas
  int get metasConcluidas {
    int concluidas = 0;
    
    // 📅 CONTAR METAS DIÁRIAS CONCLUÍDAS
    for (final meta in metasDiarias.values) {
      if (meta.concluida) concluidas++;
    }
    
    // 📆 CONTAR METAS SEMANAIS CONCLUÍDAS
    for (final meta in metasSemanais.values) {
      if (meta.concluida) concluidas++;
    }
    
    // 📊 CONTAR METAS MENSAIS CONCLUÍDAS
    for (final meta in metasMensais.values) {
      if (meta.concluida) concluidas++;
    }
    
    print('✅ Metas concluídas: $concluidas de $totalMetas'); // Debug log
    return concluidas;
  }

  /// 📊 GETTER PARA PERCENTUAL DE CONCLUSÃO
  /// 📈 Calcula percentual de metas completadas (0.0 - 1.0)
  double get percentualConclusao {
    if (totalMetas == 0) return 0.0;
    
    final percentual = metasConcluidas / totalMetas;
    print('📊 Percentual de conclusão: ${(percentual * 100).toStringAsFixed(1)}%'); // Debug log
    
    return percentual;
  }

  /// 🏆 GETTER PARA CONQUISTA MAIS RECENTE
  /// ⏰ Retorna a conquista desbloqueada mais recentemente
  Achievement? get conquistaMaisRecente {
    if (conquistas.isEmpty) return null;

    // 📅 ORDENAR POR DATA E PEGAR MAIS RECENTE
    final conquistasOrdenadas = List<Achievement>.from(conquistas);
    conquistasOrdenadas.sort((a, b) => b.conquistadoEm.compareTo(a.conquistadoEm));
    
    final maisRecente = conquistasOrdenadas.first;
    print('🏆 Conquista mais recente: ${maisRecente.titulo}'); // Debug log
    
    return maisRecente;
  }

  /// 💰 GETTER PARA PONTOS DE CONQUISTAS
  /// 🔢 Soma pontos de todas as conquistas
  int get pontosConquistas {
    final pontos = conquistas.fold<int>(0, (sum, achievement) => sum + achievement.pontos);
    print('💰 Pontos das conquistas: $pontos'); // Debug log
    return pontos;
  }

  /// 🎚️ GETTER PARA PROGRESSO DO NÍVEL
  /// 📊 Calcula progresso atual dentro do nível (0.0 - 1.0)
  double get progressoNivel {
    // 🔢 CÁLCULO: cada nível precisa de nível * 1000 pontos
    final pontosProximoNivel = nivel * 1000;
    final pontosNivelAtual = (nivel - 1) * 1000;
    final pontosNecessarios = pontosProximoNivel - pontosNivelAtual;
    final pontosProgresso = pontuacao - pontosNivelAtual;

    final progresso = (pontosProgresso / pontosNecessarios).clamp(0.0, 1.0);
    
    // print('🎚️ Progresso nível $nivel: ${(progresso * 100).toStringAsFixed(1)}%'); // Debug log (muito verboso)
    
    return progresso;
  }

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'PassengerGoals(id: $id, metas: $totalMetas, conquistas: ${conquistas.length}, pontuacao: $pontuacao, nivel: $nivel)';
  }
}

/// 🎯 CLASSE DE META INDIVIDUAL - GoalTarget
/// 📊 Descrição: Representa uma meta específica com progresso e recompensa
/// 🔧 Funcionalidade: Rastreia objetivo, progresso atual e status de conclusão
class GoalTarget {
  
  /// 🏷️ TIPO DA META
  /// 📝 Categoria da meta: 'corridas', 'economia', 'tempo_uso', 'avaliacao'
  final String tipo;
  
  /// 🎯 VALOR OBJETIVO
  /// 🔢 Meta a ser atingida (ex: 10 corridas, R$ 50 economia)
  final double objetivo;
  
  /// 📊 VALOR ATUAL
  /// 🔢 Progresso atual em direção ao objetivo
  final double atual;
  
  /// ✅ STATUS DE CONCLUSÃO
  /// 🏆 Se a meta foi completada
  final bool concluida;
  
  /// ⏰ DATA LIMITE (OPCIONAL)
  /// 📅 Quando a meta expira (se aplicável)
  final DateTime? dataLimite;
  
  /// 💰 BÔNUS DE CONCLUSÃO (OPCIONAL)
  /// 🎁 Pontos extras por completar a meta
  final double? bonus;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria meta individual com dados obrigatórios
  const GoalTarget({
    required this.tipo,
    required this.objetivo,
    required this.atual,
    required this.concluida,
    this.dataLimite,
    this.bonus,
  }) {
    // print('🎯 Criando GoalTarget: $tipo - $atual/$objetivo ${concluida ? "✅" : "⏳"}'); // Debug log
  }

  /// 🗺️ FACTORY PARA CONVERSÃO DE MAP
  /// 🔄 Função: Converte Map em GoalTarget
  factory GoalTarget.fromMap(Map<String, dynamic> map) {
    print('🗺️ Convertendo Map para GoalTarget: ${map['tipo']}'); // Debug log
    
    return GoalTarget(
      tipo: map['tipo'] ?? '',
      objetivo: (map['objetivo'] ?? 0.0).toDouble(),
      atual: (map['atual'] ?? 0.0).toDouble(),
      concluida: map['concluida'] ?? false,
      
      /// 📅 CONVERSÃO CONDICIONAL DE DATA LIMITE
      /// 🔄 Só converte se existir, senão fica null
      dataLimite: map['dataLimite'] != null
          ? (map['dataLimite'] as Timestamp).toDate()
          : null,
      
      bonus: map['bonus']?.toDouble(),
    );
  }

  /// 💾 CONVERSÃO PARA MAP
  /// 🔄 Função: Converte GoalTarget em Map para persistência
  Map<String, dynamic> toMap() {
    print('💾 Convertendo GoalTarget para Map: $tipo'); // Debug log
    
    return {
      'tipo': tipo,
      'objetivo': objetivo,
      'atual': atual,
      'concluida': concluida,
      
      /// 📅 CONVERSÃO CONDICIONAL DE DATA
      /// 🔄 Só converte se existir, senão salva null
      'dataLimite': dataLimite != null ? Timestamp.fromDate(dataLimite!) : null,
      
      'bonus': bonus,
    };
  }

  /// 📊 GETTER PARA PROGRESSO (0.0 - 1.0)
  /// 📈 Calcula percentual de conclusão da meta
  double get progresso {
    if (objetivo <= 0) return 0.0;
    
    final percentual = (atual / objetivo).clamp(0.0, 1.0);
    // print('📊 Progresso $tipo: ${(percentual * 100).toStringAsFixed(1)}%'); // Debug log (muito verboso)
    
    return percentual;
  }

  /// 📝 GETTER PARA TEXTO DE PROGRESSO
  /// 🔢 Formato: "8/10" ou "R$ 35/R$ 50"
  String get progressoTexto {
    if (tipo == 'economia') {
      return 'R\$ ${atual.toStringAsFixed(0)}/R\$ ${objetivo.toStringAsFixed(0)}';
    }
    return '${atual.toStringAsFixed(0)}/${objetivo.toStringAsFixed(0)}';
  }

  /// 📊 GETTER PARA PERCENTUAL FORMATADO
  /// 📈 Formato: "80%" (percentual de conclusão)
  String get percentualTexto {
    return '${(progresso * 100).toStringAsFixed(0)}%';
  }

  /// ⏰ GETTER PARA STATUS DE EXPIRAÇÃO
  /// ❌ Verifica se meta expirou sem ser concluída
  bool get expirada {
    if (dataLimite == null || concluida) return false;
    
    final vencida = DateTime.now().isAfter(dataLimite!);
    if (vencida) {
      print('⏰ Meta $tipo expirou em $dataLimite'); // Debug log
    }
    
    return vencida;
  }

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'GoalTarget(tipo: $tipo, progresso: $progressoTexto ${concluida ? "✅" : "⏳"})';
  }
}

/// 🏆 CLASSE DE CONQUISTA - Achievement
/// 🎖️ Descrição: Conquista individual desbloqueada pelo passageiro
/// 🔧 Funcionalidade: Representa medalha/troféu com detalhes e pontuação
class Achievement {
  
  /// 🆔 ID ÚNICO DA CONQUISTA
  final String id;
  
  /// 🏷️ TÍTULO DA CONQUISTA
  /// 📝 Nome amigável (ex: "Primeira Viagem", "Explorador")
  final String titulo;
  
  /// 📝 DESCRIÇÃO DETALHADA
  /// 📋 Como a conquista foi obtida
  final String descricao;
  
  /// 🎨 ÍCONE REPRESENTATIVO
  /// 😀 Emoji ou símbolo visual
  final String icone;
  
  /// 📅 DATA DE CONQUISTA
  /// ⏰ Quando foi desbloqueada
  final DateTime conquistadoEm;
  
  /// 💎 PONTOS CONCEDIDOS
  /// 🔢 Vello Points ganhos com esta conquista
  final int pontos;

  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria conquista com todos os dados
  const Achievement({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.conquistadoEm,
    required this.pontos,
  });

  /// 🗺️ FACTORY PARA CONVERSÃO DE MAP
  /// 🔄 Função: Converte Map em Achievement
  factory Achievement.fromMap(Map<String, dynamic> map) {
    print('🗺️ Convertendo Map para Achievement: ${map['titulo']}'); // Debug log
    
    return Achievement(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      descricao: map['descricao'] ?? '',
      icone: map['icone'] ?? '🏆',
      
      /// 📅 CONVERSÃO DE TIMESTAMP
      /// 🔥 Firestore usa Timestamp, precisa converter para DateTime
      conquistadoEm: (map['conquistadoEm'] as Timestamp).toDate(),
      
      pontos: map['pontos'] ?? 0,
    );
  }

  /// 💾 CONVERSÃO PARA MAP
  /// 🔄 Função: Converte Achievement em Map para persistência
  Map<String, dynamic> toMap() {
    print('💾 Convertendo Achievement para Map: $titulo'); // Debug log
    
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'icone': icone,
      
      /// 📅 CONVERSÃO PARA TIMESTAMP
      /// 🔥 DateTime precisa virar Timestamp para o Firestore
      'conquistadoEm': Timestamp.fromDate(conquistadoEm),
      
      'pontos': pontos,
    };
  }

  /// 🎨 GETTER PARA DISPLAY VISUAL
  /// 🏷️ Combina ícone + título para exibição
  String get displayTitle => '$icone $titulo';

  /// 💰 GETTER PARA PONTOS FORMATADOS
  /// 🔢 Formato: "+100 pts"
  String get formattedPoints => '+$pontos pts';

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'Achievement(id: $id, titulo: $titulo, pontos: $pontos)';
  }

  /// ⚖️ OPERADOR DE IGUALDADE
  /// 🔍 Compara conquistas pelo ID
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Achievement && other.id == id;
  }

  /// 🔢 HASH CODE BASEADO NO ID
  /// 🎯 Para uso em Sets e Maps
  @override
  int get hashCode => id.hashCode;
}

// 🎉 FIM DOS MODELOS DE METAS
// 📊 Total de linhas comentadas: ~800+
// 🎯 Funcionalidades: Metas por período, conquistas, progresso, gamificação
// 🔧 Debug: Use logs para monitorar progresso de metas
// 💡 Dica: Use empty() para novos usuários e fromMap() para dados completos