import 'package:flutter/material.dart';

/// 🎨 Design Tokens Vello - Sistema Unificado de Tokens
/// 🎯 Fonte única para todas as cores, espaçamentos e elevações do app
/// 
/// 🚀 ETAPA 5: Consolidação completa dos tokens de design
/// ✅ - Substitui app_colors.dart, vello_colors.dart e colors.dart
/// 🎯 - Zero cores hardcoded no código
/// 📱 - Material 3 ColorScheme integrado
/// 🔧 - Sistema centralizado para debug e manutenção
/// 🐛 DEBUG: Use console.log para verificar aplicação correta das cores
class VelloTokens {
  // ========== 🧡 BRAND COLORS (CORES DA MARCA) ==========
  // 🔧 CORREÇÃO: Remover auto-referências, usar valores literais para performance
  
  /// 🧡 Cor principal da marca Vello - Laranja vibrante
  /// 🎯 Usado em: Botões primários, AppBar, FAB, elementos de destaque
  /// 🐛 Debug: Se não aparecer, verificar se tema está aplicado
  static const Color brand = Color(0xFFFF6B35);  // Laranja principal
  
  /// 🟠 Variação clara da marca - Para hovers e states
  /// 🎯 Usado em: Estados hover, backgrounds claros, overlays
  /// 💡 Tip: Use para feedback visual em interações
  static const Color brandLight = Color(0xFFFF8A65);
  
  /// 🔶 Variação escura da marca - Para pressed states  
  /// 🎯 Usado em: Estados pressed, bordas, elementos ativos
  /// ⚡ Performance: Pré-calculada para evitar computação runtime
  static const Color brandDark = Color(0xFFE64A19);
  
  // 🧡 Variações específicas encontradas no código - Compatibilidade
  /// 🧡 Alias para brand (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'brand'
  static const Color brandOrange = Color(0xFFFF6B35);    // De app_colors.dart
  
  /// 🔶 Alias para brandDark (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'brandDark'  
  static const Color brandOrangeDark = Color(0xFFE64A19);
  
  /// 🟠 Alias para brandLight (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'brandLight'
  static const Color brandOrangeLight = Color(0xFFFF8A65);
  
  /// 🧡 Laranja com transparência 50% - Para overlays e backgrounds
  /// 🎯 Debug: Útil para identificar áreas de overlay no console
  /// 💡 Use para: Modais, overlays, estados de loading
  static const Color brandOrangeTransparent = Color(0x80FF6B35);
  
  // ========== 🔵 SECONDARY COLORS (CORES SECUNDÁRIAS) ==========
  // Cores secundárias - Azul para complementar o laranja principal
  
  /// 🔵 Cor secundária principal - Azul confiável
  /// 🎯 Usado em: Elementos informativos, links, ações secundárias
  /// 🎨 Design: Complementa o laranja da marca (cores complementares)
  static const Color secondary = Color(0xFF1976D2);
  
  /// 🔷 Azul claro - Para hovers e backgrounds secundários
  /// 💡 Tip: Use para estados hover em elementos secundários
  static const Color secondaryLight = Color(0xFF42A5F5);
  
  /// 🔹 Azul escuro - Para pressed states secundários
  /// ⚡ Performance: Estados calculados estaticamente
  static const Color secondaryDark = Color(0xFF0D47A1);
  
  // 🔵 Variações azul encontradas no código - Compatibilidade
  /// 🔵 Alias para secondary (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'secondary'
  static const Color brandBlue = Color(0xFF1976D2);      // De app_colors.dart
  
  /// 🔹 Alias para secondaryDark (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'secondaryDark'
  static const Color brandBlueDark = Color(0xFF0D47A1);
  
  /// 🔷 Alias para secondaryLight (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'secondaryLight'
  static const Color brandBlueLight = Color(0xFF42A5F5);
  
  /// 🔵 Variação alternativa do azul - Para casos específicos
  /// 🎯 Usado em: Elementos que precisam de destaque diferenciado
  static const Color brandBlueAlt = Color(0xFF2196F3);   // Variação encontrada

  // ========== 🎯 SEMANTIC COLORS (CORES SEMÂNTICAS) ==========
  // Cores com significado específico para estados e feedback
  
  // ✅ SUCCESS COLORS (CORES DE SUCESSO)
  /// ✅ Verde principal para sucesso - Transmite confirmação
  /// 🎯 Usado em: Confirmações, status positivos, checkmarks
  /// 🐛 Debug: Deve aparecer em mensagens de sucesso
  static const Color success = Color(0xFF4CAF50);
  
  /// 🟢 Verde claro - Para backgrounds de sucesso
  /// 💡 Tip: Use em containers de notificações positivas
  static const Color successLight = Color(0xFF81C784);
  
  /// 🌿 Verde escuro - Para textos em backgrounds claros de sucesso
  /// 📱 Acessibilidade: Alto contraste para legibilidade
  static const Color successDark = Color(0xFF388E3C);
  
  /// 🟢 Container de sucesso - Background suave para alertas positivos
  /// 🎨 Design: Baixa saturação para não cansar a vista
  static const Color successContainer = Color(0xFFE8F5E8);
  
