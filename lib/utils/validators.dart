/// 🔍 SISTEMA DE VALIDAÇÕES VELLO
/// 🎯 PROPÓSITO: Centralizar todas as validações de formulários
/// 🔧 DEBUG: Monitore validações com logs detalhados no console
/// 📊 FUNCIONALIDADES: Email, Telefone, CPF, Senha, Cartão, Nome
/// ⚡ PERFORMANCE: Regex otimizados e sanitização eficiente

import 'dart:core';

/// 🏛️ CLASSE PRINCIPAL - VALIDADORES UNIVERSAIS
/// 📋 DESCRIÇÃO: Classe utilitária para validações de formulários
/// 🔧 DEBUG: Todos os métodos incluem logs para facilitar troubleshooting
/// 🎭 RECURSOS: Regex robusto, sanitização automática, formatação
/// 📡 COMPATIBILIDADE: Funciona com padrões brasileiros e internacionais
class Validators {
  
  /// 🚫 CONSTRUTOR PRIVADO - CLASSE UTILITÁRIA
  /// 🎯 USO: Esta classe só deve ser usada com métodos estáticos
  /// 🔧 DEBUG: Se aparecer erro de instanciação, usar Validators.metodo()
  Validators._();
  
  // ========== 📧 VALIDAÇÃO DE EMAIL ==========
  
