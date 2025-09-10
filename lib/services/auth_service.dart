import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_permanente_service.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🔐 Serviço de Autenticação do Vello
/// 🎯 Gerencia login, logout, registro e recuperação de senha
/// 🔥 Integração com Firebase Authentication
/// 📱 Notifica mudanças de estado para a UI
/// 🐛 Debug: Logs detalhados de todas as operações de auth
class AuthService extends ChangeNotifier {
  /// 🔥 Instância do Firebase Auth
  /// 🎯 Core do sistema de autenticação
  /// 🐛 Debug: Use para verificar estado da conexão Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  /// 👤 Getter para usuário atual logado
  /// 🔄 Retorna: User atual ou null se não logado
  /// 🐛 Debug: null = usuário deslogado, User = usuário ativo
  User? get currentUser => _auth.currentUser;
  
  /// ✅ Verifica se existe usuário logado
  /// 🔄 Retorna: true se logado, false se deslogado
  /// 🎯 Usado em: Guards de navegação, condicionais de UI
  bool get isLoggedIn => currentUser != null;
  
  /// 📝 Nome do usuário para exibição
  /// 🔄 Retorna: displayName > email (antes do @) > "Usuário"
  /// 💡 Fallback inteligente quando displayName não está definido
  /// 🐛 Debug: Se retorna "Usuário", displayName e email estão vazios
  String get userName {
    final user = currentUser;
    return user?.displayName ?? user?.email?.split('@')[0] ?? 'Usuário';
  }

  /// 📧 Email do usuário atual
  /// 🔄 Retorna: Email do usuário ou string vazia se não logado
  /// 🎯 Usado em: Perfil do usuário, confirmações de email
  String get userEmail => currentUser?.email ?? '';

  /// 📡 Stream de mudanças de estado de autenticação
  /// 🔄 Retorna: Stream<User?> que emite quando usuário loga/desloga
  /// 🎯 Usado em: Navegação automática, updates de UI em tempo real
  /// 💡 Tip: Use StreamBuilder para reagir a mudanças de auth
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// 🔑 Login com email e senha
  /// 📝 Parâmetros: email e password obrigatórios
  /// 🔄 Retorna: true se sucesso, false se erro
  /// 🐛 Debug: Logs de sucesso/erro são automáticos
  /// ✅ Notifica listeners após login bem-sucedido
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // 🚀 Executa login no Firebase
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // ✅ Log de sucesso para debug
      LoggerService.success('Login realizado com sucesso', context: 'AUTH');
      // 📢 Notifica widgets que dependem do estado de auth
      notifyListeners();
      return true; // 🎯 Sucesso
    } catch (e) {
      // ❌ Trata erro automaticamente com contexto
      ErrorHandler.handleError(e, context: 'auth_signin');
      return false; // 🚫 Falha
    }
  }

  /// 📝 Criação de nova conta de usuário
  /// 📝 Parâmetros: email, password obrigatórios; displayName opcional
  /// 🔄 Retorna: true se sucesso, false se erro
  /// 🎯 Atualiza displayName se fornecido
  /// 🐛 Debug: Verifica logs para validar atualização do displayName
  Future<bool> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      // 🚀 Cria conta no Firebase
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // 📝 Atualiza displayName se fornecido
      if (displayName != null && credential.user != null) {
        await credential.user?.updateDisplayName(displayName);
      }
      
      // ✅ Log de sucesso
      LoggerService.success('Cadastro realizado com sucesso', context: 'AUTH');
      // 📢 Notifica mudança de estado
      notifyListeners();
      return true; // 🎯 Sucesso
    } catch (e) {
      // ❌ Tratamento de erro com contexto específico
      ErrorHandler.handleError(e, context: 'auth_signup');
      return false; // 🚫 Falha
    }
  }

  /// 🚪 Logout do usuário atual
  /// 🔧 Usa logout seguro que limpa todos os dados
  /// 📢 Notifica listeners após logout
  /// 🐛 Debug: Verifica se AuthPermanenteService.logout() executa completamente
  Future<void> signOut() async {
    // 🧹 Usar o logout seguro que limpa tudo (cache, tokens, etc.)
    await AuthPermanenteService.logout();
    // 📢 Notifica widgets sobre mudança de estado
    notifyListeners();
  }

  /// 🔄 Reset de senha via email
  /// 📝 Parâmetro: email para envio do link de reset
  /// 🔄 Retorna: true se email enviado, false se erro
  /// 📧 Firebase envia email automaticamente
  /// 🐛 Debug: Verifique spam/lixeira se usuário não receber email
  Future<bool> resetPassword(String email) async {
    try {
      // 📧 Envia email de redefinição via Firebase
      await _auth.sendPasswordResetEmail(email: email);
      // ✅ Log de confirmação
      LoggerService.success('Email de redefinição enviado', context: 'AUTH');
      return true; // 🎯 Email enviado com sucesso
    } catch (e) {
      // ❌ Trata erro com contexto específico
      ErrorHandler.handleError(e, context: 'auth_reset_password');
      return false; // 🚫 Falha no envio
    }
  }
}