  /// 🌿 Texto sobre container de sucesso - Alto contraste
  /// 📱 Acessibilidade: Garante legibilidade sobre backgrounds claros
  static const Color onSuccessContainer = Color(0xFF1B5E20);
  
  // ✅ Variações de sucesso encontradas no código - Compatibilidade
  /// ✅ Verde alternativo (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Considere usar 'success' para consistência
  static const Color successGreen = Color(0xFF28A745);    // De app_colors.dart
  
  /// ✅ Alias para success (COMPATIBILIDADE - De vello_colors.dart)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'success'
  static const Color successAlt = Color(0xFF4CAF50);      // De vello_colors.dart

  // ⚠️ WARNING COLORS (CORES DE AVISO)
  /// ⚠️ Amarelo principal para avisos - Chama atenção sem alarmar
  /// 🎯 Usado em: Avisos, alertas informativos, status pendentes
  /// 🐛 Debug: Deve aparecer em mensagens de alerta
  static const Color warning = Color(0xFFFFC107);
  
  /// 🟡 Amarelo claro - Para backgrounds de aviso
  /// 💡 Tip: Use em banners informativos
  static const Color warningLight = Color(0xFFFFD54F);
  
  /// 🟨 Amarelo escuro - Para textos em backgrounds claros de aviso
  /// 📱 Acessibilidade: Mantém legibilidade adequada
  static const Color warningDark = Color(0xFFF57F17);
  
  /// 🟡 Container de aviso - Background suave para alertas informativos
  /// 🎨 Design: Tom quente mas não agressivo
  static const Color warningContainer = Color(0xFFFFF3E0);
  
  /// 🟨 Texto sobre container de aviso - Contraste adequado
  /// 📱 Acessibilidade: Legível sobre backgrounds claros
  static const Color onWarningContainer = Color(0xFFE65100);
  
  // ⚠️ Variações de warning encontradas no código - Compatibilidade
  /// ⚠️ Alias para warning (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Gradualmente substituir por 'warning'
  static const Color warningYellow = Color(0xFFFFC107);   // De app_colors.dart
  
  /// 🟠 Laranja de aviso (COMPATIBILIDADE - De vello_colors.dart)
  /// 🎯 Usado em: Avisos que precisam mais destaque que amarelo
  static const Color warningOrange = Color(0xFFFF9800);   // De vello_colors.dart

  // ❌ DANGER/ERROR COLORS (CORES DE PERIGO/ERRO)
  /// ❌ Vermelho principal para erros - Indica problemas graves
  /// 🎯 Usado em: Erros, exclusões, status críticos
  /// 🐛 Debug: Deve aparecer em mensagens de erro
  static const Color danger = Color(0xFFE53935);
  
  /// 🔴 Vermelho claro - Para backgrounds de erro
  /// 💡 Tip: Use em alertas de erro menos críticos
  static const Color dangerLight = Color(0xFFEF5350);
  
  /// 🌹 Vermelho escuro - Para textos em backgrounds claros de erro
  /// 📱 Acessibilidade: Alto contraste para legibilidade
  static const Color dangerDark = Color(0xFFC62828);
  
  /// 🔴 Container de perigo - Background suave para alertas críticos
  /// 🎨 Design: Tom vermelho suave para não agredir visualmente
  static const Color dangerContainer = Color(0xFFFFDAD4);
  
  /// 🌹 Texto sobre container de perigo - Máximo contraste
  /// 📱 Acessibilidade: Garante legibilidade crítica
  static const Color onDangerContainer = Color(0xFF410002);
  
  // ❌ Variações de erro encontradas no código - Compatibilidade
  /// ❌ Alias principal para danger (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Use 'danger' para maior clareza semântica
  static const Color error = Color(0xFFE53935);           // Principal
  
  /// ❌ Vermelho alternativo (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Considere usar 'danger' para consistência
  static const Color errorRed = Color(0xFFDC3545);        // De app_colors.dart
  
  /// 🚨 Vermelho para emergências - Tom mais intenso
  /// 🎯 Usado em: Situações de emergência, alertas críticos de segurança
  static const Color errorEmergency = Color(0xFFD32F2F);  // Emergência

  // ℹ️ INFO COLORS (CORES INFORMATIVAS)
  /// ℹ️ Azul informativo - Para dados neutros e informativos
  /// 🎯 Usado em: Tooltips, ajudas, informações complementares
  /// 🐛 Debug: Deve aparecer em elementos informativos
  /// 🔧 CORREÇÃO: Definir 'info' apenas uma vez para evitar duplicata
  static const Color info = Color(0xFF2196F3);
  
  /// 💙 Azul informativo claro - Para backgrounds informativos
  /// 💡 Tip: Use em banners de ajuda e tutoriais
  static const Color infoLight = Color(0xFF64B5F6);
  
  /// 🔷 Azul informativo escuro - Para textos informativos
  /// 📱 Acessibilidade: Contraste adequado para leitura
  static const Color infoDark = Color(0xFF1565C0);
  
