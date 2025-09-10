import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🔒 Serviço de Armazenamento Seguro do Vello
/// 🎯 Gerencia dados sensíveis com criptografia de hardware
/// 🛡️ Substitui armazenamento inseguro de senhas por tokens criptografados
/// 📱 Utiliza Keychain (iOS) e Android Keystore para máxima segurança
/// 🐛 Debug: Logs detalhados de operações críticas de segurança
class SecureStorageService {
  /// 🔐 Instância do Flutter Secure Storage com configurações otimizadas
  /// 🤖 Android: Usa EncryptedSharedPreferences para dados sensíveis
  /// 🍎 iOS: Usa Keychain com nível de acesso adequado
  /// 🛡️ Configurações maximizam segurança e compatibilidade
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    // 🤖 Configurações específicas do Android
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true, // 🔐 Força uso de EncryptedSharedPreferences
    ),
    // 🍎 Configurações específicas do iOS
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device, // 🔓 Acesso após primeiro unlock
    ),
  );

  // 🔑 Chaves para armazenamento seguro - Constantes para evitar typos
  /// 🔑 Chave para token de autenticação principal
  static const String _keyAuthToken = 'auth_token';
  /// 🔄 Chave para token de refresh (futuro uso)
  static const String _keyRefreshToken = 'refresh_token';
  /// 📧 Chave para email do usuário (função "lembrar-me")
  static const String _keyUserEmail = 'secure_user_email';
  /// ☑️ Chave para flag "lembrar-me"
  static const String _keyRememberMe = 'remember_me';
  /// ⏰ Chave para timestamp do último login
  static const String _keyLoginTimestamp = 'login_timestamp';

  /// 🔐 Gera um token seguro baseado no UID do usuário
  /// 📝 Parâmetro: uid - UID único do usuário Firebase
  /// 🔄 Retorna: Hash SHA256 único e irreproduzível
  /// 🎯 Usado para: Criar token seguro sem armazenar senha
  /// ⏰ Inclui timestamp para evitar reutilização
  /// 🐛 Debug: Token diferente a cada login mesmo com mesmo UID
  static String _generateSecureToken(String uid) {
    // ⏰ Timestamp atual em millisegundos para unicidade
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    // 🔗 Combina UID com timestamp
    final data = '$uid:$timestamp';
    // 🔤 Converte string para bytes UTF-8
    final bytes = utf8.encode(data);
    // 🔐 Gera hash SHA256 criptograficamente seguro
    final digest = sha256.convert(bytes);
    // 🔄 Retorna hash como string hexadecimal
    return digest.toString();
  }

  /// 💾 Salva token de autenticação seguro
  /// 📝 Parâmetro: userUid - UID do usuário Firebase
  /// 🔐 Gera token único e salva com timestamp
  /// 🐛 Debug: Logs de sucesso indicam armazenamento bem-sucedido
  /// ⚠️ Falha aqui pode indicar problemas de permissão ou hardware
  static Future<void> saveAuthToken(String userUid) async {
    try {
      // 🔐 Gera token seguro único para este login
      final token = _generateSecureToken(userUid);
      // 💾 Salva token no armazenamento seguro
      await _secureStorage.write(key: _keyAuthToken, value: token);
      // ⏰ Salva timestamp do login para validação posterior
      await _secureStorage.write(key: _keyLoginTimestamp, value: DateTime.now().toIso8601String());
      // ✅ Log de sucesso para confirmação
      LoggerService.info('🔐 Token de autenticação salvo com segurança', context: 'SecureStorageService');
    } catch (e) {
      // ❌ Log de erro detalhado para debug
      LoggerService.error('❌ Erro ao salvar token: $e', context: 'SecureStorageService');
    }
  }

  /// 🔍 Obtém token de autenticação salvo
  /// 🔄 Retorna: Token string ou null se não existe
  /// 🎯 Usado para: Verificar se usuário tem login salvo
  /// 🐛 Debug: null = sem token salvo ou erro de acesso
  static Future<String?> getAuthToken() async {
    try {
      // 🔍 Busca token no armazenamento seguro
      return await _secureStorage.read(key: _keyAuthToken);
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao obter token: $e', context: 'SecureStorageService');
      return null; // 🚫 Retorna null em caso de erro
    }
  }

  /// 📧 Salva dados da funcionalidade "lembrar-me"
  /// 📝 Parâmetros: email, rememberMe - Email e flag de lembrança
  /// 🔒 SEGURO: Salva apenas email (não senha) para autocompletar
  /// 🗑️ Remove dados se rememberMe=false
  /// 🐛 Debug: Logs indicam se dados foram salvos ou removidos
  static Future<void> saveRememberMeData(String email, bool rememberMe) async {
    try {
      if (rememberMe) {
        // 💾 Salva email e flag de lembrar
        await _secureStorage.write(key: _keyUserEmail, value: email);
        await _secureStorage.write(key: _keyRememberMe, value: 'true');
        // ✅ Log de confirmação
        LoggerService.info('📧 Dados "lembrar-me" salvos com segurança', context: 'SecureStorageService');
      } else {
        // 🗑️ Remove dados quando usuário não quer ser lembrado
        await _secureStorage.delete(key: _keyUserEmail);
        await _secureStorage.delete(key: _keyRememberMe);
        // ✅ Log de remoção
        LoggerService.info('🗑️ Dados "lembrar-me" removidos', context: 'SecureStorageService');
      }
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao salvar dados lembrar-me: $e', context: 'SecureStorageService');
    }
  }

  /// 📋 Obtém dados salvos da funcionalidade "lembrar-me"
  /// 🔄 Retorna: Map com email e flag ou Map vazio se erro
  /// 🎯 Usado para: Preencher automaticamente tela de login
  /// 🐛 Debug: Map vazio = sem dados salvos ou erro de acesso
  static Future<Map<String, String?>> getRememberMeData() async {
    try {
      // 🔍 Busca email e flag salvos
      final email = await _secureStorage.read(key: _keyUserEmail);
      final rememberMe = await _secureStorage.read(key: _keyRememberMe);

      // 🔄 Retorna mapa com os dados encontrados
      return {
        'email': email, // 📧 Email ou null
        'rememberMe': rememberMe, // ☑️ 'true' ou null
      };
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao obter dados lembrar-me: $e', context: 'SecureStorageService');
      return {}; // 📋 Map vazio em caso de erro
    }
  }

  /// ✅ Verifica se usuário tem token válido
  /// 🔄 Retorna: true se token existe e está dentro da validade
  /// ⏰ Token válido por 30 dias após login
  /// 🎯 Usado para: Auto-login, pular tela de autenticação
  /// 🐛 Debug: false = sem token, expirado ou erro de validação
  static Future<bool> hasValidToken() async {
    try {
      // 🔍 Busca token e timestamp salvos
      final token = await getAuthToken();
      final timestamp = await _secureStorage.read(key: _keyLoginTimestamp);

      // 🔍 Verifica se ambos existem
      if (token == null || timestamp == null) {
        return false; // 🚫 Dados incompletos
      }

      // ⏰ Valida se token não expirou (30 dias)
      final loginTime = DateTime.parse(timestamp); // 📅 Converte timestamp
      final now = DateTime.now(); // ⏰ Horário atual
      final difference = now.difference(loginTime).inDays; // 📊 Diferença em dias

      // ✅ Token válido se menos de 30 dias
      return difference < 30;
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao validar token: $e', context: 'SecureStorageService');
      return false; // 🚫 Considera inválido em caso de erro
    }
  }

  /// 🧹 Limpa todos os dados seguros (logout completo)
  /// 🗑️ Remove TUDO: tokens, emails, flags, timestamps
  /// 🎯 Usado para: Logout total, reset de dados
  /// ⚠️ CUIDADO: Ação irreversível - usuário terá que relogar
  /// 🐛 Debug: Logs confirmam limpeza completa
  static Future<void> clearAll() async {
    try {
      // 🧹 Remove TODOS os dados do armazenamento seguro
      await _secureStorage.deleteAll();
      // ✅ Log de confirmação
      LoggerService.info('🧹 Todos os dados seguros foram limpos', context: 'SecureStorageService');
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao limpar armazenamento seguro: $e', context: 'SecureStorageService');
    }
  }

  /// 🔐 Limpa apenas tokens de autenticação (mantém "lembrar-me")
  /// 🗑️ Remove: tokens de auth e refresh, timestamp de login
  /// 📧 Mantém: email e flag "lembrar-me" para próximo login
  /// 🎯 Usado para: Logout que preserva dados de conveniência
  /// 🐛 Debug: Logs confirmam remoção seletiva
  static Future<void> clearAuthTokens() async {
    try {
      // 🗑️ Remove apenas tokens de autenticação
      await _secureStorage.delete(key: _keyAuthToken);
      await _secureStorage.delete(key: _keyRefreshToken);
      await _secureStorage.delete(key: _keyLoginTimestamp);
      // ✅ Log de confirmação
      LoggerService.info('🔐 Tokens de autenticação limpos', context: 'SecureStorageService');
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao limpar tokens: $e', context: 'SecureStorageService');
    }
  }

  /// ⏰ Obtém timestamp do último login
  /// 🔄 Retorna: DateTime do último login ou null se não existe
  /// 🎯 Usado para: Mostrar "último acesso", validações de tempo
  /// 🐛 Debug: null = nunca logou ou dados corrompidos
  static Future<DateTime?> getLastLoginTime() async {
    try {
      // 🔍 Busca timestamp salvo
      final timestamp = await _secureStorage.read(key: _keyLoginTimestamp);
      // 🔄 Converte para DateTime ou retorna null
      return timestamp != null ? DateTime.parse(timestamp) : null;
    } catch (e) {
      // ❌ Log de erro (corrigi emoji que estava quebrado)
      LoggerService.error('❌ Erro ao obter timestamp do login: $e', context: 'SecureStorageService');
      return null; // 🚫 Null em caso de erro
    }
  }
}