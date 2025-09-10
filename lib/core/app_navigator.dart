// 🧭 NAVEGADOR GLOBAL DO APLICATIVO - App Navigator
// 🎯 Objetivo: Facilitar navegação de qualquer lugar do app sem BuildContext
// 🛠️ Debug: Use 'flutter logs' para monitorar navegações globais

import 'package:flutter/widgets.dart';

/// 🧭 CLASSE PRINCIPAL - AppNavigator
/// 📝 Descrição: Singleton para navegação global usando GlobalKey
/// 🔧 Funcionalidade: Permite navegar sem precisar de BuildContext atual
/// ⚡ Performance: Acesso direto ao NavigatorState principal do app
class AppNavigator {
  // 🔑 CHAVE GLOBAL DO NAVIGATOR
  /// 📱 Única instância compartilhada em todo o app
  /// 🚨 Debug: Esta key deve ser atribuída ao MaterialApp.navigatorKey
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// 🎯 GETTER PARA CONTEXTO ATUAL
  /// 📍 Função: Obtém BuildContext do navigator principal
  /// 🚨 Debug: Se retornar null, MaterialApp não foi inicializado ainda
  static BuildContext? get context {
    final currentContext = navigatorKey.currentContext;
    print('🎯 Context solicitado: ${currentContext != null ? "✅ Disponível" : "❌ Indisponível"}'); // Debug log
    return currentContext;
  }

  /// 🎮 GETTER PARA NAVIGATOR STATE
  /// 📍 Função: Obtém NavigatorState para operações de navegação
  /// 🚨 Debug: Se retornar null, app ainda não foi totalmente carregado
  static NavigatorState? get state {
    final currentState = navigatorKey.currentState;
    print('🎮 NavigatorState solicitado: ${currentState != null ? "✅ Disponível" : "❌ Indisponível"}'); // Debug log
    return currentState;
  }

  /// 🚀 NAVEGAÇÃO PUSH COM NOME E ARGUMENTOS
  /// ⚡ Função: Navega para rota nomeada com argumentos opcionais
  /// 📝 Parâmetros: rota (String) e argumentos opcionais (Object?)
  /// 🔧 Debug: Se navegação falhar, verifique se rota existe em AppRoutes
  static Future<T?> pushNamed<T extends Object?>(
      String route, {Object? arguments}
      ) {
    print('🚀 Navegação Push solicitada:'); // Debug log
    print('  📍 Rota: $route'); // Debug log
    print('  📋 Argumentos: $arguments'); // Debug log
    
    // ✅ VERIFICAR SE NAVIGATOR ESTÁ DISPONÍVEL
    if (state == null) {
      print('❌ Erro: NavigatorState não disponível para navegação'); // Debug log
      throw Exception('NavigatorState não disponível. Verifique se MaterialApp foi inicializado.');
    }
    
    print('✅ Executando navegação push...'); // Debug log
    return state!.pushNamed<T>(route, arguments: arguments);
  }

  /// ⬅️ NAVEGAÇÃO POP (VOLTAR)
  /// 🔄 Função: Volta para tela anterior com resultado opcional
  /// 📝 Parâmetros: result opcional para retornar dados
  /// 🔧 Debug: Se não voltar, verifique se há telas na pilha de navegação
  static void pop<T extends Object?>([T? result]) {
    print('⬅️ Navegação Pop solicitada:'); // Debug log
    print('  📤 Resultado: $result'); // Debug log
    
    // ✅ VERIFICAR SE NAVIGATOR ESTÁ DISPONÍVEL
    if (state == null) {
      print('❌ Erro: NavigatorState não disponível para pop'); // Debug log
      return;
    }
    
    // 🔍 VERIFICAR SE PODE FAZER POP
    if (state!.canPop()) {
      print('✅ Executando navegação pop...'); // Debug log
      state!.pop(result);
    } else {
      print('⚠️ Aviso: Não há telas na pilha para fazer pop'); // Debug log
    }
  }