  // ℹ️ Variações de info encontradas no código - Compatibilidade
  /// 💙 Ciano informativo (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Para casos onde precisa diferenciar de 'info'
  static const Color infoCyan = Color(0xFF17A2B8);        // De app_colors.dart

  // ========== ⚫ NEUTRAL COLORS (CORES NEUTRAS) ==========
  // Escala de cinza padronizada para textos, backgrounds e bordas
  
  /// ⚪ Branco puro - Background principal e textos sobre cores escuras
  /// 🎯 Usado em: Backgrounds principais, texto sobre cores escuras
  /// 🐛 Debug: Base para verificar contraste de outros elementos
  static const Color white = Color(0xFFFFFFFF);
  
  /// ⚫ Preto puro - Textos principais e elementos de alto contraste
  /// 🎯 Usado em: Textos principais, ícones, bordas de destaque
  /// 📱 Acessibilidade: Máximo contraste disponível
  static const Color black = Color(0xFF000000);
  
  // 🎨 Escala de cinza padronizada Material Design
  /// 🤍 Cinza mais claro - Backgrounds muito sutis
  /// 🎯 Usado em: Backgrounds de seções, áreas de conteúdo
  static const Color gray50 = Color(0xFFFAFAFA);
  
  /// 🤍 Cinza muito claro - Cards e containers
  /// 🎯 Usado em: Cards, modais, surfaces elevadas
  static const Color gray100 = Color(0xFFF5F5F5);
  
  /// ⚪ Cinza claro - Bordas e divisores
  /// 🎯 Usado em: Bordas de campos, divisores, separadores
  static const Color gray200 = Color(0xFFEEEEEE);
  
  /// ⚪ Cinza médio-claro - Bordas mais visíveis
  /// 🎯 Usado em: Bordas de inputs, outlines
  static const Color gray300 = Color(0xFFE0E0E0);
  
  /// ⚫ Cinza médio - Elementos desabilitados
  /// 🎯 Usado em: Estados disabled, placeholders
  static const Color gray400 = Color(0xFFBDBDBD);
  
  /// ⚫ Cinza médio-escuro - Textos secundários
  /// 🎯 Usado em: Textos secundários, labels, hints
  static const Color gray500 = Color(0xFF9E9E9E);
  
  /// ⚫ Cinza escuro - Textos de apoio
  /// 🎯 Usado em: Textos de apoio, ícones secundários
  static const Color gray600 = Color(0xFF757575);
  
  /// ⚫ Cinza muito escuro - Textos principais em backgrounds claros
  /// 🎯 Usado em: Textos principais, headings
  static const Color gray700 = Color(0xFF616161);
  
  /// ⚫ Cinza quase preto - Elementos de destaque
  /// 🎯 Usado em: Textos importantes, ícones principais
  static const Color gray800 = Color(0xFF424242);
  
  /// ⚫ Cinza mais escuro - Textos de máximo contraste
  /// 🎯 Usado em: Títulos, textos críticos
  static const Color gray900 = Color(0xFF212121);
  
  // 🔧 Variações de cinza encontradas no código - Compatibilidade
  /// 🤍 Alias para gray100 (COMPATIBILIDADE - De app_colors.dart)
  /// 🔄 MIGRAÇÃO: Use gray100 para consistência
  static const Color grayLight = Color(0xFFF5F5F5);       // De app_colors.dart
  
  /// ⚫ Alias para gray500 (COMPATIBILIDADE - De vello_colors.dart)
  /// 🔄 MIGRAÇÃO: Use gray500 para clareza
  static const Color grayAlt = Color(0xFF9E9E9E);         // De vello_colors.dart
  
  /// 🚫 Cinza para elementos desabilitados - Estado inativo
  /// 🎯 Usado em: Botões disabled, campos inativos
  /// 🐛 Debug: Deve aparecer quando elementos estão desabilitados
  static const Color grayDisabled = Color(0xFFBDBDBD);
  
  /// 🌊 Cinza para sombras - Efeitos de profundidade
  /// 🎯 Usado em: Box shadows, elevações
  /// 💡 Tip: Use com opacidade para sombras sutis
  static const Color grayShadow = Color(0xFF424242);
  
  /// 🎭 Cinza para scrim/overlay - Backgrounds de modais
  /// 🎯 Usado em: Overlays de modais, backgrounds semitransparentes
  /// 🐛 Debug: Deve escurecer conteúdo atrás de modais
  static const Color grayScrim = Color(0x80000000);
  
  /// ⚫ Preto transparente - Overlays e sombras
  /// 🎯 Usado em: Overlays, shadows, backgrounds temporários
  static const Color grayTransparent = Color(0x80000000); // pretoTransparente
  
  // 🔧 Escala adicional encontrada no código - Compatibilidade app_colors format
  /// 🤍 Alias para gray100 (COMPATIBILIDADE - Formato app_colors)
  /// 🔄 MIGRAÇÃO: Use gray100 ao invés de gray_100
  static const Color gray_100 = Color(0xFFF5F5F5);        // app_colors format
  