  /// 📧 REGEX ROBUSTO PARA EMAIL - RFC 5322 COMPLIANT
  /// 🎯 USO: Validação rigorosa seguindo padrões internacionais
  /// 🔧 DEBUG: print('📧 Regex email aplicado para: $email')
  /// 📖 PADRÃO: RFC 5322 com suporte a caracteres especiais
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$'
  );
  
  /// ✅ VALIDAR FORMATO DE EMAIL
  /// 🎯 USO: Verificar se email tem formato válido
  /// 🔧 DEBUG: Monitore validação com logs detalhados
  /// 🧹 SANITIZAÇÃO: Remove espaços e converte para lowercase
  /// ⚠️ VALIDAÇÕES: Limite de 254 chars, sem pontos consecutivos
  /// 
  /// @param email String do email para validar
  /// @return bool - true se válido, false caso contrário
  static bool isValidEmail(String email) {
    print('📧 [VALIDATOR] Validando email: ${email.isNotEmpty ? email : "(vazio)"}');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (email.isEmpty) {
      print('❌ [VALIDATOR] Email vazio - inválido');
      return false;
    }
    
    // 🧹 SANITIZAR: REMOVER ESPAÇOS E CONVERTER PARA LOWERCASE
    final sanitized = email.trim().toLowerCase();
    print('🧹 [VALIDATOR] Email sanitizado: $sanitized');
    
    // 📏 VALIDAR COMPRIMENTO MÁXIMO RFC
    if (sanitized.length > 254) {
      print('❌ [VALIDATOR] Email muito longo (${sanitized.length} chars) - máximo 254');
      return false;
    }
    
    // 🔍 VALIDAR PONTOS CONSECUTIVOS
    if (sanitized.contains('..')) {
      print('❌ [VALIDATOR] Email contém pontos consecutivos - inválido');
      return false;
    }
    
    // 📍 VALIDAR INÍCIO/FIM COM PONTOS
    if (sanitized.startsWith('.') || sanitized.endsWith('.')) {
      print('❌ [VALIDATOR] Email inicia ou termina com ponto - inválido');
      return false;
    }
    
    // 🎯 APLICAR REGEX PRINCIPAL
    final isValid = _emailRegex.hasMatch(sanitized);
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Email ${isValid ? "válido" : "inválido"}: $sanitized');
    
    return isValid;
  }
  
  /// 🧹 SANITIZAR EMAIL
  /// 🎯 USO: Limpar email para uso/armazenamento
  /// 🔧 DEBUG: print('🧹 Email sanitizado: $resultado')
  /// 📝 PROCESSO: Remove espaços e converte para lowercase
  /// 
  /// @param email Email para sanitizar
  /// @return String - Email limpo e padronizado
  static String sanitizeEmail(String email) {
    final sanitized = email.trim().toLowerCase();
    print('🧹 [VALIDATOR] Email sanitizado: "$email" -> "$sanitized"');
    return sanitized;
  }
  
  // ========== 📱 VALIDAÇÃO DE TELEFONE ==========
  
  /// 📱 REGEX PARA TELEFONE BRASILEIRO
  /// 🎯 USO: Validar celular e fixo com/sem código do país
  /// 🔧 DEBUG: Suporte a formatos (XX) XXXXX-XXXX, +55 XX XXXXX-XXXX
  /// 🇧🇷 PADRÃO: Brasileiro com DDD obrigatório
  static final RegExp _phoneRegex = RegExp(r'^(\+55|55)?[\s-]?(\(?\d{2}\)?[\s-]?)[\s-]?(\d{4,5})[\s-]?(\d{4})$');
  
  /// ✅ VALIDAR TELEFONE BRASILEIRO
  /// 🎯 USO: Verificar se telefone é válido (celular/fixo)
  /// 🔧 DEBUG: Monitore processo de validação detalhadamente
  /// 🇧🇷 DDD: Valida códigos de area de 11-99
  /// 📏 TAMANHO: 10 dígitos (fixo) ou 11 dígitos (celular)
  /// 
  /// @param phone Telefone para validar
  /// @return bool - true se válido, false caso contrário
  static bool isValidPhone(String phone) {
    print('📱 [VALIDATOR] Validando telefone: ${phone.isNotEmpty ? phone : "(vazio)"}');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (phone.isEmpty) {
      print('❌ [VALIDATOR] Telefone vazio - inválido');
      return false;
    }
    
    // 🧹 REMOVER FORMATAÇÃO PARA VALIDAÇÃO
    final sanitized = sanitizePhone(phone);
    print('🧹 [VALIDATOR] Telefone sanitizado: $sanitized');
    
    // 📏 VALIDAR COMPRIMENTO
    if (sanitized.length < 10 || sanitized.length > 13) {
      print('❌ [VALIDATOR] Telefone com tamanho inválido: ${sanitized.length} dígitos');
      return false;
    }
    
    // 🎯 VALIDAR DDD (11-99)
    String dddString;
    if (sanitized.length >= 11) {
      // Com código do país ou celular
      if (sanitized.startsWith('55') && sanitized.length >= 12) {
        dddString = sanitized.substring(2, 4); // Após +55
      } else {
        dddString = sanitized.substring(0, 2); // Primeiros 2 dígitos
      }
    } else {
      dddString = sanitized.substring(0, 2); // Telefone fixo
    }
    
    final ddd = int.tryParse(dddString);
    if (ddd == null || ddd < 11 || ddd > 99) {
      print('❌ [VALIDATOR] DDD inválido: $dddString (deve ser 11-99)');
      return false;
    }
    
    // 🎯 APLICAR REGEX PRINCIPAL
    final isValid = _phoneRegex.hasMatch(phone);
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Telefone ${isValid ? "válido" : "inválido"}: $phone');
    
    return isValid;
  }
  
  /// 🧹 SANITIZAR TELEFONE
  /// 🎯 USO: Remover formatação, manter apenas números
  /// 🔧 DEBUG: print('🧹 Telefone sanitizado')
  /// 📝 PROCESSO: Remove tudo exceto dígitos
  /// 
  /// @param phone Telefone para sanitizar
  /// @return String - Apenas dígitos do telefone
  static String sanitizePhone(String phone) {
    final sanitized = phone.replaceAll(RegExp(r'[^\d]'), '');
    print('🧹 [VALIDATOR] Telefone sanitizado: "$phone" -> "$sanitized"');
    return sanitized;
  }
  
  /// 📞 FORMATAR TELEFONE BRASILEIRO
  /// 🎯 USO: Aplicar formatação visual padrão
  /// 🔧 DEBUG: print('📞 Telefone formatado')
  /// 🎭 FORMATOS: (XX) XXXX-XXXX ou (XX) XXXXX-XXXX
  /// 
  /// @param phone Telefone para formatar
  /// @return String - Telefone formatado ou original se inválido
  static String formatPhone(String phone) {
    final sanitized = sanitizePhone(phone);
    print('📞 [VALIDATOR] Formatando telefone: $sanitized');
    
    if (sanitized.length == 10) {
      // 📞 TELEFONE FIXO: (XX) XXXX-XXXX
      final formatted = '(${sanitized.substring(0, 2)}) ${sanitized.substring(2, 6)}-${sanitized.substring(6)}';
      print('✅ [VALIDATOR] Telefone fixo formatado: $formatted');
      return formatted;
    } else if (sanitized.length == 11) {
      // 📱 CELULAR: (XX) XXXXX-XXXX
      final formatted = '(${sanitized.substring(0, 2)}) ${sanitized.substring(2, 7)}-${sanitized.substring(7)}';
      print('✅ [VALIDATOR] Celular formatado: $formatted');
      return formatted;
    }
    
    print('⚠️ [VALIDATOR] Não foi possível formatar, retornando original: $phone');
    return phone; // Retorna original se não conseguir formatar
  }
  
  // ========== 🆔 VALIDAÇÃO DE CPF ==========
  
  /// ✅ VALIDAR CPF BRASILEIRO
  /// 🎯 USO: Verificar CPF usando algoritmo oficial
  /// 🔧 DEBUG: Monitore cada etapa da validação
  /// 🇧🇷 ALGORITMO: Dígitos verificadores oficiais
  /// 🚫 REJEIÇÃO: CPFs com dígitos iguais (111.111.111-11)
  /// 
  /// @param cpf CPF para validar
  /// @return bool - true se CPF válido, false caso contrário
  static bool isValidCPF(String cpf) {
    print('🆔 [VALIDATOR] Validando CPF: ${cpf.isNotEmpty ? cpf : "(vazio)"}');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (cpf.isEmpty) {
      print('❌ [VALIDATOR] CPF vazio - inválido');
      return false;
    }
    
    // 🧹 SANITIZAR REMOVENDO FORMATAÇÃO
    final sanitized = sanitizeCPF(cpf);
    print('🧹 [VALIDATOR] CPF sanitizado: $sanitized');
    
    // 📏 DEVE TER EXATAMENTE 11 DÍGITOS
    if (sanitized.length != 11) {
      print('❌ [VALIDATOR] CPF deve ter 11 dígitos, recebido: ${sanitized.length}');
      return false;
    }
    
    // 🚫 REJEITAR CPFS COM TODOS OS DÍGITOS IGUAIS
    if (RegExp(r'^(\d)\1{10}$').hasMatch(sanitized)) {
      print('❌ [VALIDATOR] CPF com todos dígitos iguais - inválido: $sanitized');
      return false;
    }
    
    // 🔢 CONVERTER PARA LISTA DE INTEIROS
    final digits = sanitized.split('').map(int.parse).toList();
    print('🔢 [VALIDATOR] Dígitos do CPF: $digits');
    
    // 1️⃣ VALIDAR PRIMEIRO DÍGITO VERIFICADOR
    int sum = 0;
    for (int i = 0; i < 9; i++) {
      sum += digits[i] * (10 - i);
    }
    int remainder = sum % 11;
    int firstDigit = remainder < 2 ? 0 : 11 - remainder;
    
    print('🔍 [VALIDATOR] Primeiro dígito: calculado=$firstDigit, informado=${digits[9]}');
    if (digits[9] != firstDigit) {
      print('❌ [VALIDATOR] Primeiro dígito verificador inválido');
      return false;
    }
    
    // 2️⃣ VALIDAR SEGUNDO DÍGITO VERIFICADOR
    sum = 0;
    for (int i = 0; i < 10; i++) {
      sum += digits[i] * (11 - i);
    }
    remainder = sum % 11;
    int secondDigit = remainder < 2 ? 0 : 11 - remainder;
    
    print('🔍 [VALIDATOR] Segundo dígito: calculado=$secondDigit, informado=${digits[10]}');
    final isValid = digits[10] == secondDigit;
    
    print('${isValid ? "✅" : "❌"} [VALIDATOR] CPF ${isValid ? "válido" : "inválido"}: $cpf');
    return isValid;
  }
  
  /// 🧹 SANITIZAR CPF
  /// 🎯 USO: Remover formatação do CPF
  /// 🔧 DEBUG: print('🧹 CPF sanitizado')
  /// 📝 PROCESSO: Remove pontos, hífens e espaços
  /// 
  /// @param cpf CPF para sanitizar
  /// @return String - Apenas dígitos do CPF
  static String sanitizeCPF(String cpf) {
    final sanitized = cpf.replaceAll(RegExp(r'[^\d]'), '');
    print('🧹 [VALIDATOR] CPF sanitizado: "$cpf" -> "$sanitized"');
    return sanitized;
  }
  
  /// 📄 FORMATAR CPF
  /// 🎯 USO: Aplicar formatação visual XXX.XXX.XXX-XX
  /// 🔧 DEBUG: print('📄 CPF formatado')
  /// 🎭 FORMATO: Padrão brasileiro com pontos e hífen
  /// 
  /// @param cpf CPF para formatar
  /// @return String - CPF formatado ou original se inválido
  static String formatCPF(String cpf) {
    final sanitized = sanitizeCPF(cpf);
    print('📄 [VALIDATOR] Formatando CPF: $sanitized');
    
    if (sanitized.length == 11) {
      final formatted = '${sanitized.substring(0, 3)}.${sanitized.substring(3, 6)}.${sanitized.substring(6, 9)}-${sanitized.substring(9)}';
      print('✅ [VALIDATOR] CPF formatado: $formatted');
      return formatted;
    }
    
    print('⚠️ [VALIDATOR] CPF inválido para formatação, retornando original: $cpf');
    return cpf;
  }
  
  // ========== 🔐 VALIDAÇÃO DE SENHA ==========
  
  /// ✅ VALIDAR SENHA FORTE
  /// 🎯 USO: Verificar se senha atende critérios de segurança
  /// 🔧 DEBUG: Monitore cada critério da validação
  /// 🛡️ CRITÉRIOS: 8-20 chars, maiúscula, minúscula, número, especial
  /// 🔒 SEGURANÇA: Padrões modernos de senha forte
  /// 
  /// @param password Senha para validar
  /// @return bool - true se atende todos os critérios
  static bool isValidPassword(String password) {
    print('🔐 [VALIDATOR] Validando força da senha (${password.length} caracteres)');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIA
    if (password.isEmpty) {
      print('❌ [VALIDATOR] Senha vazia - inválida');
      return false;
    }
    
    // 📏 VALIDAR COMPRIMENTO (8-20 CARACTERES)
    if (password.length < 8 || password.length > 20) {
      print('❌ [VALIDATOR] Senha deve ter entre 8-20 caracteres, atual: ${password.length}');
      return false;
    }
    
    // 🔍 VERIFICAR CRITÉRIOS OBRIGATÓRIOS
    final hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowerCase = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>_+=\-\[\]\\;/~`]').hasMatch(password);
    
    print('🔍 [VALIDATOR] Critérios da senha:');
    print('   🔠 Maiúscula: ${hasUpperCase ? "✅" : "❌"}');
    print('   🔡 Minúscula: ${hasLowerCase ? "✅" : "❌"}');
    print('   🔢 Número: ${hasDigit ? "✅" : "❌"}');
    print('   🔣 Especial: ${hasSpecialChar ? "✅" : "❌"}');
    
    final isValid = hasUpperCase && hasLowerCase && hasDigit && hasSpecialChar;
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Senha ${isValid ? "forte" : "fraca"}');
    
    return isValid;
  }
  
  /// 📊 VERIFICAR FORÇA DA SENHA
  /// 🎯 USO: Obter pontuação de 0-5 para força da senha
  /// 🔧 DEBUG: print('📊 Força da senha: $pontuacao/5')
  /// 📈 ESCALA: 0=muito fraca, 5=muito forte
  /// 🎯 CRITÉRIOS: Comprimento + tipos de caracteres
  /// 
  /// @param password Senha para avaliar
  /// @return int - Pontuação de força de 0 a 5
  static int getPasswordStrength(String password) {
    print('📊 [VALIDATOR] Avaliando força da senha...');
    
    int strength = 0;
    
    // 📏 +1 PARA COMPRIMENTO ADEQUADO (8+)
    if (password.length >= 8) {
      strength++;
      print('   ✅ Comprimento adequado (+1)');
    } else {
      print('   ❌ Comprimento insuficiente (0)');
    }
    
    // 🔠 +1 PARA MAIÚSCULAS
    if (RegExp(r'[A-Z]').hasMatch(password)) {
      strength++;
      print('   ✅ Contém maiúsculas (+1)');
    } else {
      print('   ❌ Sem maiúsculas (0)');
    }
    
    // 🔡 +1 PARA MINÚSCULAS
    if (RegExp(r'[a-z]').hasMatch(password)) {
      strength++;
      print('   ✅ Contém minúsculas (+1)');
    } else {
      print('   ❌ Sem minúsculas (0)');
    }
    
    // 🔢 +1 PARA NÚMEROS
    if (RegExp(r'\d').hasMatch(password)) {
      strength++;
      print('   ✅ Contém números (+1)');
    } else {
      print('   ❌ Sem números (0)');
    }
    
    // 🔣 +1 PARA CARACTERES ESPECIAIS
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>_+=\-\[\]\\;/~`]').hasMatch(password)) {
      strength++;
      print('   ✅ Contém caracteres especiais (+1)');
    } else {
      print('   ❌ Sem caracteres especiais (0)');
    }
    
    print('📊 [VALIDATOR] Força final da senha: $strength/5');
    return strength;
  }
  
  // ========== 👤 VALIDAÇÃO DE NOME ==========
  
  /// ✅ VALIDAR NOME COMPLETO
  /// 🎯 USO: Verificar se nome tem pelo menos nome e sobrenome
  /// 🔧 DEBUG: Monitore processo de validação de nome
  /// 📝 CRITÉRIOS: Mínimo 2 palavras, cada uma com 2+ caracteres
  /// 🌍 SUPORTE: Acentos e caracteres especiais de nomes
  /// 
  /// @param name Nome completo para validar
  /// @return bool - true se nome válido
  static bool isValidFullName(String name) {
    print('👤 [VALIDATOR] Validando nome completo: "${name.isNotEmpty ? name : "(vazio)"}"');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (name.isEmpty) {
      print('❌ [VALIDATOR] Nome vazio - inválido');
      return false;
    }
    
    // 🧹 SANITIZAR REMOVENDO ESPAÇOS EXTRAS
    final sanitized = name.trim();
    print('🧹 [VALIDATOR] Nome sanitizado: "$sanitized"');
    
    // 📝 DIVIDIR EM PALAVRAS
    final words = sanitized.split(RegExp(r'\s+'));
    print('📝 [VALIDATOR] Palavras encontradas: ${words.length} - $words');
    
    // 📏 DEVE TER PELO MENOS 2 PALAVRAS
    if (words.length < 2) {
      print('❌ [VALIDATOR] Nome deve ter pelo menos 2 palavras, encontradas: ${words.length}');
      return false;
    }
    
    // 🔍 VALIDAR CADA PALAVRA
    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      print('🔍 [VALIDATOR] Validando palavra ${i + 1}: "$word"');
      
      // 📏 CADA PALAVRA DEVE TER PELO MENOS 2 CARACTERES
      if (word.length < 2) {
        print('❌ [VALIDATOR] Palavra "$word" muito curta (mínimo 2 caracteres)');
        return false;
      }
      
      // 🔤 VALIDAR CARACTERES PERMITIDOS (letras, acentos, hífen, aspas)
      if (!RegExp(r"^[A-Za-zÀ-ÿ\s'\-]+$").hasMatch(word)) {
        print('❌ [VALIDATOR] Palavra "$word" contém caracteres inválidos');
        return false;
      }
    }
    
    print('✅ [VALIDATOR] Nome completo válido: "$sanitized"');
    return true;
  }
  
  /// 🧹 SANITIZAR NOME
  /// 🎯 USO: Limpar nome removendo espaços extras
  /// 🔧 DEBUG: print('🧹 Nome sanitizado')
  /// 📝 PROCESSO: Remove espaços duplos e padroniza
  /// 
  /// @param name Nome para sanitizar
  /// @return String - Nome limpo e padronizado
  static String sanitizeName(String name) {
    final sanitized = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    print('🧹 [VALIDATOR] Nome sanitizado: "$name" -> "$sanitized"');
    return sanitized;
  }
  
  // ========== 💳 VALIDAÇÃO DE CARTÃO DE CRÉDITO ==========
  
  /// ✅ VALIDAR NÚMERO DE CARTÃO DE CRÉDITO
  /// 🎯 USO: Verificar cartão usando algoritmo de Luhn
  /// 🔧 DEBUG: Monitore cada etapa do algoritmo
  /// 🏛️ ALGORITMO: Luhn (usado por Visa, Mastercard, etc.)
  /// 📏 TAMANHO: 13-19 dígitos conforme bandeira
  /// 
  /// @param cardNumber Número do cartão para validar
  /// @return bool - true se cartão válido pelo algoritmo de Luhn
  static bool isValidCreditCard(String cardNumber) {
    print('💳 [VALIDATOR] Validando cartão de crédito: ${cardNumber.isNotEmpty ? cardNumber : "(vazio)"}');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (cardNumber.isEmpty) {
      print('❌ [VALIDATOR] Número do cartão vazio - inválido');
      return false;
    }
    
    // 🧹 SANITIZAR REMOVENDO FORMATAÇÃO
    final sanitized = sanitizeCreditCard(cardNumber);
    print('🧹 [VALIDATOR] Cartão sanitizado: $sanitized');
    
    // 📏 VALIDAR COMPRIMENTO (13-19 DÍGITOS)
    if (sanitized.length < 13 || sanitized.length > 19) {
      print('❌ [VALIDATOR] Cartão deve ter 13-19 dígitos, atual: ${sanitized.length}');
      return false;
    }
    
    // 🎯 ALGORITMO DE LUHN
    print('🎯 [VALIDATOR] Aplicando algoritmo de Luhn...');
    int sum = 0;
    bool alternate = false;
    
    // 🔄 PERCORRER DÍGITOS DA DIREITA PARA ESQUERDA
    for (int i = sanitized.length - 1; i >= 0; i--) {
      int digit = int.parse(sanitized[i]);
      
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9; // Se > 9, subtrair 9
        print('   🔢 Dígito $i: ${sanitized[i]} -> dobrado: $digit');
      } else {
        print('   🔢 Dígito $i: ${sanitized[i]} -> mantido: $digit');
      }
      
      sum += digit;
      alternate = !alternate;
    }
    
    final isValid = sum % 10 == 0;
    print('🎯 [VALIDATOR] Soma total: $sum, Módulo 10: ${sum % 10}');
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Cartão ${isValid ? "válido" : "inválido"} pelo algoritmo de Luhn');
    
    return isValid;
  }
  
  /// 🧹 SANITIZAR NÚMERO DO CARTÃO
  /// 🎯 USO: Remover espaços e formatação do cartão
  /// 🔧 DEBUG: print('🧹 Cartão sanitizado')
  /// 📝 PROCESSO: Manter apenas dígitos numéricos
  /// 
  /// @param cardNumber Número do cartão para sanitizar
  /// @return String - Apenas dígitos do cartão
  static String sanitizeCreditCard(String cardNumber) {
    final sanitized = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    print('🧹 [VALIDATOR] Cartão sanitizado: "$cardNumber" -> "$sanitized"');
    return sanitized;
  }
  
  /// 💳 FORMATAR NÚMERO DO CARTÃO
  /// 🎯 USO: Aplicar formatação XXXX XXXX XXXX XXXX
  /// 🔧 DEBUG: print('💳 Cartão formatado')
  /// 🎭 FORMATO: Grupos de 4 dígitos separados por espaço
  /// 
  /// @param cardNumber Número do cartão para formatar
  /// @return String - Cartão formatado ou original se inválido
  static String formatCreditCard(String cardNumber) {
    final sanitized = sanitizeCreditCard(cardNumber);
    print('💳 [VALIDATOR] Formatando cartão: $sanitized');
    
    if (sanitized.length >= 16) {
      final formatted = '${sanitized.substring(0, 4)} ${sanitized.substring(4, 8)} ${sanitized.substring(8, 12)} ${sanitized.substring(12, 16)}';
      print('✅ [VALIDATOR] Cartão formatado: $formatted');
      return formatted;
    }
    
    print('⚠️ [VALIDATOR] Cartão inválido para formatação, retornando original: $cardNumber');
    return cardNumber;
  }
  
  /// 📅 VALIDAR DATA DE VALIDADE DO CARTÃO
  /// 🎯 USO: Verificar data de validade MM/AA
  /// 🔧 DEBUG: Monitore validação de data
  /// 📆 FORMATO: MM/AA (mês/ano com 2 dígitos)
  /// ⏰ VALIDAÇÃO: Não pode estar expirado
  /// 
  /// @param expiryDate Data de validade para validar
  /// @return bool - true se data válida e não expirada
  static bool isValidExpiryDate(String expiryDate) {
    print('📅 [VALIDATOR] Validando data de validade: "${expiryDate.isNotEmpty ? expiryDate : "(vazia)"}"');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIA
    if (expiryDate.isEmpty) {
      print('❌ [VALIDATOR] Data de validade vazia - inválida');
      return false;
    }
    
    // 🧹 SANITIZAR REMOVENDO FORMATAÇÃO
    final sanitized = expiryDate.replaceAll(RegExp(r'[^\d]'), '');
    print('🧹 [VALIDATOR] Data sanitizada: $sanitized');
    
    // 📏 DEVE TER EXATAMENTE 4 DÍGITOS
    if (sanitized.length != 4) {
      print('❌ [VALIDATOR] Data deve ter 4 dígitos (MMAA), atual: ${sanitized.length}');
      return false;
    }
    
    // 🔢 EXTRAIR MÊS E ANO
    final month = int.tryParse(sanitized.substring(0, 2));
    final year = int.tryParse(sanitized.substring(2, 4));
    
    if (month == null || year == null) {
      print('❌ [VALIDATOR] Erro ao converter mês/ano para números');
      return false;
    }
    
    print('📅 [VALIDATOR] Mês: $month, Ano: $year');
    
    // 📅 VALIDAR MÊS (1-12)
    if (month < 1 || month > 12) {
      print('❌ [VALIDATOR] Mês inválido: $month (deve ser 1-12)');
      return false;
    }
    
    // ⏰ VALIDAR SE NÃO EXPIROU
    final now = DateTime.now();
    final currentYear = now.year % 100; // Últimos 2 dígitos
    final currentMonth = now.month;
    
    print('⏰ [VALIDATOR] Data atual: $currentMonth/${currentYear.toString().padLeft(2, '0')}');
    
    if (year < currentYear) {
      print('❌ [VALIDATOR] Cartão expirado - ano $year é anterior ao atual $currentYear');
      return false;
    }
    
    if (year == currentYear && month < currentMonth) {
      print('❌ [VALIDATOR] Cartão expirado - mês $month/$year é anterior ao atual $currentMonth/$currentYear');
      return false;
    }
    
    print('✅ [VALIDATOR] Data de validade válida: $month/$year');
    return true;
  }
  
  /// 🔒 VALIDAR CVV DO CARTÃO
  /// 🎯 USO: Verificar código de segurança do cartão
  /// 🔧 DEBUG: print('🔒 CVV validado')
  /// 📏 TAMANHO: 3 ou 4 dígitos (Amex tem 4)
  /// 🔢 FORMATO: Apenas números
  /// 
  /// @param cvv Código CVV para validar
  /// @return bool - true se CVV válido
  static bool isValidCVV(String cvv) {
    print('🔒 [VALIDATOR] Validando CVV: ${cvv.isNotEmpty ? cvv : "(vazio)"}');
    
    // 🚫 VERIFICAR SE ESTÁ VAZIO
    if (cvv.isEmpty) {
      print('❌ [VALIDATOR] CVV vazio - inválido');
      return false;
    }
    
    // 🧹 SANITIZAR REMOVENDO NÃO-DÍGITOS
    final sanitized = cvv.replaceAll(RegExp(r'[^\d]'), '');
    print('🧹 [VALIDATOR] CVV sanitizado: $sanitized');
    
    // 📏 CVV DEVE TER 3 OU 4 DÍGITOS
    final isValid = sanitized.length == 3 || sanitized.length == 4;
    print('${isValid ? "✅" : "❌"} [VALIDATOR] CVV ${isValid ? "válido" : "inválido"} - ${sanitized.length} dígitos');
    
    return isValid;
  }
  
  // ========== 🔧 VALIDAÇÕES GERAIS ==========
  
  /// ✅ VALIDAR CAMPO OBRIGATÓRIO
  /// 🎯 USO: Verificar se campo não está vazio
  /// 🔧 DEBUG: print('✅ Campo obrigatório validado')
  /// 🧹 SANITIZAÇÃO: Remove espaços antes de validar
  /// 
  /// @param value Valor para validar
  /// @return bool - true se campo preenchido
  static bool isRequired(String value) {
    final trimmed = value.trim();
    final isValid = trimmed.isNotEmpty;
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Campo obrigatório: ${isValid ? "preenchido" : "vazio"}');
    return isValid;
  }
  
  /// 📏 VALIDAR COMPRIMENTO MÍNIMO
  /// 🎯 USO: Verificar se valor tem tamanho mínimo
  /// 🔧 DEBUG: print('📏 Comprimento mínimo validado')
  /// 🧹 SANITIZAÇÃO: Remove espaços antes de medir
  /// 
  /// @param value Valor para validar
  /// @param minLength Comprimento mínimo exigido
  /// @return bool - true se atende comprimento mínimo
  static bool hasMinLength(String value, int minLength) {
    final trimmed = value.trim();
    final isValid = trimmed.length >= minLength;
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Comprimento mínimo: atual=${trimmed.length}, mínimo=$minLength');
    return isValid;
  }
  
  /// 📐 VALIDAR COMPRIMENTO MÁXIMO
  /// 🎯 USO: Verificar se valor não excede tamanho máximo
  /// 🔧 DEBUG: print('📐 Comprimento máximo validado')
  /// 🧹 SANITIZAÇÃO: Remove espaços antes de medir
  /// 
  /// @param value Valor para validar
  /// @param maxLength Comprimento máximo permitido
  /// @return bool - true se não excede comprimento máximo
  static bool hasMaxLength(String value, int maxLength) {
    final trimmed = value.trim();
    final isValid = trimmed.length <= maxLength;
    print('${isValid ? "✅" : "❌"} [VALIDATOR] Comprimento máximo: atual=${trimmed.length}, máximo=$maxLength');
    return isValid;
  }

  /// 🔍 MÉTODO DE DEBUG - TESTAR TODOS OS VALIDADORES
  /// 🎯 USO: Testar funcionamento de todos os validadores
  /// 🔧 DEBUG: Executar para verificar se tudo funciona
  /// 📊 RESULTADO: Relatório completo de testes
  /// 
  /// @return Map<String, bool> - Resultado dos testes
  static Map<String, bool> debugTestAllValidators() {
    print('🔍 [VALIDATOR] === INICIANDO TESTE DE TODOS OS VALIDADORES ===');
    
    final results = <String, bool>{};
    
    // 📧 TESTE DE EMAIL
    results['email_valid'] = isValidEmail('test@example.com');
    results['email_invalid'] = !isValidEmail('invalid-email');
    
    // 📱 TESTE DE TELEFONE
    results['phone_valid'] = isValidPhone('(11) 99999-9999');
    results['phone_invalid'] = !isValidPhone('123');
    
    // 🆔 TESTE DE CPF
    results['cpf_valid'] = isValidCPF('123.456.789-09'); // CPF de teste
    results['cpf_invalid'] = !isValidCPF('111.111.111-11');
    
    // 🔐 TESTE DE SENHA
    results['password_valid'] = isValidPassword('MinhaSenh@123');
    results['password_invalid'] = !isValidPassword('123');
    
    // 👤 TESTE DE NOME
    results['name_valid'] = isValidFullName('João Silva');
    results['name_invalid'] = !isValidFullName('João');
    
    print('🔍 [VALIDATOR] === RESULTADO DOS TESTES ===');
    results.forEach((test, passed) {
      print('   ${passed ? "✅" : "❌"} $test: ${passed ? "PASSOU" : "FALHOU"}');
    });
    
    final allPassed = results.values.every((result) => result);
    print('🔍 [VALIDATOR] === RESULTADO FINAL: ${allPassed ? "✅ TODOS OS TESTES PASSARAM" : "❌ ALGUNS TESTES FALHARAM"} ===');
    
    return results;
  }
}

/// 🏁 FIM DO SISTEMA DE VALIDAÇÕES VELLO
/// 📊 FUNCIONALIDADES IMPLEMENTADAS:
/// - ✅ Validação de email (RFC 5322)
/// - ✅ Validação de telefone brasileiro 
/// - ✅ Validação de CPF (algoritmo oficial)
/// - ✅ Validação de senha forte
/// - ✅ Validação de nome completo
/// - ✅ Validação de cartão de crédito (Luhn)
/// - ✅ Validação de data de validade
/// - ✅ Validação de CVV
/// - ✅ Validações gerais (obrigatório, comprimento)
/// - ✅ Sanitização automática
/// - ✅ Formatação visual
/// - ✅ Logs detalhados para debug
/// - ✅ Método de teste completo
/// 
/// 🔧 DEBUG: Use debugTestAllValidators() para testar tudo
/// 📡 USO: Validators.isValidEmail(email) ou similar
/// 🎯 EXEMPLO: if (Validators.isValidEmail(email)) { /* email válido */ }