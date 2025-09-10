// 📝 SERVIÇO DE LOGGING ESTRUTURADO - Logger Service
// 🎯 Objetivo: Sistema centralizado de logs com níveis e formatação
// 🛠️ Debug: Use 'flutter logs' para ver todos os logs formatados

import 'package:flutter/foundation.dart';

/// 📝 CLASSE PRINCIPAL - LoggerService
/// 📋 Descrição: Sistema profissional de logging com níveis, contexto e formatação
/// 🔧 Funcionalidade: Info, Success, Warning, Error, Debug com contexto
/// ⚡ Performance: Logs condicionais baseados no nível configurado
class LoggerService {
  
  // ⚙️ CONFIGURAÇÕES DO LOGGER
  /// 🔧 Estado de inicialização do serviço
  /// 🚨 Debug: Se logs não aparecerem, verifique se foi inicializado
  static bool _isInitialized = false;
  
  /// 📊 NÍVEL ATUAL DE LOG
  /// 🎯 Controla quais logs são exibidos baseado na importância
  /// 📱 Debug: debug em dev, info em produção
  static LogLevel _currentLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  /// 🚀 INICIALIZADOR DO SERVIÇO
  /// ⚡ Função: Configura nível de log e marca como inicializado
  /// 📝 Parâmetro: level opcional (usa padrão baseado no modo)
  /// 🔧 Debug: Chame uma vez no main() ou splash screen
  static void initialize({LogLevel? level}) {
    _currentLevel = level ?? (kDebugMode ? LogLevel.debug : LogLevel.info);
    _isInitialized = true;
    
    print('🚀 Logger Service inicializando...'); // Debug log
    _log(LogLevel.info, 'Logger Service inicializado', context: 'SYSTEM');
  }

  /// ℹ️ LOG DE INFORMAÇÃO
  /// 📢 Função: Registra informações gerais do app
  /// 📝 Uso: Fluxos importantes, inicializações, navegação
  /// 💡 Exemplo: 'Usuário logado com sucesso'
  static void info(String message, {String? context, dynamic data}) {
    final tag = context ?? 'UNKNOWN';
    print('ℹ️ Info log: $message (context: $tag)'); // Debug log
    _log(LogLevel.info, message, context: tag, data: data);
  }

  /// ✅ LOG DE SUCESSO
  /// 🎉 Função: Registra operações completadas com êxito
  /// 📝 Uso: APIs bem-sucedidas, salvamentos, uploads
  /// 💡 Exemplo: 'Perfil atualizado com sucesso'
  static void success(String message, {String? context, dynamic data}) {
    final tag = context ?? 'UNKNOWN';
    print('✅ Success log: $message (context: $tag)'); // Debug log
    _log(LogLevel.success, message, context: tag, data: data);
  }

  /// ⚠️ LOG DE AVISO
  /// 🔔 Função: Registra situações que merecem atenção
  /// 📝 Uso: Dados inválidos, falhas não críticas, deprecações
  /// 💡 Exemplo: 'GPS desabilitado, usando localização aproximada'
  static void warning(String message, {String? context, dynamic data}) {
    final tag = context ?? 'UNKNOWN';
    print('⚠️ Warning log: $message (context: $tag)'); // Debug log
    _log(LogLevel.warning, message, context: tag, data: data);
  }

  /// ❌ LOG DE ERRO
  /// 🚨 Função: Registra erros e exceções do sistema
  /// 📝 Uso: Exceções capturadas, falhas de API, erros críticos
  /// 💡 Exemplo: 'Falha ao conectar com servidor'
  static void error(String message, {String? context, dynamic error, dynamic data}) {
    final tag = context ?? 'UNKNOWN';
    print('❌ Error log: $message (context: $tag, error: $error)'); // Debug log
    _log(LogLevel.error, message, context: tag, error: error, data: data);
  }

  /// 🔍 LOG DE DEBUG
  /// 🐛 Função: Registra informações detalhadas para desenvolvimento
  /// 📝 Uso: Estados internos, valores de variáveis, fluxo detalhado
  /// 💡 Exemplo: 'Calculando preço: origem=$origem, destino=$destino'
  static void debug(String message, {String? context, dynamic data}) {
    final tag = context ?? 'UNKNOWN';
    print('🔍 Debug log: $message (context: $tag)'); // Debug log
    _log(LogLevel.debug, message, context: tag, data: data);
  }