  /// ⚪ Cinza claro específico (COMPATIBILIDADE)
  /// 🎯 Tom específico usado em alguns componentes legados
  static const Color gray_200 = Color(0xFFE9ECEF);
  
  /// ⚪ Cinza médio-claro específico (COMPATIBILIDADE)
  /// 🎯 Tom intermediário para casos específicos
  static const Color gray_300 = Color(0xFFDEE2E6);
  
  /// ⚫ Cinza médio específico (COMPATIBILIDADE)
  /// 🎯 Tom específico para elementos de interface
  static const Color gray_400 = Color(0xFFCED4DA);
  
  /// ⚫ Cinza médio-escuro específico (COMPATIBILIDADE)
  /// 🎯 Tom específico para textos secundários
  static const Color gray_500 = Color(0xFFADB5BD);
  
  /// ⚫ Cinza escuro específico (COMPATIBILIDADE)
  /// 🎯 Tom específico para textos de apoio
  static const Color gray_600 = Color(0xFF6C757D);
  
  /// ⚫ Alias para gray700 (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Use gray700 para consistência
  static const Color gray_700 = Color(0xFF616161);
  
  /// ⚫ Cinza muito escuro específico (COMPATIBILIDADE)
  /// 🎯 Tom específico para elementos importantes
  static const Color gray_800 = Color(0xFF343A40);
  
  /// ⚫ Alias para gray900 (COMPATIBILIDADE)
  /// 🔄 MIGRAÇÃO: Use gray900 para consistência
  static const Color gray_900 = Color(0xFF212121);

  // ========== 🏠 SURFACE COLORS (CORES DE SUPERFÍCIE) ==========
  // Cores de superfície Material 3 - Para backgrounds e containers
  
  /// 🏠 Superfície principal - Background base da aplicação
  /// 🎯 Usado em: Background principal de telas
  /// 🐛 Debug: Base visual da aplicação - deve ser consistente
  static const Color surface = Color(0xFFFFFFFF);
  
  /// 📄 Variação de superfície - Containers e cards
  /// 🎯 Usado em: Cards, containers, elementos elevados
  /// 💡 Tip: Diferencia elementos do background principal
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  
  /// 📦 Container de superfície - Agrupamento de elementos
  /// 🎯 Usado em: Seções, agrupamentos, containers principais
  static const Color surfaceContainer = Color(0xFFEEEEEE);
  
  /// 📦 Container baixo - Elevação mínima
  /// 🎯 Usado em: Elementos com pouca elevação visual
  /// 🎨 Design: Sutil diferenciação do background
  static const Color surfaceContainerLow = Color(0xFFF8F9FB);
  
  /// 📦 Container alto - Elevação média
  /// 🎯 Usado em: Elementos com elevação média
  /// 💡 Tip: Para cards que precisam se destacar mais
  static const Color surfaceContainerHigh = Color(0xFFE8EBF0);
  
  /// 📦 Container mais alto - Máxima elevação
  /// 🎯 Usado em: Elementos com máxima elevação visual
  /// 🎨 Design: Maior contraste com o background
  static const Color surfaceContainerHighest = Color(0xFFE0E0E0);
  
  /// ⚫ Texto sobre superfície - Cor principal de texto
  /// 🎯 Usado em: Textos principais sobre backgrounds claros
  /// 📱 Acessibilidade: Alto contraste para legibilidade
  static const Color onSurface = Color(0xFF212121);
  
  /// ⚫ Texto sobre variação de superfície - Texto secundário
  /// 🎯 Usado em: Textos secundários, labels, hints
  /// 📱 Acessibilidade: Contraste adequado para leitura
  static const Color onSurfaceVariant = Color(0xFF757575);
  
  /// ⚫ Texto sobre background - Cor de texto padrão
  /// 🎯 Usado em: Textos sobre o background principal
  /// 🐛 Debug: Deve ter contraste adequado com 'background'
  static const Color onBackground = Color(0xFF212121);
  
  // 🏠 Backgrounds específicos
  /// 🏠 Background principal - Cor de fundo base
  /// 🎯 Usado em: Scaffold, telas principais
  /// 💡 Tip: Base visual de toda a aplicação
  static const Color background = Color(0xFFFFFFFF);
  
  /// 🏠 Background secundário - Variação para seções
  /// 🎯 Usado em: Seções específicas, áreas diferenciadas
  static const Color backgroundSecondary = Color(0xFFF5F5F5);
  
  /// 🟡 Background creme - Tom quente e acolhedor
  /// 🎯 Usado em: Seções especiais, áreas de destaque caloroso
  /// 🎨 Design: Adiciona personalidade à interface
  static const Color backgroundCream = Color(0xFFFFFBF0);    // creme

  // ========== 🌙 DARK THEME COLORS (CORES PARA TEMA ESCURO) ==========
  // Cores otimizadas para modo escuro - Reduzem fadiga visual
  
  /// 🌚 Superfície escura principal - Background base do tema escuro
  /// 🎯 Usado em: Background principal em modo escuro
  /// 👁️ Benefício: Reduz fadiga visual em ambientes escuros
  static const Color darkSurface = Color(0xFF0A0A0B);
  
