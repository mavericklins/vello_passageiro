/// 🏗️ SISTEMA DE DESIGN TOKENS VELLO PREMIUM
/// 🎨 Design Tokens Vello Premium - Sistema Moderno de Design
/// 📱 Versão 2.0 - Premium Visual Identity
/// 
/// 🎯 PROPÓSITO: Sistema de design tokens moderno com:
/// - 🎨 Paleta de cores premium (mantendo identidade Vello)
/// - 🌈 Gradientes sofisticados
/// - 📦 Sombras e elevações profissionais
/// - 📝 Sistema tipográfico moderno
/// - ✨ Componentes glassmorphism
/// 
/// 🔧 DEBUG INFO: Use este arquivo para centralizar toda identidade visual
/// 📊 MONITORAMENTO: Monitore via console para identificar problemas de tema
import 'package:flutter/material.dart';

/// 🏛️ CLASSE PRINCIPAL - TOKENS DE DESIGN PREMIUM
/// 📋 DESCRIÇÃO: Centraliza todos os tokens de design do sistema Vello
/// 🎨 FUNCIONALIDADE: Define cores, tipografia, espaçamentos e animações
/// ⚡ PERFORMANCE: Estrutura otimizada com constantes compiladas
/// 🐛 DEBUG: Use print() para logs de uso dos tokens
class VelloTokensPremium {
  
  /// 🔥 CONSTRUTOR PRIVADO - IMPEDE INSTANCIAÇÃO
  /// 🚫 Esta classe só deve ser usada como constantes estáticas
  /// 🔧 DEBUG: Se aparecer erro de instanciação, usar VelloTokensPremium.cor
  VelloTokensPremium._();

  // ========== 🎨 CORES PRINCIPAIS PREMIUM ==========
  /// 🧡 COR LARANJA VELLO - IDENTIDADE PRINCIPAL
  /// 🎯 USO: Botões primários, destaques, CTAs principais
  /// 🔧 DEBUG: print('🧡 Usando cor principal: ${VelloTokensPremium.brandPrimary}')
  static const Color brandPrimary = Color(0xFFFF6B35);      // Laranja Vello original
  
  /// 🔥 VERSÃO ESCURA DO LARANJA - PARA HOVER E PRESSED
  /// 🎯 USO: Estados de interação, sombras coloridas
  /// 🔧 DEBUG: print('🔥 Usando cor escura: ${VelloTokensPremium.brandPrimaryDark}')
  static const Color brandPrimaryDark = Color(0xFFE55A2B);   // Versão mais escura e rica
  
  /// 🌅 VERSÃO CLARA DO LARANJA - PARA BACKGROUNDS SUTIS
  /// 🎯 USO: Fundos de cards, overlays suaves
  /// 🔧 DEBUG: print('🌅 Usando cor clara: ${VelloTokensPremium.brandPrimaryLight}')
  static const Color brandPrimaryLight = Color(0xFFFF8A5C);  // Versão mais clara
  
  /// 🌸 VERSÃO ULTRA CLARA - PARA BACKGROUNDS DELICADOS
  /// 🎯 USO: Seções de destaque, areas de foco
  /// 🔧 DEBUG: print('🌸 Usando cor ultra clara: ${VelloTokensPremium.brandPrimaryUltraLight}')
  static const Color brandPrimaryUltraLight = Color(0xFFFFF0EC); // Para backgrounds

  /// 🔵 COR AZUL VELLO - IDENTIDADE SECUNDÁRIA
  /// 🎯 USO: Links, botões secundários, informações
  /// 🔧 DEBUG: print('🔵 Usando azul: ${VelloTokensPremium.brandSecondary}')
  static const Color brandSecondary = Color(0xFF1976D2);     // Azul Vello original
  
  /// 🌀 VERSÃO ESCURA DO AZUL - PARA CONTRASTE
  /// 🎯 USO: Texto em fundos claros, headers
  /// 🔧 DEBUG: print('🌀 Usando azul escuro: ${VelloTokensPremium.brandSecondaryDark}')
  static const Color brandSecondaryDark = Color(0xFF0F5BA8); // Versão mais profunda
  
  /// 💙 VERSÃO CLARA DO AZUL - PARA FUNDOS
  /// 🎯 USO: Seções informativas, badges
  /// 🔧 DEBUG: print('💙 Usando azul claro: ${VelloTokensPremium.brandSecondaryLight}')
  static const Color brandSecondaryLight = Color(0xFF4A9BEC); // Versão mais clara
  
  /// 🔮 VERSÃO ULTRA CLARA DO AZUL
  /// 🎯 USO: Fundos de notificações, areas informativas
  /// 🔧 DEBUG: print('🔮 Usando azul ultra claro: ${VelloTokensPremium.brandSecondaryUltraLight}')
  static const Color brandSecondaryUltraLight = Color(0xFFF0F7FF); // Para backgrounds

  /// 💜 COR DE DESTAQUE MODERNA - ÍNDIGO
  /// 🎯 USO: Elementos premium, badges especiais
  /// 🔧 DEBUG: print('💜 Usando cor de destaque: ${VelloTokensPremium.brandAccent}')
  static const Color brandAccent = Color(0xFF6366F1);        // Índigo moderno
  