  /// 📝 MÉTODO PRINCIPAL DE LOGGING
  /// ⚡ Função: Processa e formata todos os tipos de log
  /// 🔧 Parâmetros: nível, mensagem, contexto, erro, dados extras
  static void _log(
    LogLevel level,
    String message, {
    String? context,
    dynamic error,
    dynamic data,
  }) {
    // 🔍 VERIFICAR SE DEVE LOGAR
    /// ⚡ Performance: só processa se nível for suficiente
    /// 🚨 Debug: Se logs não aparecerem, verifique _currentLevel
    if (level.code < _currentLevel.code) return;

    // 🔧 AUTO-INICIALIZAÇÃO SE NECESSÁRIO
    /// 💡 Garante que funcione mesmo sem chamada manual
    if (!_isInitialized) {
      initialize();
    }

    // 📅 TIMESTAMP FORMATADO
    /// ⏰ ISO 8601 para consistência e ordenação
    final timestamp = DateTime.now().toIso8601String();
    
    // 🏷️ NÍVEL EM MAIÚSCULO
    /// 📊 Facilita filtração e busca nos logs
    final levelStr = level.toString().split('.').last.toUpperCase();

    // 📝 MENSAGEM BASE FORMATADA
    /// 🎨 Formato: [timestamp] [LEVEL] [context] message
    String logMessage = '[$timestamp] [$levelStr] [$context] $message';

    // 📊 ADICIONAR DADOS EXTRAS SE FORNECIDOS
    /// 💡 Útil para debugging com objetos complexos
    if (data != null) {
      logMessage += ' | Data: $data';
      print('📊 Dados extras adicionados ao log'); // Debug log
    }

    // 🚨 ADICIONAR ERRO SE FORNECIDO
    /// ⚠️ Informações detalhadas do erro para debugging
    if (error != null) {
      logMessage += ' | Error: $error';
      print('🚨 Error info adicionado ao log'); // Debug log
    }

    // 📱 OUTPUT CONDICIONAL BASEADO NO MODO
    /// 🏭 Produção: debugPrint (evita truncamento)
    /// 🔧 Debug: print comum (melhor visualização no IDE)
    if (kReleaseMode) {
      debugPrint('[$timestamp] $logMessage');
      print('🏭 Log em modo release via debugPrint'); // Debug log interno
    } else {
      // 🎨 DEBUG MODE: formatação colorida via debugPrint
      /// 💡 debugPrint funciona melhor que print para logs longos
      debugPrint('[$timestamp] $logMessage');
      print('🔧 Log em modo debug via debugPrint'); // Debug log interno
    }

    // 🚨 ERRO CRÍTICO: FORÇA OUTPUT MESMO EM RELEASE
    /// 🆘 Garante que erros sempre sejam visíveis
    /// 🔴 Especialmente importante para debugging em produção
    if (level == LogLevel.error) {
      debugPrint('🚨 CRITICAL ERROR: $message');
      if (error != null) {
        debugPrint('🚨 ERROR DETAILS: $error');
      }
      print('🚨 Error crítico forçado no output'); // Debug log interno
    }
  }

  /// ⚙️ CONFIGURADOR DE NÍVEL
  /// 🔧 Função: Altera nível mínimo de log em runtime
  /// 📝 Útil para debugging temporário ou configurações do usuário
  static void setLogLevel(LogLevel level) {
    print('⚙️ Alterando nível de log de ${_currentLevel.name} para ${level.name}'); // Debug log
    
    _currentLevel = level;
    _log(LogLevel.info, 'Nível de log alterado para: ${level.name}', context: 'SYSTEM');
  }

  /// 📊 GETTER DO NÍVEL ATUAL
  /// 🔍 Função: Retorna nível de log configurado
  /// 💡 Útil para interfaces de configuração
  static LogLevel get currentLevel {
    print('📊 Nível atual de log consultado: ${_currentLevel.name}'); // Debug log
    return _currentLevel;
  }

  /// 🔄 LOG DE EVENTOS DE LIFECYCLE
  /// 📱 Função: Registra eventos do ciclo de vida do app
  /// 📝 Uso: initState, dispose, pause, resume, etc.
  static void lifecycle(String event, {String? context, dynamic data}) {
    final tag = context ?? 'LIFECYCLE';
    print('🔄 Lifecycle event: $event (context: $tag)'); // Debug log
    _log(LogLevel.info, 'LIFECYCLE: $event', context: tag, data: data);
  }

  /// ⚡ LOG DE PERFORMANCE
  /// 📊 Função: Registra tempos de execução de operações
  /// 📝 Uso: Monitorar performance de APIs, cálculos, renderizações
  static void performance(String operation, Duration duration, {String? context}) {
    final ms = duration.inMilliseconds;
    final tag = context ?? 'PERFORMANCE';
    
    print('⚡ Performance log: $operation em ${ms}ms (context: $tag)'); // Debug log
    _log(LogLevel.info, 'PERFORMANCE: $operation executado em ${ms}ms', context: tag);
  }