  /// 🌚 Variação de superfície escura - Containers em modo escuro
  /// 🎯 Usado em: Cards e containers elevados em modo escuro
  /// 💡 Tip: Sutil diferenciação do background escuro
  static const Color darkSurfaceVariant = Color(0xFF1A1A1D);
  
  /// 🤍 Texto sobre superfície escura - Texto principal claro
  /// 🎯 Usado em: Textos principais em modo escuro
  /// 📱 Acessibilidade: Alto contraste sobre backgrounds escuros
  static const Color darkOnSurface = Color(0xFFF9F9F9);
  
  /// 🤍 Texto sobre variação escura - Texto secundário claro
  /// 🎯 Usado em: Textos secundários em modo escuro
  /// 📱 Acessibilidade: Contraste adequado para leitura noturna
  static const Color darkOnSurfaceVariant = Color(0xFFBBBBBB);

  // ========== ✨ SPECIAL COLORS (CORES ESPECIAIS) ==========
  // Cores especiais e utilitárias para casos específicos
  
  /// ⭐ Cor de avaliação - Para estrelas e ratings
  /// 🎯 Usado em: Sistemas de avaliação, estrelas, feedback positivo
  /// 🐛 Debug: Deve aparecer amarelo/dourado em ratings
  static const Color rating = Color(0xFFFFC107);          // Estrelas de avaliação
  
  /// ➖ Cor de divisor - Para separar seções
  /// 🎯 Usado em: Divisores, separadores, linhas de separação
  /// 💡 Tip: Sutil mas visível o suficiente para organizar conteúdo
  static const Color divider = Color(0xFFE0E0E0);         // Divisores
  
  /// 🚨 Background claro de emergência - Para alertas críticos
  /// 🎯 Usado em: Backgrounds de alertas de emergência
  /// 🎨 Design: Tom vermelho muito claro para não agredir
  static const Color emergencyLight = Color(0xFFFFDAD4);  // Fundo emergência
  
  // 🌟 Glass Effect - Efeitos de vidro/blur
  /// 🌟 Background de vidro claro - Efeito glassmorphism
  /// 🎯 Usado em: Modais com efeito de vidro, overlays elegantes
  /// 🎨 Design: Tendência moderna de interfaces
  static const Color glassBackground = Color(0x80FFFFFF);
  
  /// 🌟 Background de vidro escuro - Efeito glassmorphism escuro
  /// 🎯 Usado em: Modais escuros com efeito de vidro
  /// 🌙 Dark Mode: Versão escura do efeito glass
  static const Color glassBackgroundDark = Color(0x80000000);
  
  // 🔧 CORREÇÃO: Definir cores faltantes com opacidade
  /// 🤍 Branco com 70% de opacidade - Overlays e backgrounds sutis
  /// 🎯 Usado em: Overlays sutis, estados hover suaves
  /// 💡 Tip: Mantém legibilidade com transparência
  static const Color white70 = Color(0xB3FFFFFF); // 70% opacidade do branco
  
  /// 🤍 Branco com 54% de opacidade - Elementos semitransparentes
  /// 🎯 Usado em: Elementos que precisam ser visíveis mas discretos
  static const Color white54 = Color(0x8AFFFFFF); // 54% opacidade do branco

  // ========== 🌅 GRADIENTS (GRADIENTES) ==========
  // Gradientes padronizados para efeitos visuais elegantes
  
