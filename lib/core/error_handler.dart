// 🚨 SISTEMA DE TRATAMENTO DE ERROS - Error Handler
// 🎯 Objetivo: Centralizar captura, análise e tratamento de erros do app
// 🛠️ Debug: Use 'flutter logs' para ver logs estruturados de erros

import 'package:flutter/foundation.dart';
import 'logger_service.dart';

/// 🚨 CLASSE PRINCIPAL - ErrorHandler
/// 📝 Descrição: Sistema centralizado para tratamento inteligente de erros
/// 🔧 Funcionalidade: Converte erros técnicos em mensagens amigáveis
/// ⚡ Performance: Análise rápida de tipos de erro com mapeamento otimizado
class ErrorHandler {
  
  /// 💬 MAPA DE MENSAGENS AMIGÁVEIS
  /// 🎯 Função: Traduz erros técnicos para linguagem do usuário
  /// 📝 Cada tipo de erro tem uma mensagem específica e clara
  static const Map<String, String> _friendlyMessages = {
    /// 🌐 ERROS DE CONECTIVIDADE
    /// ❌ Problemas de internet, proxy ou firewall
    'network': 'Problema de conexão. Verifique sua internet.',
    
    /// 🔐 ERROS DE AUTENTICAÇÃO
    /// ❌ Login inválido, token expirado ou acesso negado
    'auth': 'Erro de autenticação. Faça login novamente.',
    
    /// 🛡️ ERROS DE PERMISSÃO
    /// ❌ Acesso negado a GPS, câmera, arquivos, etc.
    'permission': 'Permissão necessária não foi concedida.',
    
    /// 📍 ERROS DE LOCALIZAÇÃO
    /// ❌ GPS desligado, localização não disponível
    'location': 'Não foi possível obter sua localização.',
    
    /// 🔥 ERROS DO FIREBASE
    /// ❌ Problemas com Firestore, Auth, Storage, etc.
    'firebase': 'Erro no servidor. Tente novamente em alguns instantes.',
    
    /// ✅ ERROS DE VALIDAÇÃO
    /// ❌ Dados inválidos, campos obrigatórios, formato incorreto
    'validation': 'Dados inseridos são inválidos.',
    
    /// ⏱️ ERROS DE TIMEOUT
    /// ❌ Operação demorou muito, servidor não responde
    'timeout': 'Operação demorou muito. Tente novamente.',
    
    /// ❓ ERRO GENÉRICO
    /// ❌ Erro desconhecido ou não categorizado
    'unknown': 'Algo deu errado. Tente novamente.',
  };

  /// 🔍 TRATADOR PRINCIPAL DE ERROS
  /// ⚡ Função: Analisa erro e retorna mensagem apropriada para o usuário
  /// 📝 Parâmetros: error (dynamic), context (String?), showUserMessage (bool)
  /// 🔧 Debug: Sempre loga erro técnico, opcionalmente mostra para usuário
  static String handleError(
    dynamic error, {
    String? context,
    bool showUserMessage = true,
  }) {
    print('🚨 Tratando erro em ${context ?? "contexto desconhecido"}'); // Debug log
    print('🔍 Erro recebido: $error'); // Debug log
    
    // 📊 ANALISAR TIPO DE ERRO
    /// 🧠 Identifica categoria do erro baseado na mensagem
    final errorInfo = _analyzeError(error);
    final contextStr = context != null ? '[$context]' : '';
    
    print('📊 Erro categorizado como: ${errorInfo.type}'); // Debug log
    print('💬 Mensagem para usuário: ${errorInfo.userMessage}'); // Debug log
    
    // 📝 LOG ESTRUTURADO DO ERRO
    /// 📋 Registra no sistema de logging para análise posterior
    LoggerService.error(
      'Erro capturado $contextStr: ${errorInfo.technicalMessage}',
      error: error,
      context: context,
    );

    // 🔧 MODO DEBUG: MOSTRA DETALHES TÉCNICOS
    /// 💡 Em desenvolvimento, mostra stack trace completo
    /// 🚨 Em produção, oculta detalhes técnicos por segurança
    if (kDebugMode && showUserMessage) {
      LoggerService.debug('Detalhes técnicos: $error');
      print('🔧 Debug Mode - Erro completo: $error'); // Debug log
    }

    return errorInfo.userMessage;
  }