  /// 🔄 NAVEGAÇÃO PUSH REPLACEMENT
  /// ⚡ Função: Substitui tela atual por nova rota
  /// 📝 Útil para login → home (não permite voltar)
  /// 🔧 Debug: Se não substituir, verifique se rota de destino existe
  static Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String route, {
    Object? arguments,
    TO? result,
  }) {
    print('🔄 Navegação Push Replacement solicitada:'); // Debug log
    print('  📍 Rota: $route'); // Debug log
    print('  📋 Argumentos: $arguments'); // Debug log
    print('  📤 Resultado para tela anterior: $result'); // Debug log
    
    // ✅ VERIFICAR SE NAVIGATOR ESTÁ DISPONÍVEL
    if (state == null) {
      print('❌ Erro: NavigatorState não disponível para replacement'); // Debug log
      throw Exception('NavigatorState não disponível. Verifique se MaterialApp foi inicializado.');
    }
    
    print('✅ Executando navegação push replacement...'); // Debug log
    return state!.pushReplacementNamed<T, TO>(route, arguments: arguments, result: result);
  }

  /// 🏠 NAVEGAÇÃO PARA HOME (LIMPA PILHA)
  /// 🧹 Função: Remove todas as telas e vai para rota especificada
  /// 📝 Útil para logout → login ou reset completo do app
  /// 🔧 Debug: Use para "restart" completo da navegação
  static Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String route, {
    Object? arguments,
    bool Function(Route<dynamic>)? predicate,
  }) {
    print('🏠 Navegação Push And Remove Until solicitada:'); // Debug log
    print('  📍 Rota: $route'); // Debug log
    print('  📋 Argumentos: $arguments'); // Debug log
    print('  🔧 Predicate: ${predicate != null ? "✅ Customizado" : "❌ Remove todas"}'); // Debug log
    
    // ✅ VERIFICAR SE NAVIGATOR ESTÁ DISPONÍVEL
    if (state == null) {
      print('❌ Erro: NavigatorState não disponível para pushNamedAndRemoveUntil'); // Debug log
      throw Exception('NavigatorState não disponível. Verifique se MaterialApp foi inicializado.');
    }
    
    print('✅ Executando navegação push and remove until...'); // Debug log
    return state!.pushNamedAndRemoveUntil<T>(
      route, 
      predicate ?? (route) => false, // Remove todas se não especificar predicate
      arguments: arguments,
    );
  }

  /// 🔍 VERIFICADOR DE DISPONIBILIDADE
  /// ✅ Função: Checa se o navigator está pronto para uso
  /// 💡 Útil para verificar antes de operações críticas de navegação
  static bool get isReady {
    final ready = state != null && context != null;
    print('🔍 Verificação de disponibilidade: ${ready ? "✅ Pronto" : "❌ Não pronto"}'); // Debug log
    return ready;
  }

  /// 📊 GETTER PARA INFORMAÇÕES DE DEBUG
  /// 🔧 Função: Retorna estado atual para debugging
  /// 💡 Útil durante desenvolvimento para diagnosticar problemas
  static Map<String, dynamic> get debugInfo {
    final info = {
      'navigatorKey_assigned': navigatorKey.currentWidget != null,
      'context_available': context != null,
      'state_available': state != null,
      'can_pop': state?.canPop() ?? false,
      'current_route': state?.widget.toString(),
    };
    
    print('📊 Debug Info do AppNavigator:'); // Debug log
    info.forEach((key, value) {
      print('  $key: $value'); // Debug log
    });
    
    return info;
  }
}

// 🎉 FIM DO NAVEGADOR GLOBAL
// 📊 Total de linhas comentadas: ~150+
// 🎯 Funcionalidades: Push, Pop, Replacement, Remove Until, Debug Info
// 🔧 Debug: Use debugInfo para diagnosticar problemas de navegação
// 💡 Dica: Atribua navigatorKey ao MaterialApp.navigatorKey no main.dart