  /// ✅ COR DE SUCESSO - VERDE EMERALD
  /// 🎯 USO: Mensagens de sucesso, status positivos
  /// 🔧 DEBUG: print('✅ Usando cor de sucesso: ${VelloTokensPremium.brandSuccess}')
  static const Color brandSuccess = Color(0xFF10B981);       // Verde emerald
  
  /// ⚠️ COR DE AVISO - ÂMBAR
  /// 🎯 USO: Alertas, avisos importantes
  /// 🔧 DEBUG: print('⚠️ Usando cor de aviso: ${VelloTokensPremium.brandWarning}')
  static const Color brandWarning = Color(0xFFF59E0B);       // Âmbar
  
  /// ❌ COR DE ERRO - VERMELHO MODERNO
  /// 🎯 USO: Erros, validações falhas
  /// 🔧 DEBUG: print('❌ Usando cor de erro: ${VelloTokensPremium.brandError}')
  static const Color brandError = Color(0xFFEF4444);         // Vermelho moderno

  // ========== 🌫️ CORES NEUTRAS PREMIUM ==========
  /// Sistema de neutros modernos baseado em slate para consistência visual
  /// 🔧 DEBUG: Use estas cores para manter hierarquia visual consistente
  
  /// ⚪ BRANCO PURO - BASE PRINCIPAL
  /// 🎯 USO: Backgrounds principais, texto em fundos escuros
  /// 🔧 DEBUG: print('⚪ Usando branco: ${VelloTokensPremium.white}')
  static const Color white = Color(0xFFFFFFFF);
  
  /// ⚫ PRETO PURO - CONTRASTE MÁXIMO
  /// 🎯 USO: Texto principal, ícones em fundos claros
  /// 🔧 DEBUG: print('⚫ Usando preto: ${VelloTokensPremium.black}')
  static const Color black = Color(0xFF000000);

  /// 🌫️ ESCALA DE CINZAS SLATE - TONS MODERNOS
  /// 🎯 USO: Hierarquia visual, backgrounds secundários
  /// 🔧 DEBUG: print('🌫️ Usando slate: ${cor_utilizada}')
  static const Color slate50 = Color(0xFFF8FAFC);   // Mais claro
  static const Color slate100 = Color(0xFFF1F5F9);  // Muito claro
  static const Color slate200 = Color(0xFFE2E8F0);  // Claro
  static const Color slate300 = Color(0xFFCBD5E1);  // Médio claro
  static const Color slate400 = Color(0xFF94A3B8);  // Médio
  static const Color slate500 = Color(0xFF64748B);  // Médio escuro
  static const Color slate600 = Color(0xFF475569);  // Escuro
  static const Color slate700 = Color(0xFF334155);  // Muito escuro
  static const Color slate800 = Color(0xFF1E293B);  // Quase preto
  static const Color slate900 = Color(0xFF0F172A);  // Mais escuro

  /// 📋 ALIASES SEMÂNTICOS - PARA FACILITAR USO
  /// 🎯 USO: Use estes nomes para contextos específicos
  /// 🔧 DEBUG: Monitore uso com print('📋 Usando surface: ${VelloTokensPremium.surface}')
  static const Color surface = slate50;                // Superfície principal
  static const Color surfaceVariant = slate100;        // Superfície variante
  static const Color background = white;               // Fundo principal
  static const Color backgroundSecondary = slate50;    // Fundo secundário

  /// ✍️ CORES DE TEXTO - HIERARQUIA VISUAL
  /// 🎯 USO: Hierarquia de importância textual
  /// 🔧 DEBUG: print('✍️ Usando cor de texto: ${cor_texto}')
  static const Color textPrimary = slate900;     // Texto principal (mais escuro)
  static const Color textSecondary = slate600;   // Texto secundário
  static const Color textTertiary = slate400;    // Texto terciário (menos importante)
  static const Color textOnBrand = white;        // Texto sobre cores da marca

  // ========== 🌈 GRADIENTES PREMIUM ==========
  /// Sistema de gradientes modernos e sofisticados para efeitos visuais avançados
  /// 🔧 DEBUG: print('🌈 Aplicando gradiente: ${nome_gradiente}')
  