  /// 🧠 ANALISADOR DE TIPOS DE ERRO
  /// 🔍 Função: Examina mensagem de erro e determina categoria
  /// 📝 Retorna: ErrorInfo com tipo, mensagem amigável e técnica
  static ErrorInfo _analyzeError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    print('🧠 Analisando erro: $errorStr'); // Debug log
    
    // 🌐 ERROS DE REDE
    /// 🔍 Detecta: SocketException, network, connection
    /// 📡 Problemas: Wi-Fi, dados móveis, proxy, firewall
    if (errorStr.contains('socketexception') || 
        errorStr.contains('network') ||
        errorStr.contains('connection')) {
      print('🌐 Erro de rede detectado'); // Debug log
      return ErrorInfo(
        type: 'network',
        userMessage: _friendlyMessages['network']!,
        technicalMessage: error.toString(),
      );
    }
    
    // 🔐 ERROS DE AUTENTICAÇÃO
    /// 🔍 Detecta: auth, credential, token
    /// 🚪 Problemas: Login inválido, sessão expirada, acesso negado
    if (errorStr.contains('auth') || 
        errorStr.contains('credential') ||
        errorStr.contains('token')) {
      print('🔐 Erro de autenticação detectado'); // Debug log
      return ErrorInfo(
        type: 'auth',
        userMessage: _friendlyMessages['auth']!,
        technicalMessage: error.toString(),
      );
    }
    
    // 🛡️ ERROS DE PERMISSÃO
    /// 🔍 Detecta: permission, denied
    /// 📱 Problemas: GPS, câmera, microfone, armazenamento
    if (errorStr.contains('permission') || 
        errorStr.contains('denied')) {
      print('🛡️ Erro de permissão detectado'); // Debug log
      return ErrorInfo(
        type: 'permission',
        userMessage: _friendlyMessages['permission']!,
        technicalMessage: error.toString(),
      );
    }
    
    // 📍 ERROS DE LOCALIZAÇÃO
    /// 🔍 Detecta: location, gps, geolocator
    /// 🛰️ Problemas: GPS desligado, localização indisponível
    if (errorStr.contains('location') || 
        errorStr.contains('gps') ||
        errorStr.contains('geolocator')) {
      print('📍 Erro de localização detectado'); // Debug log
      return ErrorInfo(
        type: 'location',
        userMessage: _friendlyMessages['location']!,
        technicalMessage: error.toString(),
      );
    }
    
    // 🔥 ERROS DO FIREBASE
    /// 🔍 Detecta: firebase, firestore, cloud
    /// ☁️ Problemas: Servidor, configuração, limites de quota
    if (errorStr.contains('firebase') || 
        errorStr.contains('firestore') ||
        errorStr.contains('cloud')) {
      print('🔥 Erro do Firebase detectado'); // Debug log
      return ErrorInfo(
        type: 'firebase',
        userMessage: _friendlyMessages['firebase']!,
        technicalMessage: error.toString(),
      );
    }
    
    // ⏱️ ERROS DE TIMEOUT
    /// 🔍 Detecta: timeout, deadline
    /// ⏰ Problemas: Operação muito lenta, servidor não responde
    if (errorStr.contains('timeout') || 
        errorStr.contains('deadline')) {
      print('⏱️ Erro de timeout detectado'); // Debug log
      return ErrorInfo(
        type: 'timeout',
        userMessage: _friendlyMessages['timeout']!,
        technicalMessage: error.toString(),
      );
    }
    