  /// 🌅 Gradiente primário - Laranja principal da marca
  /// 🎯 Usado em: Botões principais, headers, elementos de destaque
  /// 🎨 Design: Cria profundidade e modernidade visual
  /// 🐛 Debug: Deve aparecer como transição suave laranja->laranja claro
  static const LinearGradient gradientPrimary = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFF8A65)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// 🌅 Gradiente secundário - Azul complementar
  /// 🎯 Usado em: Elementos secundários, cards especiais
  /// 💡 Tip: Use para diferenciar elementos secundários importantes
  static const LinearGradient gradientSecondary = LinearGradient(
    colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// 🌅 Gradiente de sucesso - Verde positivo
  /// 🎯 Usado em: Confirmações, status positivos, elementos de sucesso
  /// ✅ UX: Reforça feedback positivo com elegância
  static const LinearGradient gradientSuccess = LinearGradient(
    colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// 🌅 Gradiente de emergência - Vermelho de alerta
  /// 🎯 Usado em: Alertas críticos, botões de emergência
  /// 🚨 UX: Chama atenção para situações críticas
  static const LinearGradient gradientEmergency = LinearGradient(
    colors: [Color(0xFFE53935), Color(0xFFD32F2F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ========== 🏷️ LEGACY ALIASES (ALIASES LEGADOS) ==========
  // Aliases para compatibilidade com código existente
  // 🔄 Estes devem ser gradualmente substituídos pelos tokens principais
  
  // 🧡 Cores principais - Compatibilidade com nomes em português
  /// 🧡 Laranja principal (LEGADO - use 'brand')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.brand
  static const Color laranja = Color(0xFFFF6B35);
  
  /// 🟠 Laranja claro (LEGADO - use 'brandLight')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.brandLight
  static const Color laranjaClaro = Color(0xFFFF8A65);
  
  /// 🔶 Laranja escuro (LEGADO - use 'brandDark')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.brandDark
  static const Color laranjaEscuro = Color(0xFFE64A19);
  
  /// 🧡 Laranja transparente (LEGADO - use 'brandOrangeTransparent')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.brandOrangeTransparent
  static const Color laranjaTransparente = Color(0x80FF6B35);
  
  /// 🔵 Azul principal (LEGADO - use 'secondary')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.secondary
  static const Color azul = Color(0xFF1976D2);
  
  /// 🔷 Azul claro (LEGADO - use 'secondaryLight')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.secondaryLight
  static const Color azulClaro = Color(0xFF42A5F5);
  
  /// 🔹 Azul escuro (LEGADO - use 'secondaryDark')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.secondaryDark
  static const Color azulEscuro = Color(0xFF0D47A1);
  
  /// ⚪ Branco (LEGADO - use 'white')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.white
  static const Color branco = Color(0xFFFFFFFF);
  
  /// ⚫ Preto (LEGADO - use 'black')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.black
  static const Color preto = Color(0xFF000000);
  
  /// ⚫ Cinza principal (LEGADO - use 'gray500')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.gray500
  static const Color cinza = Color(0xFF9E9E9E);
  
  /// 🤍 Cinza claro (LEGADO - use 'gray100')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.gray100
  static const Color cinzaClaro = Color(0xFFF5F5F5);
  
  /// ⚫ Cinza 700 (LEGADO - use 'gray700')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.gray700
  static const Color cinza700 = Color(0xFF616161);
  
  /// ⚫ Cinza 600 (LEGADO - use 'gray600')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.gray600
  static const Color cinza600 = Color(0xFF757575);
  
  /// 🟡 Creme (LEGADO - use 'backgroundCream')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.backgroundCream
  static const Color creme = Color(0xFFFFFBF0);
  
  /// ⚫ Preto transparente (LEGADO - use 'grayTransparent')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.grayTransparent
  static const Color pretoTransparente = Color(0x80000000);
  
  // 🎯 Cores semânticas - Compatibilidade com nomes em português
  /// ✅ Sucesso (LEGADO - use 'success')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.success
  static const Color sucesso = Color(0xFF28A745);
  
  /// ❌ Erro (LEGADO - use 'error')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.error
  static const Color erro = Color(0xFFDC3545);
  
  /// ⚠️ Aviso (LEGADO - use 'warning')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.warning
  static const Color aviso = Color(0xFFFFC107);
  
  /// 🚨 Emergência (LEGADO - use 'errorEmergency')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.errorEmergency
  static const Color emergencia = Color(0xFFD32F2F);
  
  /// 🚨 Emergência claro (LEGADO - use 'emergencyLight')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.emergencyLight
  static const Color emergenciaClaro = Color(0xFFFFDAD4);

  // ========== 🌊 ELEVATION SHADOWS (SOMBRAS DE ELEVAÇÃO) ==========
  // Sombras padronizadas Material 3 - Para criar sensação de profundidade
  
  /// 🌊 Elevação baixa - Sombra sutil para elementos pouco elevados
  /// 🎯 Usado em: Cards simples, botões flat
  /// 💡 Tip: Use para elementos que precisam se destacar sutilmente
  /// 🐛 Debug: Sombra quase imperceptível mas presente
  static List<BoxShadow> get elevationLow => [
    BoxShadow(
      color: black.withOpacity(0.08), // 8% de opacidade para suavidade
      blurRadius: 4, // Blur suave
      offset: const Offset(0, 2), // Deslocamento sutil para baixo
    ),
  ];

  /// 🌊 Elevação média - Sombra visível para elementos importantes
  /// 🎯 Usado em: Cards principais, modais, elementos interativos
  /// 💡 Tip: Padrão para a maioria dos elementos elevados
  /// 🐛 Debug: Sombra claramente visível mas não exagerada
  static List<BoxShadow> get elevationMedium => [
    BoxShadow(
      color: black.withOpacity(0.12), // 12% para sombra principal
      blurRadius: 8, // Blur médio para suavidade
      offset: const Offset(0, 4), // Deslocamento para baixo
    ),
    BoxShadow(
      color: black.withOpacity(0.04), // 4% para sombra adicional
      blurRadius: 4, // Blur mínimo
      offset: const Offset(0, 2), // Deslocamento menor
    ),
  ];

  /// 🌊 Elevação alta - Sombra proeminente para elementos importantes
  /// 🎯 Usado em: Modais importantes, FAB, elementos de destaque máximo
  /// 💡 Tip: Use com parcimônia para manter hierarquia visual
  /// 🐛 Debug: Sombra bem visível e impactante
  static List<BoxShadow> get elevationHigh => [
    BoxShadow(
      color: black.withOpacity(0.16), // 16% para sombra mais forte
      blurRadius: 16, // Blur alto para suavidade
      offset: const Offset(0, 8), // Deslocamento maior
    ),
    BoxShadow(
      color: black.withOpacity(0.08), // 8% para sombra de apoio
      blurRadius: 8, // Blur médio
      offset: const Offset(0, 4), // Deslocamento médio
    ),
  ];
  
  // 🌊 Sombras legadas - Compatibilidade com código existente
  /// 🌊 Sombra padrão (LEGADO - use 'elevationLow')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.elevationLow
  /// 🎯 Usado em: Elementos que precisam de sombra básica
  static BoxShadow get shadowDefault => BoxShadow(
    color: black.withOpacity(0.1), // 10% de opacidade
    blurRadius: 10, // Blur médio
    offset: const Offset(0, 2), // Deslocamento para baixo
  );
  
  /// 🌊 Sombra elevada (LEGADO - use 'elevationHigh')
  /// 🔄 MIGRAÇÃO: Substitua por VelloTokens.elevationHigh
  /// 🎯 Usado em: Elementos que precisam de destaque maior
  static BoxShadow get shadowElevated => BoxShadow(
    color: black.withOpacity(0.15), // 15% de opacidade
    blurRadius: 20, // Blur alto
    offset: const Offset(0, 4), // Deslocamento médio
  );

  // 🔧 CORREÇÃO: Adicionar aliases faltantes para compatibilidade
  /// 🌊 Sombra padrão em português (LEGADO)
  /// 🔄 MIGRAÇÃO: Use shadowDefault ou elevationLow
  static BoxShadow get sombraPadrao => shadowDefault;
  
  /// 🌅 Gradiente primário em português (LEGADO)
  /// 🔄 MIGRAÇÃO: Use gradientPrimary
  static LinearGradient get gradientePrimario => gradientPrimary;

  // ========== 🔄 BORDER RADIUS (RAIOS DE BORDA) ==========
  // Raios padronizados para consistência visual
  
  /// 🔄 Raio extra pequeno - Para elementos muito pequenos
  /// 🎯 Usado em: Chips pequenos, badges, elementos mínimos
  /// 💡 Tip: Mantém suavidade em elementos pequenos
  static const BorderRadius radiusXS = BorderRadius.all(Radius.circular(4));
  
  /// 🔄 Raio pequeno - Para elementos compactos
  /// 🎯 Usado em: Botões pequenos, chips, elementos secundários
  static const BorderRadius radiusSmall = BorderRadius.all(Radius.circular(8));
  
  /// 🔄 Raio médio - Padrão para a maioria dos elementos
  /// 🎯 Usado em: Botões padrão, inputs, cards simples
  /// 💡 Tip: Raio mais usado na aplicação
  static const BorderRadius radiusMedium = BorderRadius.all(Radius.circular(12));
  
  /// 🔄 Raio grande - Para elementos importantes
  /// 🎯 Usado em: Cards principais, containers importantes
  static const BorderRadius radiusLarge = BorderRadius.all(Radius.circular(16));
  
  /// 🔄 Raio extra grande - Para elementos de destaque
  /// 🎯 Usado em: Modais, bottom sheets, elementos especiais
  static const BorderRadius radiusXLarge = BorderRadius.all(Radius.circular(24));
  
  /// 🔄 Raio extra extra grande - Para elementos muito especiais
  /// 🎯 Usado em: Elementos com design diferenciado
  static const BorderRadius radiusXXLarge = BorderRadius.all(Radius.circular(32));

  // ========== 📏 SPACING (ESPAÇAMENTOS) ==========
  // Sistema de espaçamento baseado em múltiplos de 8 (8pt grid)
  
  /// 📏 Espaçamento extra pequeno - 4px
  /// 🎯 Usado em: Paddings mínimos, espaços entre ícones e texto
  static const double spaceXS = 4;
  
  /// 📏 Espaçamento pequeno - 8px (base do grid)
  /// 🎯 Usado em: Paddings pequenos, espaços internos de elementos
  static const double spaceS = 8;
  
  /// 📏 Espaçamento médio - 16px (padrão)
  /// 🎯 Usado em: Margins padrão, paddings de cards, espaços entre elementos
  /// 💡 Tip: Espaçamento mais usado na aplicação
  static const double spaceM = 16;
  
  /// 📏 Espaçamento grande - 24px
  /// 🎯 Usado em: Margins de seções, espaços entre grupos de elementos
  static const double spaceL = 24;
  
  /// 📏 Espaçamento extra grande - 32px
  /// 🎯 Usado em: Margins de tela, espaços entre seções principais
  static const double spaceXL = 32;
  
  /// 📏 Espaçamento extra extra grande - 48px
  /// 🎯 Usado em: Espaços de separação importantes, margins de layout
  static const double spaceXXL = 48;
  
  /// 📏 Espaçamento máximo - 64px
  /// 🎯 Usado em: Separações máximas, espaços de destaque
  static const double spaceXXXL = 64;

  // 👆 Touch Targets - Áreas mínimas de toque para acessibilidade
  /// 👆 Área mínima de toque iOS - 44px
  /// 🎯 Usado em: Botões, elementos interativos no iOS
  /// 📱 Acessibilidade: Padrão Apple Human Interface Guidelines
  static const double minTouchTarget = 44;
  
  /// 👆 Área mínima de toque Android - 48px
  /// 🎯 Usado em: Botões, elementos interativos no Android
  /// 📱 Acessibilidade: Padrão Material Design Guidelines
  static const double minTouchTargetAndroid = 48;

  // ========== ⏱️ ANIMATION DURATIONS (DURAÇÕES DE ANIMAÇÃO) ==========
  // Durações padronizadas para animações consistentes
  
  /// ⚡ Animação rápida - 150ms
  /// 🎯 Usado em: Hovers, micro-interações, feedback imediato
  /// 💡 Tip: Para interações que precisam de resposta instantânea
  static const Duration animationFast = Duration(milliseconds: 150);
  
  /// ⏱️ Animação média - 250ms (padrão)
  /// 🎯 Usado em: Transições de tela, animações de elementos
  /// 💡 Tip: Duração mais usada para a maioria das animações
  static const Duration animationMedium = Duration(milliseconds: 250);
  
  /// ⏳ Animação lenta - 350ms
  /// 🎯 Usado em: Animações complexas, transições importantes
  static const Duration animationSlow = Duration(milliseconds: 350);
  
  /// ⏳ Animação extra lenta - 500ms
  /// 🎯 Usado em: Animações especiais, efeitos dramáticos
  /// ⚠️ Cuidado: Use com parcimônia para não prejudicar UX
  static const Duration animationXSlow = Duration(milliseconds: 500);

  // ========== 🔧 UTILITY METHODS (MÉTODOS UTILITÁRIOS) ==========
  // Métodos auxiliares para facilitar o uso dos tokens
  
  /// 🎨 Obtém cor por nome (compatibilidade com código legado)
  /// 📝 Parâmetro: colorName - Nome da cor em string
  /// 🔄 Retorna: Color correspondente ou brand como fallback
  /// 🐛 Debug: Use para verificar mapeamento de cores legadas
  /// 💡 Tip: Útil durante migração de código antigo
  static Color getColorByName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'azul':
        return azul; // 🔵 Azul principal
      case 'laranja':
        return laranja; // 🧡 Laranja principal
      case 'cinza_claro':
        return cinzaClaro; // 🤍 Cinza claro
      case 'sucesso':
        return sucesso; // ✅ Verde de sucesso
      case 'erro':
        return erro; // ❌ Vermelho de erro
      case 'aviso':
        return aviso; // ⚠️ Amarelo de aviso
      case 'info':
        return info; // ℹ️ Azul informativo
      case 'emergencia':
        return emergencia; // 🚨 Vermelho de emergência
      default:
        return brand; // 🧡 Fallback para cor principal da marca
    }
  }
  
  /// 🎨 Aplica opacidade à cor de forma consistente
  /// 📝 Parâmetros: color - Cor base, opacity - Opacidade (0.0 a 1.0)
  /// 🔄 Retorna: Cor com opacidade aplicada
  /// 💡 Tip: Use para criar variações transparentes consistentes
  /// 🐛 Debug: Útil para testar diferentes níveis de transparência
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  // ========== ⚠️ DEPRECATED - TO BE REMOVED (DEPRECIADOS - SERÃO REMOVIDOS) ==========
  // 🔄 Manter apenas por compatibilidade durante transição
  // ❌ Não use em código novo - será removido em versões futuras
  
  /// 🏠 Surface primária (DEPRECIADO - use 'surface')
  /// ⚠️ Será removido - migre para VelloTokens.surface
  @deprecated
  static const Color surfacePrimary = surface;
  
  /// 🏠 Surface secundária (DEPRECIADO - use 'surfaceVariant')
  /// ⚠️ Será removido - migre para VelloTokens.surfaceVariant
  @deprecated  
  static const Color surfaceSecondary = surfaceVariant;
  
  /// 🏠 Background de surface (DEPRECIADO - use 'backgroundSecondary')
  /// ⚠️ Será removido - migre para VelloTokens.backgroundSecondary
  @deprecated
  static const Color surfaceBackground = backgroundSecondary;
  
  /// 🟢 Cor verde (DEPRECIADO - use 'success')
  /// ⚠️ Será removido - migre para VelloTokens.success
  @deprecated
  static const Color colorGreen = success;
  
  /// 🟠 Cor laranja (DEPRECIADO - use 'warning')
  /// ⚠️ Será removido - migre para VelloTokens.warning
  @deprecated
  static const Color colorOrange = warning;
  
  /// 🔴 Cor vermelha (DEPRECIADO - use 'danger')
  /// ⚠️ Será removido - migre para VelloTokens.danger
  @deprecated
  static const Color colorRed = danger;
  
  /// 🟢 Verde 500 (DEPRECIADO - use 'success')
  /// ⚠️ Será removido - migre para VelloTokens.success
  @deprecated
  static const Color green500 = success;
  
  /// 🔴 Vermelho 500 (DEPRECIADO - use 'danger')
  /// ⚠️ Será removido - migre para VelloTokens.danger
  @deprecated
  static const Color red500 = danger;
}