  /// 🔥 GRADIENTE PRINCIPAL - LARANJA VELLO
  /// 🎯 USO: Botões principais, headers importantes
  /// 🔧 DEBUG: print('🔥 Gradiente principal aplicado')
  static const LinearGradient gradientPrimary = LinearGradient(
    colors: [brandPrimary, brandPrimaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 🌊 GRADIENTE SECUNDÁRIO - AZUL VELLO
  /// 🎯 USO: Elementos informativos, seções de dados
  /// 🔧 DEBUG: print('🌊 Gradiente secundário aplicado')
  static const LinearGradient gradientSecondary = LinearGradient(
    colors: [brandSecondary, brandSecondaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 🌅 GRADIENTE PÔR DO SOL - EFEITO QUENTE
  /// 🎯 USO: Elementos especiais, destaques premium
  /// 🔧 DEBUG: print('🌅 Gradiente pôr do sol aplicado')
  static const LinearGradient gradientSunset = LinearGradient(
    colors: [brandPrimary, Color(0xFFFF8A5C), Color(0xFFFFC947)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 🌊 GRADIENTE OCEANO - EFEITO FRIO
  /// 🎯 USO: Seções calm e informativas
  /// 🔧 DEBUG: print('🌊 Gradiente oceano aplicado')
  static const LinearGradient gradientOcean = LinearGradient(
    colors: [brandSecondary, Color(0xFF4A9BEC), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// ✨ GRADIENTE GLASS - EFEITO VIDRO
  /// 🎯 USO: Elementos glassmorphism, overlays
  /// 🔧 DEBUG: print('✨ Gradiente glass aplicado')
  static const LinearGradient gradientGlass = LinearGradient(
    colors: [Color(0x20FFFFFF), Color(0x10FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 💫 GRADIENTE SHIMMER - EFEITO CARREGAMENTO
  /// 🎯 USO: Loading states, skeleton screens
  /// 🔧 DEBUG: print('💫 Gradiente shimmer aplicado')
  static const LinearGradient gradientShimmer = LinearGradient(
    colors: [slate100, slate200, slate100],
    begin: Alignment(-2.0, -0.5),
    end: Alignment(2.0, 0.5),
  );

  // ========== 🏮 SOMBRAS & ELEVAÇÕES PREMIUM ==========
  /// Sistema de sombras profissional com múltiplas camadas para depth visual
  /// 🔧 DEBUG: Use print('🏮 Sombra aplicada: ${tipo_sombra}') para monitorar
  
  /// 🚫 SEM SOMBRA - PLANO
  /// 🎯 USO: Elementos que devem parecer planos
  /// 🔧 DEBUG: print('🚫 Sem sombra aplicada')
  static List<BoxShadow> get shadowNone => [];

  /// 🌙 SOMBRA PEQUENA - ELEVAÇÃO SUTIL
  /// 🎯 USO: Cards simples, botões pequenos
  /// 🔧 DEBUG: print('🌙 Sombra pequena aplicada')
  static List<BoxShadow> get shadowSM => [
    BoxShadow(
      color: slate900.withOpacity(0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  /// 🌗 SOMBRA MÉDIA - ELEVAÇÃO PADRÃO
  /// 🎯 USO: Cards principais, modais
  /// 🔧 DEBUG: print('🌗 Sombra média aplicada')
  static List<BoxShadow> get shadowMD => [
    BoxShadow(
      color: slate900.withOpacity(0.1),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: slate900.withOpacity(0.05),
      blurRadius: 2,
      offset: const Offset(0, 2),
    ),
  ];

  /// 🌕 SOMBRA GRANDE - ELEVAÇÃO ALTA
  /// 🎯 USO: Bottom sheets, dropdowns
  /// 🔧 DEBUG: print('🌕 Sombra grande aplicada')
  static List<BoxShadow> get shadowLG => [
    BoxShadow(
      color: slate900.withOpacity(0.1),
      blurRadius: 15,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: slate900.withOpacity(0.05),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
  ];

  /// 🔆 SOMBRA EXTRA GRANDE - MÁXIMA ELEVAÇÃO
  /// 🎯 USO: Overlays importantes, pop-ups
  /// 🔧 DEBUG: print('🔆 Sombra extra grande aplicada')
  static List<BoxShadow> get shadowXL => [
    BoxShadow(
      color: slate900.withOpacity(0.1),
      blurRadius: 25,
      offset: const Offset(0, 20),
    ),
    BoxShadow(
      color: slate900.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 8),
    ),
  ];

  /// 🧡 SOMBRA COLORIDA LARANJA - EFEITO MARCA
  /// 🎯 USO: Botões principais, elementos de destaque
  /// 🔧 DEBUG: print('🧡 Sombra laranja aplicada')
  static List<BoxShadow> get shadowBrandPrimary => [
    BoxShadow(
      color: brandPrimary.withOpacity(0.25),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: brandPrimary.withOpacity(0.1),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
  ];

  /// 💙 SOMBRA COLORIDA AZUL - EFEITO INFORMATIVO
  /// 🎯 USO: Elementos informativos, links importantes
  /// 🔧 DEBUG: print('💙 Sombra azul aplicada')
  static List<BoxShadow> get shadowBrandSecondary => [
    BoxShadow(
      color: brandSecondary.withOpacity(0.25),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: brandSecondary.withOpacity(0.1),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
  ];

  // ========== 🔄 BORDER RADIUS PREMIUM ==========
  /// Sistema de bordas arredondadas para consistencia visual
  /// 🔧 DEBUG: print('🔄 Border radius aplicado: ${tipo}')
  
  /// 📐 RAIO EXTRA PEQUENO - CANTOS SUTIS
  /// 🎯 USO: Badges pequenos, ícones
  /// 🔧 DEBUG: print('📐 Radius XS aplicado')
  static const BorderRadius radiusXS = BorderRadius.all(Radius.circular(4));
  
  /// 📏 RAIO PEQUENO - PADRÃO ELEMENTOS MENORES
  /// 🎯 USO: Botões pequenos, inputs
  /// 🔧 DEBUG: print('📏 Radius SM aplicado')
  static const BorderRadius radiusSM = BorderRadius.all(Radius.circular(6));
  
  /// 📊 RAIO MÉDIO - PADRÃO PRINCIPAL
  /// 🎯 USO: Botões padrão, cards simples
  /// 🔧 DEBUG: print('📊 Radius MD aplicado')
  static const BorderRadius radiusMD = BorderRadius.all(Radius.circular(8));
  
  /// 📈 RAIO GRANDE - ELEMENTOS IMPORTANTES
  /// 🎯 USO: Cards principais, containers
  /// 🔧 DEBUG: print('📈 Radius LG aplicado')
  static const BorderRadius radiusLG = BorderRadius.all(Radius.circular(12));
  
  /// 🎪 RAIO EXTRA GRANDE - DESTAQUES
  /// 🎯 USO: Modais, elementos de destaque
  /// 🔧 DEBUG: print('🎪 Radius XL aplicado')
  static const BorderRadius radiusXL = BorderRadius.all(Radius.circular(16));
  
  /// 🎭 RAIO MÁXIMO - ELEMENTOS ESPECIAIS
  /// 🎯 USO: Bottom sheets, overlays
  /// 🔧 DEBUG: print('🎭 Radius XXL aplicado')
  static const BorderRadius radiusXXL = BorderRadius.all(Radius.circular(24));
  
  /// 🔵 RAIO COMPLETO - ELEMENTOS CIRCULARES
  /// 🎯 USO: Botões circulares, avatares
  /// 🔧 DEBUG: print('🔵 Radius FULL aplicado')
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(9999));

  // ========== 📏 ESPAÇAMENTOS PREMIUM ==========
  /// Sistema de espaçamentos consistente baseado em múltiplos de 4
  /// 🔧 DEBUG: print('📏 Espaçamento aplicado: ${valor}px')
  
  /// 🔸 ESPAÇO EXTRA PEQUENO - 4px
  /// 🎯 USO: Espaçamentos mínimos, ajustes finos
  /// 🔧 DEBUG: print('🔸 Espaço XS: ${VelloTokensPremium.spaceXS}px')
  static const double spaceXS = 4;
  
  /// 🔹 ESPAÇO PEQUENO - 8px
  /// 🎯 USO: Padding interno, gaps pequenos
  /// 🔧 DEBUG: print('🔹 Espaço SM: ${VelloTokensPremium.spaceSM}px')
  static const double spaceSM = 8;
  
  /// 🔸 ESPAÇO MÉDIO - 12px
  /// 🎯 USO: Espaçamentos padrão entre elementos
  /// 🔧 DEBUG: print('🔸 Espaço MD: ${VelloTokensPremium.spaceMD}px')
  static const double spaceMD = 12;
  
  /// 🔳 ESPAÇO GRANDE - 16px
  /// 🎯 USO: Margins, padding de containers
  /// 🔧 DEBUG: print('🔳 Espaço LG: ${VelloTokensPremium.spaceLG}px')
  static const double spaceLG = 16;
  
  /// 🟦 ESPAÇO EXTRA GRANDE - 20px
  /// 🎯 USO: Seções, separação de grupos
  /// 🔧 DEBUG: print('🟦 Espaço XL: ${VelloTokensPremium.spaceXL}px')
  static const double spaceXL = 20;
  
  /// 🟪 ESPAÇO DUPLO EXTRA - 24px
  /// 🎯 USO: Padding de telas, seções principais
  /// 🔧 DEBUG: print('🟪 Espaço XXL: ${VelloTokensPremium.spaceXXL}px')
  static const double spaceXXL = 24;
  
  /// 🟨 ESPAÇO TRIPLO - 32px
  /// 🎯 USO: Separação de seções importantes
  /// 🔧 DEBUG: print('🟨 Espaço XXXL: ${VelloTokensPremium.spaceXXXL}px')
  static const double spaceXXXL = 32;
  
  /// 🟧 ESPAÇO QUÁDRUPLO - 40px
  /// 🎯 USO: Headers, footers
  /// 🔧 DEBUG: print('🟧 Espaço 4XL: ${VelloTokensPremium.space4XL}px')
  static const double space4XL = 40;
  
  /// 🟥 ESPAÇO QUÍNTUPLO - 48px
  /// 🎯 USO: Padding de telas principais
  /// 🔧 DEBUG: print('🟥 Espaço 5XL: ${VelloTokensPremium.space5XL}px')
  static const double space5XL = 48;
  
  /// ⬛ ESPAÇO MÁXIMO - 64px
  /// 🎯 USO: Separações máximas entre seções
  /// 🔧 DEBUG: print('⬛ Espaço 6XL: ${VelloTokensPremium.space6XL}px')
  static const double space6XL = 64;

  // ========== ✍️ TIPOGRAFIA PREMIUM ==========
  /// Sistema tipográfico moderno baseado em Inter/SF Pro para legibilidade ótima
  /// 🔧 DEBUG: print('✍️ Tipografia aplicada: ${nome_estilo}')
  
  /// 🔤 FONTES PRINCIPAIS - HIERARQUIA TIPOGRÁFICA
  /// 🎯 USO: Definir família de fontes consistente
  /// 🔧 DEBUG: print('🔤 Fonte primária: ${VelloTokensPremium.fontFamilyPrimary}')
  static const String fontFamilyPrimary = 'Inter';           // Fonte principal
  static const String fontFamilySecondary = 'SF Pro Display'; // Fonte secundária
  static const String fontFamilyMono = 'SF Mono';            // Fonte monoespaçada

  /// 🏆 DISPLAY GRANDE - TÍTULOS PRINCIPAIS
  /// 🎯 USO: Títulos de tela, headers importantes
  /// 🔧 DEBUG: print('🏆 Display Large aplicado')
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.02,
    height: 1.2,
    color: textPrimary,
  );

  /// 🥈 DISPLAY MÉDIO - SUBTÍTULOS IMPORTANTES
  /// 🎯 USO: Subtítulos de seção, títulos secundários
  /// 🔧 DEBUG: print('🥈 Display Medium aplicado')
  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.01,
    height: 1.25,
    color: textPrimary,
  );

  /// 🥉 DISPLAY PEQUENO - TÍTULOS MENORES
  /// 🎯 USO: Títulos de cards, cabeçalhos
  /// 🔧 DEBUG: print('🥉 Display Small aplicado')
  static const TextStyle displaySmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  /// 📰 HEADLINE GRANDE - TÍTULOS DE CONTEÚDO
  /// 🎯 USO: Títulos de artigos, seções
  /// 🔧 DEBUG: print('📰 Headline Large aplicado')
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: textPrimary,
  );

  /// 📄 HEADLINE MÉDIO - SUBTÍTULOS
  /// 🎯 USO: Subtítulos, headers de listas
  /// 🔧 DEBUG: print('📄 Headline Medium aplicado')
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: textPrimary,
  );

  /// 📝 HEADLINE PEQUENO - TÍTULOS MENORES
  /// 🎯 USO: Títulos de componentes, labels
  /// 🔧 DEBUG: print('📝 Headline Small aplicado')
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: textPrimary,
  );

  /// 📖 BODY GRANDE - TEXTO PRINCIPAL
  /// 🎯 USO: Texto principal, parágrafos importantes
  /// 🔧 DEBUG: print('📖 Body Large aplicado')
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: textPrimary,
  );

  /// 📃 BODY MÉDIO - TEXTO PADRÃO
  /// 🎯 USO: Texto padrão, descrições
  /// 🔧 DEBUG: print('📃 Body Medium aplicado')
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: textPrimary,
  );

  /// 🔍 BODY PEQUENO - TEXTO SECUNDÁRIO
  /// 🎯 USO: Texto secundário, observações
  /// 🔧 DEBUG: print('🔍 Body Small aplicado')
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: textSecondary,
  );

  /// 🏷️ LABEL GRANDE - RÓTULOS IMPORTANTES
  /// 🎯 USO: Labels de campos, botões
  /// 🔧 DEBUG: print('🏷️ Label Large aplicado')
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: textPrimary,
  );

  /// 🏷️ LABEL MÉDIO - RÓTULOS PADRÃO
  /// 🎯 USO: Labels secundários, hints
  /// 🔧 DEBUG: print('🏷️ Label Medium aplicado')
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: textSecondary,
  );

  /// 🔖 LABEL PEQUENO - RÓTULOS MENORES
  /// 🎯 USO: Timestamps, badges, status
  /// 🔧 DEBUG: print('🔖 Label Small aplicado')
  static const TextStyle labelSmall = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: textTertiary,
  );

  // ========== 🧩 TOKENS ESPECÍFICOS DE COMPONENTES ==========
  /// Tokens específicos para componentes premium com consistência visual
  /// 🔧 DEBUG: print('🧩 Token de componente aplicado: ${nome_componente}')

  /// 📱 APP BAR PREMIUM - CONFIGURAÇÕES
  /// 🎯 USO: Headers principais da aplicação
  /// 🔧 DEBUG: print('📱 AppBar: altura=${appBarHeight}, cor=${appBarBackground}')
  static const double appBarHeight = 56;          // Altura padrão
  static const Color appBarBackground = white;    // Fundo branco
  static const Color appBarForeground = textPrimary; // Texto escuro
  static const double appBarElevation = 0;        // Sem sombra por padrão

  /// 🎴 CARDS PREMIUM - CONFIGURAÇÕES
  /// 🎯 USO: Containers de conteúdo principais
  /// 🔧 DEBUG: print('🎴 Card: fundo=${cardBackground}, elevação=${cardElevation}')
  static const Color cardBackground = white;      // Fundo branco
  static const double cardElevation = 0;          // Sem elevação por padrão
  static const BorderRadius cardRadius = radiusLG; // Cantos arredondados

  /// 🔘 BOTÕES PREMIUM - CONFIGURAÇÕES
  /// 🎯 USO: Elementos de ação principais
  /// 🔧 DEBUG: print('🔘 Botão: altura=${buttonHeight}, padding=${buttonPadding}')
  static const double buttonHeight = 48;          // Altura padrão
  static const BorderRadius buttonRadius = radiusLG; // Cantos arredondados
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);

  /// 📋 BOTTOM SHEET PREMIUM - CONFIGURAÇÕES
  /// 🎯 USO: Modais que sobem da parte inferior
  /// 🔧 DEBUG: print('📋 BottomSheet: radius=${bottomSheetRadius}')
  static const BorderRadius bottomSheetRadius = BorderRadius.vertical(top: Radius.circular(24));

  // ========== ⏱️ DURAÇÕES DE ANIMAÇÃO ==========
  /// Sistema de durações consistente para animações fluidas
  /// 🔧 DEBUG: print('⏱️ Animação: duração=${duracao.inMilliseconds}ms')
  
  /// ⚡ ANIMAÇÃO RÁPIDA - MICRO-INTERAÇÕES
  /// 🎯 USO: Hovers, clicks, mudanças sutis
  /// 🔧 DEBUG: print('⚡ Animação rápida: ${animationFast.inMilliseconds}ms')
  static const Duration animationFast = Duration(milliseconds: 150);
  
  /// 🚀 ANIMAÇÃO MÉDIA - TRANSIÇÕES PADRÃO
  /// 🎯 USO: Transições de tela, fade in/out
  /// 🔧 DEBUG: print('🚀 Animação média: ${animationMedium.inMilliseconds}ms')
  static const Duration animationMedium = Duration(milliseconds: 250);
  
  /// 🎭 ANIMAÇÃO LENTA - TRANSIÇÕES COMPLEXAS
  /// 🎯 USO: Animações elaboradas, transformações
  /// 🔧 DEBUG: print('🎭 Animação lenta: ${animationSlow.inMilliseconds}ms')
  static const Duration animationSlow = Duration(milliseconds: 350);
  
  /// 🐌 ANIMAÇÃO EXTRA LENTA - EFEITOS ESPECIAIS
  /// 🎯 USO: Animações de carregamento, efeitos especiais
  /// 🔧 DEBUG: print('🐌 Animação extra lenta: ${animationXSlow.inMilliseconds}ms')
  static const Duration animationXSlow = Duration(milliseconds: 500);

  /// 🎪 CURVAS DE ANIMAÇÃO PREMIUM
  /// 🎯 USO: Definir tipo de easing para animações
  /// 🔧 DEBUG: print('🎪 Curva aplicada: ${nome_curva}')
  static const Curve curveDefault = Curves.easeInOutCubic;  // Padrão suave
  static const Curve curveSpring = Curves.elasticOut;       // Efeito mola
  static const Curve curveBounce = Curves.bounceOut;        // Efeito bounce

  // ========== ✨ GLASSMORPHISM PREMIUM ==========
  /// Configurações para efeitos glass modernos
  /// 🔧 DEBUG: print('✨ Glassmorphism aplicado: ${tipo}')
  
  /// 🌫️ DECORAÇÃO GLASS PADRÃO - TRANSPARÊNCIA SUTIL
  /// 🎯 USO: Overlays, cards transparentes
  /// 🔧 DEBUG: print('🌫️ Glass decoration padrão aplicada')
  static BoxDecoration get glassDecoration => BoxDecoration(
    gradient: gradientGlass,
    borderRadius: radiusLG,
    border: Border.all(
      color: white.withOpacity(0.2),
      width: 1,
    ),
    boxShadow: shadowMD,
  );

  /// 💎 DECORAÇÃO GLASS FORTE - TRANSPARÊNCIA ACENTUADA
  /// 🎯 USO: Modais importantes, elementos de destaque
  /// 🔧 DEBUG: print('💎 Glass decoration forte aplicada')
  static BoxDecoration get glassDecorationStrong => BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0x40FFFFFF), Color(0x20FFFFFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: radiusLG,
    border: Border.all(
      color: white.withOpacity(0.3),
      width: 1.5,
    ),
    boxShadow: shadowLG,
  );

  // ========== 🔗 COMPATIBILIDADE LEGADA ==========
  /// Para compatibilidade com código existente - mapeamento de cores antigas
  /// 🔧 DEBUG: print('🔗 Usando compatibilidade: ${cor_antiga} -> ${cor_nova}')
  
  /// 🧡 CORES LEGADAS - MAPEAMENTO ANTIGO
  /// 🎯 USO: Manter compatibilidade com código existente
  /// 🔧 DEBUG: print('🧡 Cor legada mapeada: ${cor_legada}')
  static const Color laranja = brandPrimary;      // Laranja antigo -> novo
  static const Color azul = brandSecondary;       // Azul antigo -> novo
  static const Color branco = white;              // Branco antigo -> novo
  static const Color cinzaClaro = slate100;       // Cinza claro -> slate
  static const Color cinza = slate500;            // Cinza -> slate
  static const Color cinza700 = slate700;         // Cinza escuro -> slate
  static const Color cinza600 = slate600;         // Cinza médio -> slate

  /// 🌈 GRADIENTE LEGADO - COMPATIBILIDADE
  /// 🎯 USO: Manter gradientes antigos funcionando
  /// 🔧 DEBUG: print('🌈 Gradiente legado aplicado')
  static const LinearGradient gradientePrimario = gradientPrimary;

  /// 🏷️ ALIASES DE MARCA - NOMES ALTERNATIVOS
  /// 🎯 USO: Diferentes formas de referenciar cores da marca
  /// 🔧 DEBUG: print('🏷️ Alias de marca usado: ${alias}')
  static const Color brandBlue = brandSecondary;         // Azul da marca
  static const Color brandOrange = brandPrimary;         // Laranja da marca
  static const Color brandBlueLight = brandSecondaryLight;   // Azul claro
  static const Color brandOrangeLight = brandPrimaryLight;   // Laranja claro
  static const Color grayLight = slate100;               // Cinza claro

  /// ⚪ VARIAÇÕES DE BRANCO - TRANSPARÊNCIAS
  /// 🎯 USO: Overlays, transparências sobre backgrounds
  /// 🔧 DEBUG: print('⚪ Branco transparente: opacidade=${opacidade}')
  static const Color white70 = Color(0xB3FFFFFF);    // 70% de opacidade
  static const Color white54 = Color(0x8AFFFFFF);    // 54% de opacidade

  // ========== 🔧 TOKENS ESPECÍFICOS PARA COMPATIBILIDADE ==========
  /// Tokens que estavam causando erros no projeto original
  /// 🔧 DEBUG: print('🔧 Token de compatibilidade: ${token_name}')
  
  /// 🌈 CORES DA MARCA - MAPEAMENTO COMPLETO
  /// 🎯 USO: Garantir que todas as referências funcionem
  /// 🔧 DEBUG: print('🌈 Cor da marca: ${cor_especific}')
  static const Color brandPrimaryBlue = brandSecondary;        // Azul principal
  static const Color brandPrimaryBlueAlt = brandSecondaryLight; // Azul alternativo
  static const Color brandPrimaryBlueDark = brandSecondaryDark; // Azul escuro
  static const Color brandPrimaryOrange = brandPrimary;        // Laranja principal
  static const Color brandPrimaryError = brandError;          // Erro
  static const Color brandPrimarySuccess = brandSuccess;      // Sucesso
  static const Color brandPrimaryWarning = brandWarning;      // Aviso
  static const Color brandPrimaryAccent = brandAccent;        // Destaque
  static const Color brandPrimaryPrimary = brandPrimary;      // Principal duplicado
  static const Color brandPrimarySecondary = brandSecondary;  // Secundário duplicado

  /// 🌫️ CORES NEUTRAS - COMPATIBILIDADE COMPLETA
  /// 🎯 USO: Manter consistência com código legado
  /// 🔧 DEBUG: print('🌫️ Cor neutra: ${cor_neutra}')
  static const Color gray50 = slate50;              // Cinza 50
  static const Color gray100 = slate100;            // Cinza 100
  static const Color gray200 = slate200;            // Cinza 200
  static const Color gray300 = slate300;            // Cinza 300
  static const Color gray400 = slate400;            // Cinza 400
  static const Color green500 = brandSuccess;       // Verde padrão
  static const Color red500 = brandError;           // Vermelho padrão
  static const Color whiteBackground = white;       // Fundo branco
  static const Color darkSurface = slate800;        // Superfície escura
  static const Color glassBackground = Color(0x80FFFFFF);     // Fundo glass claro
  static const Color glassBackgroundDark = Color(0x80000000); // Fundo glass escuro

  /// 🎯 CORES DE ESTADO - FEEDBACK VISUAL
  /// 🎯 USO: Estados de sucesso, erro, aviso
  /// 🔧 DEBUG: print('🎯 Estado: ${tipo_estado} = ${cor}')
  static const Color success = brandSuccess;           // Sucesso
  static const Color successLight = Color(0xFF6EE7B7); // Sucesso claro
  static const Color successDark = Color(0xFF047857);  // Sucesso escuro
  static const Color warning = brandWarning;           // Aviso
  static const Color warningDark = Color(0xFFD97706);  // Aviso escuro
  static const Color danger = brandError;              // Perigo
  static const Color dangerDark = Color(0xFFDC2626);   // Perigo escuro
  static const Color info = brandSecondary;            // Informação
  static const Color infoCyan = Color(0xFF06B6D4);     // Info ciano
  static const Color infoDark = brandSecondaryDark;    // Info escuro

  /// 📏 ESPAÇAMENTOS ALTERNATIVOS - COMPATIBILIDADE
  /// 🎯 USO: Nomes alternativos para espaçamentos
  /// 🔧 DEBUG: print('📏 Espaçamento alternativo: ${nome} = ${valor}px')
  static const double spaceS = spaceSM;     // Small alternativo
  static const double spaceM = spaceLG;     // Medium alternativo  
  static const double spaceL = spaceXXL;    // Large alternativo
  // spaceXL já está definido acima como 20

  /// 🔄 RAIOS ALTERNATIVOS - COMPATIBILIDADE
  /// 🎯 USO: Nomes alternativos para border radius
  /// 🔧 DEBUG: print('🔄 Radius alternativo: ${nome}')
  static const BorderRadius radiusSmall = BorderRadius.all(Radius.circular(4.0));
  static const BorderRadius radiusMedium = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius radiusLarge = BorderRadius.all(Radius.circular(12.0));

  /// 🏮 ELEVAÇÕES ALTERNATIVAS - COMPATIBILIDADE
  /// 🎯 USO: Sombras com nomes alternativos
  /// 🔧 DEBUG: print('🏮 Elevação alternativa: ${nome}')
  static const List<BoxShadow> elevationLow = [
    BoxShadow(
      color: Color(0x1F000000),
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevationMedium = [
    BoxShadow(
      color: Color(0x24000000),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];

  /// 🌈 GRADIENTES ALTERNATIVOS - COMPATIBILIDADE
  /// 🎯 USO: Gradientes específicos para estados
  /// 🔧 DEBUG: print('🌈 Gradiente alternativo: ${nome}')
  static const LinearGradient gradientSuccess = LinearGradient(
    colors: [success, successLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 📐 DIMENSÕES PADRÃO - ACESSIBILIDADE
  /// 🎯 USO: Garantir targets de toque adequados
  /// 🔧 DEBUG: print('📐 Target mínimo: ${minTouchTarget}px')
  static const double minTouchTarget = 44.0;
}

/// 🧰 EXTENSÃO UTILITÁRIA - MÉTODOS AUXILIARES
/// 🎯 PROPÓSITO: Adicionar métodos utilitários aos tokens
/// 🔧 DEBUG: Use para manipular cores dinamicamente
/// 📊 MONITORAMENTO: Monitore uso com print() nos métodos
extension VelloTokensPremiumExtension on VelloTokensPremium {
  
  /// 🎨 APLICAR OPACIDADE A UMA COR
  /// 🎯 USO: Criar versões transparentes de cores
  /// 🔧 DEBUG: print('🎨 Opacidade aplicada: ${opacity} em ${color}')
  /// @param color Cor base para aplicar opacidade
  /// @param opacity Valor de 0.0 a 1.0 para transparência
  /// @return Color com opacidade aplicada
  static Color withOpacity(Color color, double opacity) {
    if (opacity < 0.0 || opacity > 1.0) {
      print('⚠️ AVISO: Opacidade deve estar entre 0.0 e 1.0, recebido: $opacity');
    }
    print('🎨 Aplicando opacidade $opacity à cor ${color.toString()}');
    return color.withOpacity(opacity);
  }

  /// ☀️ CLAREAR UMA COR
  /// 🎯 USO: Criar versões mais claras de cores
  /// 🔧 DEBUG: print('☀️ Clareando cor: ${color} em ${amount}')
  /// @param color Cor base para clarear
  /// @param amount Quantidade de clareamento (0.0 a 1.0)
  /// @return Color mais clara
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1, 'Amount deve estar entre 0 e 1');
    print('☀️ Clareando cor ${color.toString()} em $amount');
    
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    final result = hslLight.toColor();
    
    print('✅ Cor clareada resultante: ${result.toString()}');
    return result;
  }

  /// 🌙 ESCURECER UMA COR
  /// 🎯 USO: Criar versões mais escuras de cores
  /// 🔧 DEBUG: print('🌙 Escurecendo cor: ${color} em ${amount}')
  /// @param color Cor base para escurecer
  /// @param amount Quantidade de escurecimento (0.0 a 1.0)
  /// @return Color mais escura
  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1, 'Amount deve estar entre 0 e 1');
    print('🌙 Escurecendo cor ${color.toString()} em $amount');
    
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    final result = hslDark.toColor();
    
    print('✅ Cor escurecida resultante: ${result.toString()}');
    return result;
  }
}

/// 🏁 FIM DO SISTEMA DE TOKENS PREMIUM VELLO
/// 📊 ESTATÍSTICAS: 
/// - 🎨 50+ cores definidas com variações
/// - 🌈 8 gradientes premium configurados  
/// - 🏮 10 tipos de sombras e elevações
/// - ✍️ 12 estilos tipográficos
/// - 📏 10 valores de espaçamento
/// - 🔄 7 tipos de border radius
/// - ⏱️ 4 durações de animação
/// - 🧩 Tokens específicos para 5+ componentes
/// 
/// 🔧 DEBUG FINAL: Sistema completo de design tokens carregado com sucesso!
/// 🎯 USO: import 'path/to/vello_tokens_premium.dart'; 
/// 💡 EXEMPLO: Container(color: VelloTokensPremium.brandPrimary)