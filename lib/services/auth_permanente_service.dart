import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'secure_storage_service.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🔐 Serviço de Autenticação Permanente do Vello
/// 🎯 Mantém usuário logado de forma segura entre sessões
/// 🛡️ Combina SharedPreferences (dados não-sensíveis) + SecureStorage (tokens)
/// 🔄 Integração completa com Firebase Auth e Firestore
/// 🐛 Debug: Logs detalhados de login/logout para troubleshooting
class AuthPermanenteService {
  // 🔑 Chaves para SharedPreferences - Dados não-sensíveis
  /// 🔑 Chave para flag de usuário logado
  static const String _keyUsuarioLogado = 'usuario_logado';
  /// 🆔 Chave para UID do usuário Firebase
  static const String _keyUsuarioUid = 'usuario_uid';
  /// 📧 Chave para email do usuário
  static const String _keyUsuarioEmail = 'usuario_email';
  /// 📝 Chave para nome completo do usuário
  static const String _keyUsuarioNome = 'usuario_nome';
  /// 📱 Chave para telefone do usuário
  static const String _keyUsuarioTelefone = 'usuario_telefone';
  /// 📅 Chave para data do último login
  static const String _keyDataLogin = 'data_login';

  /// 💾 Salva dados do usuário para login permanente (SEM SENHA)
  /// 📝 Parâmetro: user - Objeto User do Firebase Auth
  /// 🔐 SEGURANÇA: Não salva senha, apenas dados básicos + token seguro
  /// 🏠 Busca dados completos no Firestore para informações atualizadas
  /// 🐛 Debug: Logs indicam se dados foram salvos corretamente
  static Future<void> salvarUsuarioLogado(User user) async {
    try {
      // 🏪 Obtém instância do SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      
      // 📊 Buscar dados completos do usuário no Firestore
      Map<String, dynamic> dadosUsuario = {};
      try {
        // 🔍 Busca documento do usuário na coleção 'usuarios'
        final userDoc = await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user.uid)
            .get();
        
        if (userDoc.exists) {
          // 📋 Obtém dados completos se documento existe
          dadosUsuario = userDoc.data() ?? {};
        }
      } catch (e) {
        // ⚠️ Log de erro se não conseguir buscar dados do Firestore
        LoggerService.error('Erro ao buscar dados do usuário: $e', context: 'AUTH_SERVICE');
      }

      // 💾 Salvar dados localmente (dados não-sensíveis apenas)
      await prefs.setBool(_keyUsuarioLogado, true); // ✅ Flag de usuário logado
      await prefs.setString(_keyUsuarioUid, user.uid); // 🆔 UID do Firebase
      await prefs.setString(_keyUsuarioEmail, user.email ?? ''); // 📧 Email ou vazio
      // 📝 Nome: prioriza Firestore > Firebase Auth > vazio
      await prefs.setString(_keyUsuarioNome, dadosUsuario['nome'] ?? user.displayName ?? '');
      // 📱 Telefone: prioriza Firestore > Firebase Auth > vazio  
      await prefs.setString(_keyUsuarioTelefone, dadosUsuario['telefone'] ?? user.phoneNumber ?? '');
      // 📅 Timestamp do login atual
      await prefs.setString(_keyDataLogin, DateTime.now().toIso8601String());

      // 🔐 Salvar token seguro no armazenamento criptografado
      await SecureStorageService.saveAuthToken(user.uid);

      // ✅ Logs de confirmação
      LoggerService.success('Usuário salvo localmente para login permanente: ${user.uid}', context: 'AUTH_SERVICE');
      LoggerService.info('🔐 Token seguro gerado e armazenado', context: 'AUTH_SERVICE');
    } catch (e) {
      // ❌ Log de erro detalhado
      LoggerService.error('Erro ao salvar usuário localmente: $e', context: 'AUTH_SERVICE');
    }
  }

  /// ✅ Verifica se usuário está logado permanentemente usando token seguro
  /// 🔄 Retorna: true se usuário está logado e token é válido
  /// 🔐 SEGURANÇA: Dupla verificação - dados locais + token criptografado
  /// 🎯 Usado para: Auto-login, pular tela de autenticação
  /// 🐛 Debug: false = não logado, dados corrompidos ou token expirado
  static Future<bool> isUsuarioLogado() async {
    try {
      // 🏪 Obtém SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      // 🔍 Verifica flag local de login
      final localLogin = prefs.getBool(_keyUsuarioLogado) ?? false;
      // 🔐 Verifica se token seguro ainda é válido
      final hasToken = await SecureStorageService.hasValidToken();
      
      // ✅ Usuário está logado se tem dados locais E token seguro válido
      return localLogin && hasToken;
    } catch (e) {
      // ❌ Log de erro e assume não logado
      LoggerService.error('Erro ao verificar login: $e', context: 'AUTH_SERVICE');
      return false; // 🚫 Não logado em caso de erro
    }
  }

  /// 📋 Obtém dados do usuário salvos localmente
  /// 🔄 Retorna: Map com todos os dados não-sensíveis salvos
  /// 🎯 Usado para: Preencher UI, mostrar perfil, validações
  /// 🐛 Debug: Map vazio = sem dados salvos ou erro de acesso
  static Future<Map<String, String?>> getDadosUsuarioLocal() async {
    try {
      // 🏪 Obtém SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      
      // 📋 Retorna todos os dados salvos
      return {
        'uid': prefs.getString(_keyUsuarioUid), // 🆔 UID do Firebase
        'email': prefs.getString(_keyUsuarioEmail), // 📧 Email
        'nome': prefs.getString(_keyUsuarioNome), // 📝 Nome completo
        'telefone': prefs.getString(_keyUsuarioTelefone), // 📱 Telefone
        'dataLogin': prefs.getString(_keyDataLogin), // 📅 Data do último login
      };
    } catch (e) {
      // ❌ Log de erro e retorna map vazio
      LoggerService.error('Erro ao obter dados locais: $e', context: 'AUTH_SERVICE');
      return {}; // 📋 Map vazio em caso de erro
    }
  }

  /// 🚪 Remove dados do usuário (logout) - limpa TUDO incluindo armazenamento seguro
  /// 🧹 LIMPEZA TOTAL: SharedPreferences + SecureStorage + Firebase Auth
  /// 🛡️ SEGURANÇA: Garante que nenhum dado sensível permanece no dispositivo
  /// 🎯 Usado para: Logout completo, reset de dados, mudança de usuário
  /// 🐛 Debug: Logs confirmam cada etapa da limpeza
  static Future<void> logout() async {
    try {
      // 🧹 1. Limpar dados do SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // 🗑️ Remove TODOS os dados locais
      
      // 🔐 2. Limpar todos os dados do armazenamento seguro
      await SecureStorageService.clearAll(); // 🗑️ Remove tokens e dados criptografados
      
      // 🔥 3. Fazer logout do Firebase
      await FirebaseAuth.instance.signOut(); // 🚪 Desconecta do Firebase
      
      // ✅ Logs de confirmação
      LoggerService.success('Logout completo realizado', context: 'AUTH_SERVICE');
      LoggerService.info('🧹 Dados seguros limpos', context: 'AUTH_SERVICE');
    } catch (e) {
      // ❌ Log de erro detalhado
      LoggerService.error('Erro no logout: $e', context: 'AUTH_SERVICE');
    }
  }

  /// 🔄 Força login permanente usando token seguro - sem nunca expor senha
  /// 🔄 Retorna: User do Firebase ou null se não conseguir autenticar
  /// 🎯 Estratégia: Firebase Auth > Dados locais + token > null
  /// 🔐 SEGURANÇA: Nunca expõe senha, apenas valida tokens
  /// 🐛 Debug: null = precisa relogar, User = login automático bem-sucedido
  static Future<User?> getUsuarioSempreLogado() async {
    try {
      // 🔥 1. Tentar usuário do Firebase Auth primeiro (mais rápido)
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // ✅ Usuário já autenticado no Firebase
        LoggerService.success('Usuário do Firebase Auth: ${user.uid}', context: 'AUTH_SERVICE');
        return user; // 🎯 Retorna usuário ativo
      }

      // 🔍 2. Verificar se há dados salvos localmente E token seguro válido
      final dadosLocais = await getDadosUsuarioLocal();
      final isLogado = await isUsuarioLogado();
      
      if (isLogado && dadosLocais['uid'] != null) {
        // ✅ Dados locais válidos com token seguro
        LoggerService.success('Usuário com token seguro válido: ${dadosLocais['uid']}', context: 'AUTH_SERVICE');
        
        // 🔄 Tentar reautenticação silenciosa
        try {
          // ⏱️ Aguardar um pouco para Firebase inicializar completamente
          await Future.delayed(const Duration(seconds: 1));
          user = FirebaseAuth.instance.currentUser;
          
          // 🔍 Verifica se reautenticação foi bem-sucedida
          if (user != null && user.uid == dadosLocais['uid']) {
            // ✅ Reautenticação silenciosa bem-sucedida
            LoggerService.success('Reautenticação silenciosa bem-sucedida com token seguro', context: 'AUTH_SERVICE');
            return user; // 🎯 Retorna usuário reautenticado
          }
        } catch (e) {
          // ⚠️ Erro na reautenticação, mas ainda tem dados válidos
          LoggerService.error('Erro na reautenticação silenciosa: $e', context: 'AUTH_SERVICE');
        }
        
        // 🔄 Fallback: usar dados locais como indicação de login válido
        LoggerService.warning('Usando dados locais com token seguro como fallback', context: 'AUTH_SERVICE');
        return null; // 🔄 null mas dados locais com token serão usados na UI
      }

      // 🚫 Nenhuma opção de login disponível
      LoggerService.error('Nenhum usuário encontrado ou token inválido', context: 'AUTH_SERVICE');
      return null; // 🚫 Precisa fazer login manual
    } catch (e) {
      // ❌ Erro geral no processo
      LoggerService.error('Erro ao obter usuário sempre logado: $e', context: 'AUTH_SERVICE');
      return null; // 🚫 Falha geral
    }
  }

  /// 🔐 Limpa apenas os tokens de autenticação (mantém "lembrar-me")
  /// 🗑️ Remove: tokens de auth, refresh, timestamps
  /// 💾 Mantém: dados de "lembrar-me" para conveniência
  /// 🎯 Usado para: Logout parcial, expiração de sessão
  /// 🐛 Debug: Logs confirmam limpeza seletiva
  static Future<void> limparApenasTokens() async {
    try {
      // 🔐 Limpa apenas tokens do armazenamento seguro
      await SecureStorageService.clearAuthTokens();
      // ✅ Log de confirmação
      LoggerService.info('🔐 Apenas tokens de autenticação foram limpos', context: 'AUTH_SERVICE');
    } catch (e) {
      // ❌ Log de erro
      LoggerService.error('Erro ao limpar tokens: $e', context: 'AUTH_SERVICE');
    }
  }

  /// ✅ Verifica se o token de autenticação ainda é válido
  /// 🔄 Retorna: true se token existe e não expirou
  /// ⏰ Validação baseada em tempo (30 dias padrão)
  /// 🎯 Usado para: Validar sessão, decidir se precisa relogar
  /// 🐛 Debug: false = token expirado ou inexistente
  static Future<bool> isTokenValido() async {
    return await SecureStorageService.hasValidToken();
  }

  /// 📊 Obtém dados do usuário logado (versão expandida)
  /// 🔄 Retorna: Map com dados + aliases para compatibilidade
  /// 📝 Inclui alias 'name' para 'nome' para compatibilidade
  /// 🎯 Usado para: APIs, componentes que esperam formato específico
  /// 🐛 Debug: Map vazio = sem dados ou erro de acesso
  static Future<Map<String, dynamic>> getUserData() async {
    try {
      // 🏪 Obtém SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      
      // 📊 Retorna dados com aliases para compatibilidade
      return {
        'uid': prefs.getString(_keyUsuarioUid) ?? '', // 🆔 UID ou vazio
        'email': prefs.getString(_keyUsuarioEmail) ?? '', // 📧 Email ou vazio
        'nome': prefs.getString(_keyUsuarioNome) ?? '', // 📝 Nome ou vazio
        'name': prefs.getString(_keyUsuarioNome) ?? '', // 📝 Alias para compatibilidade
        'telefone': prefs.getString(_keyUsuarioTelefone) ?? '', // 📱 Telefone ou vazio
        'dataLogin': prefs.getString(_keyDataLogin) ?? '', // 📅 Data do login ou vazio
      };
    } catch (e) {
      // ❌ Log de erro e retorna map vazio
      LoggerService.error('Erro ao obter dados do usuário: $e', context: 'AUTH_SERVICE');
      return {}; // 📋 Map vazio em caso de erro
    }
  }
}