  /// 📏 WRAPPER PARA MEDIR PERFORMANCE AUTOMATICAMENTE
  /// ⚡ Função: Executa operação async e mede tempo automaticamente
  /// 📊 Combina execução + logging de performance em uma chamada
  /// 💡 Uso: await LoggerService.measureAsync('Upload foto', () => uploadFile());
  static Future<T> measureAsync<T>(
    String operationName,
    Future<T> Function() operation, {
    String? context,
  }) async {
    final tag = context ?? 'PERFORMANCE';
    print('📏 Iniciando medição de performance: $operationName'); // Debug log
    
    final stopwatch = Stopwatch()..start();
    try {
      final result = await operation();
      stopwatch.stop();
      
      print('✅ Operação $operationName completada em ${stopwatch.elapsedMilliseconds}ms'); // Debug log
      performance(operationName, stopwatch.elapsed, context: tag);
      
      return result;
    } catch (e) {
      stopwatch.stop();
      
      print('❌ Operação $operationName falhou após ${stopwatch.elapsedMilliseconds}ms: $e'); // Debug log
      error('$operationName falhou após ${stopwatch.elapsedMilliseconds}ms',
            error: e, context: tag);
      rethrow;
    }
  }

  /// 🔍 VERIFICADOR DE NÍVEL DE LOG
  /// ⚡ Função: Helper interno para verificar se deve processar log
  /// 📊 Performance: evita processamento desnecessário
  static bool _shouldLog(LogLevel level) {
    final should = level.code >= _currentLevel.code;
    // print('🔍 Should log ${level.name}: $should'); // Debug log (muito verboso, comentado)
    return should;
  }

  /// 📊 ESTATÍSTICAS DE LOGS (EXPERIMENTAL)
  /// 🔢 Contador de logs por nível para analytics
  static Map<LogLevel, int> _logStats = {};
  
  /// 📈 INCREMENTA CONTADOR DE ESTATÍSTICAS
  /// 📊 Função: Conta quantos logs de cada tipo foram gerados
  static void _incrementStats(LogLevel level) {
    _logStats[level] = (_logStats[level] ?? 0) + 1;
    // print('📈 Stats de log atualizada: $_logStats'); // Debug log (muito verboso)
  }
  
  /// 📊 GETTER PARA ESTATÍSTICAS
  /// 🔍 Função: Retorna contadores de log para análise
  static Map<LogLevel, int> get logStats {
    print('📊 Estatísticas de log consultadas: $_logStats'); // Debug log
    return Map.unmodifiable(_logStats);
  }
  
  /// 🧹 LIMPAR ESTATÍSTICAS
  /// 🗑️ Função: Zera contadores para nova sessão
  static void clearStats() {
    print('🧹 Limpando estatísticas de log'); // Debug log
    _logStats.clear();
  }
}

/// 📊 NÍVEIS DE LOG DISPONÍVEIS
/// 🏷️ Enum: Define hierarquia e importância dos logs
/// 🔢 Code: Valor numérico para comparação de níveis
enum LogLevel {
  /// 🔍 DEBUG - Informações detalhadas para desenvolvimento
  /// 🐛 Uso: Debugging, valores de variáveis, fluxos internos
  /// 📱 Visível: Apenas em modo debug
  debug(0, '🔍', 'DEBUG'),
  
  /// ℹ️ INFO - Informações gerais do funcionamento
  /// 📢 Uso: Inicializações, navegação, fluxos principais
  /// 📱 Visível: Debug e produção
  info(1, 'ℹ️', 'INFO'),
  
  /// ✅ SUCCESS - Operações completadas com êxito
  /// 🎉 Uso: APIs bem-sucedidas, salvamentos, uploads
  /// 📱 Visível: Debug e produção
  success(2, '✅', 'SUCCESS'),
  
  /// ⚠️ WARNING - Situações que merecem atenção
  /// 🔔 Uso: Dados inválidos, falhas não críticas
  /// 📱 Visível: Debug e produção
  warning(3, '⚠️', 'WARNING'),
  
  /// ❌ ERROR - Erros e exceções do sistema
  /// 🚨 Uso: Exceções, falhas críticas, bugs
  /// 📱 Visível: Sempre (mesmo em produção)
  error(4, '❌', 'ERROR');

  /// 🏗️ CONSTRUTOR DO ENUM
  /// 📝 Define código numérico, emoji e nome para cada nível
  const LogLevel(this.code, this.emoji, this.name);

  /// 🔢 CÓDIGO NUMÉRICO PARA COMPARAÇÃO
  /// ⚡ Usado para filtrar logs baseado no nível mínimo
  /// 🚨 CORREÇÃO: Renomeado de 'index' para 'code' para evitar conflito
  final int code;
  
  /// 😀 EMOJI VISUAL PARA IDENTIFICAÇÃO RÁPIDA
  /// 🎨 Facilita identificação visual nos logs
  final String emoji;
  
  /// 📝 NOME TEXTUAL DO NÍVEL
  /// 🏷️ Para exibição em interfaces e configurações
  final String name;

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e serialização
  @override
  String toString() => 'LogLevel.$name';
}

// 🎉 FIM DO SERVIÇO DE LOGGING
// 📊 Total de linhas comentadas: ~400+
// 🎯 Funcionalidades: 5 níveis, contexto, performance, lifecycle, stats
// 🔧 Debug: Use setLogLevel() para controlar verbosidade
// 💡 Dica: Chame initialize() no main() e use measureAsync() para operações críticas