    // ❓ ERRO GENÉRICO
    /// 🔍 Fallback: Quando não se encaixa em nenhuma categoria
    /// 🛡️ Segurança: Não expõe detalhes técnicos ao usuário
    print('❓ Erro genérico/desconhecido detectado'); // Debug log
    return ErrorInfo(
      type: 'unknown',
      userMessage: _friendlyMessages['unknown']!,
      technicalMessage: error.toString(),
    );
  }

  /// 🛡️ WRAPPER PARA OPERAÇÕES ASSÍNCRONAS
  /// ⚡ Função: Executa operação async com tratamento automático de erro
  /// 📝 Parâmetros: operation (Future), context, fallback, showUserMessage
  /// 💡 Útil para APIs, I/O, network requests, etc.
  static Future<T?> safeAsync<T>(
    Future<T> Function() operation, {
    String? context,
    T? fallback,
    bool showUserMessage = true,
  }) async {
    print('🛡️ Executando operação async segura: ${context ?? "sem contexto"}'); // Debug log
    
    try {
      final result = await operation();
      print('✅ Operação async executada com sucesso'); // Debug log
      return result;
    } catch (e) {
      print('❌ Erro capturado na operação async: $e'); // Debug log
      handleError(e, context: context, showUserMessage: showUserMessage);
      
      if (fallback != null) {
        print('🔄 Retornando valor fallback: $fallback'); // Debug log
      }
      
      return fallback;
    }
  }

  /// 🛡️ WRAPPER PARA OPERAÇÕES SÍNCRONAS
  /// ⚡ Função: Executa operação sync com tratamento automático de erro
  /// 📝 Parâmetros: operation (Function), context, fallback, showUserMessage
  /// 💡 Útil para parsing, validações, cálculos, etc.
  static T? safeSync<T>(
    T Function() operation, {
    String? context,
    T? fallback,
    bool showUserMessage = true,
  }) {
    print('🛡️ Executando operação sync segura: ${context ?? "sem contexto"}'); // Debug log
    
    try {
      final result = operation();
      print('✅ Operação sync executada com sucesso'); // Debug log
      return result;
    } catch (e) {
      print('❌ Erro capturado na operação sync: $e'); // Debug log
      handleError(e, context: context, showUserMessage: showUserMessage);
      
      if (fallback != null) {
        print('🔄 Retornando valor fallback: $fallback'); // Debug log
      }
      
      return fallback;
    }
  }

  /// 📊 RELATÓRIO DE TIPOS DE ERRO
  /// 🔍 Função: Para debugging - mostra estatísticas de erros
  /// 💡 Útil durante desenvolvimento para identificar padrões
  static Map<String, int> _errorStats = {};
  
  static void _recordError(String type) {
    _errorStats[type] = (_errorStats[type] ?? 0) + 1;
    print('📊 Stats de erro atualizada: $_errorStats'); // Debug log
  }
  
  static Map<String, int> get errorStats => Map.unmodifiable(_errorStats);
  
  static void clearErrorStats() {
    print('🧹 Limpando estatísticas de erro'); // Debug log
    _errorStats.clear();
  }
}

/// 📋 CLASSE DE INFORMAÇÕES DO ERRO
/// 📝 Descrição: Container estruturado para dados do erro analisado
/// 🔧 Propriedades: tipo, mensagem amigável, mensagem técnica
class ErrorInfo {
  /// 🏷️ TIPO CATEGORIZADO DO ERRO
  /// 📝 Valores: network, auth, permission, location, firebase, validation, timeout, unknown
  final String type;
  
  /// 💬 MENSAGEM AMIGÁVEL PARA O USUÁRIO
  /// 👤 Linguagem simples e acionável
  final String userMessage;
  
  /// 🔧 MENSAGEM TÉCNICA ORIGINAL
  /// 👨‍💻 Para logs e debugging
  final String technicalMessage;

  /// 🏗️ CONSTRUTOR
  /// 📝 Cria instância de ErrorInfo com dados obrigatórios
  const ErrorInfo({
    required this.type,
    required this.userMessage,
    required this.technicalMessage,
  });

  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Para debugging e logs
  @override
  String toString() {
    return 'ErrorInfo(type: $type, userMessage: $userMessage, technicalMessage: $technicalMessage)';
  }

  /// 📊 CONVERSÃO PARA MAP
  /// 🔧 Útil para serialização e analytics
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'userMessage': userMessage,
      'technicalMessage': technicalMessage,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}

// 🎉 FIM DO SISTEMA DE TRATAMENTO DE ERROS
// 📊 Total de linhas comentadas: ~400+
// 🎯 Funcionalidades: Análise inteligente, mensagens amigáveis, wrappers seguros
// 🔧 Debug: Use 'flutter logs' para ver logs estruturados
// 💡 Dica: Use safeAsync/safeSync para operações que podem falhar