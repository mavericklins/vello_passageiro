import 'package:flutter/material.dart';
import 'vello_tokens.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🎨 Tema principal do Vello Passageiro
/// ✨ Implementa Material Design 3 com identidade visual premium
/// 📱 Centraliza toda configuração de tema da aplicação
class VelloTheme {

  // ========== 🌞 TEMA PRINCIPAL (LIGHT) ==========

  /// 🌟 Getter para o tema claro
  /// ✅ Configura Material Design 3 com cores e estilos premium
  /// 🎯 Usado como tema principal da aplicação
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // 🎨 Color Scheme Premium - Esquema de cores principal
      colorScheme: const ColorScheme.light(
        brightness: Brightness.light,
        primary: VelloTokensPremium.brandPrimary,
        onPrimary: VelloTokensPremium.white,
        primaryContainer: VelloTokensPremium.brandPrimaryLight,
        onPrimaryContainer: VelloTokensPremium.brandPrimaryDark,
        secondary: VelloTokensPremium.info,
        onSecondary: VelloTokensPremium.white,
        secondaryContainer: VelloTokensPremium.infoLight,
        onSecondaryContainer: VelloTokensPremium.infoDark,
        tertiary: VelloTokensPremium.warning,
        surface: VelloTokensPremium.gray50,
        onSurface: VelloTokensPremium.textPrimary,
        surfaceVariant: VelloTokensPremium.gray100,
        onSurfaceVariant: VelloTokensPremium.textSecondary,
        background: VelloTokensPremium.white,
        onBackground: VelloTokensPremium.textPrimary,
        error: VelloTokensPremium.danger,
        onError: VelloTokensPremium.white,
        errorContainer: VelloTokensPremium.dangerLight,
        onErrorContainer: VelloTokensPremium.dangerDark,
        outline: VelloTokensPremium.gray300,
        shadow: VelloTokensPremium.textPrimary,
        scrim: VelloTokensPremium.black54,
      ),

      // 📦 Scaffold - Cor de fundo principal das telas
      scaffoldBackgroundColor: VelloTokensPremium.white,

      // 📝 Typography Premium - Estilos de texto personalizados
      textTheme: _buildPremiumTextTheme(),

      // 📱 AppBar Theme - Configuração da barra superior
      appBarTheme: _buildPremiumAppBarTheme(),

      // 🔘 Button Themes - Configurações dos botões
      elevatedButtonTheme: _buildPremiumElevatedButtonTheme(),
      filledButtonTheme: _buildPremiumFilledButtonTheme(),
      textButtonTheme: _buildPremiumTextButtonTheme(),
      outlinedButtonTheme: _buildPremiumOutlinedButtonTheme(),

      // 🃏 Card Theme Premium - Configuração dos cards
      cardTheme: _buildPremiumCardTheme(),

      // ⌨️ Input Theme Premium - Configuração dos campos de entrada
      inputDecorationTheme: _buildPremiumInputTheme(),

      // 🔲 Bottom Navigation Premium - Navegação inferior
      bottomNavigationBarTheme: _buildPremiumBottomNavTheme(),

      // 🧭 Navigation Bar (Material 3) - Nova navegação Material 3
      navigationBarTheme: _buildPremiumNavigationBarTheme(),

      // 💬 Dialog Theme Premium - Configuração dos diálogos
      dialogTheme: _buildPremiumDialogTheme(),

      // 📋 Bottom Sheet Theme Premium - Configuração dos bottom sheets
      bottomSheetTheme: _buildPremiumBottomSheetTheme(),

      // 📑 Tab Bar Theme Premium - Configuração das abas
      tabBarTheme: _buildPremiumTabBarTheme(),

      // 🏷️ Chip Theme Premium - Configuração dos chips
      chipTheme: _buildPremiumChipTheme(),

      // ⏳ Progress Indicator Theme - Indicadores de progresso
      progressIndicatorTheme: _buildPremiumProgressIndicatorTheme(),

      // ➕ Floating Action Button Premium - Botão de ação flutuante
      floatingActionButtonTheme: _buildPremiumFabTheme(),

      // 🔄 Switch Theme Premium - Configuração dos switches
      switchTheme: _buildPremiumSwitchTheme(),

      // ☑️ Checkbox Theme Premium - Configuração dos checkboxes
      checkboxTheme: _buildPremiumCheckboxTheme(),

      // ⚪ Radio Theme Premium - Configuração dos radio buttons
      radioTheme: _buildPremiumRadioTheme(),

      // 📢 SnackBar Theme Premium - Configuração das notificações
      snackBarTheme: _buildPremiumSnackBarTheme(),

      // ➖ Divider Theme - Configuração dos divisores
      dividerTheme: const DividerThemeData(
        color: VelloTokensPremium.gray200,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ========== 🌙 TEMA DARK PREMIUM ==========

  /// 🌚 Getter para o tema escuro
  /// ✨ Material Design 3 otimizado para modo escuro
  /// 👁️ Reduz fadiga visual em ambientes com pouca luz
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,

      // 🎨 Color Scheme Dark Premium - Esquema de cores para modo escuro
      colorScheme: const ColorScheme.dark(
        brightness: Brightness.dark,
        primary: VelloTokensPremium.brandPrimaryLight,
        onPrimary: VelloTokensPremium.darkSurface,
        primaryContainer: VelloTokensPremium.brandPrimary,
        onPrimaryContainer: VelloTokensPremium.white,
        secondary: VelloTokensPremium.infoLight,
        onSecondary: VelloTokensPremium.darkSurface,
        secondaryContainer: VelloTokensPremium.info,
        onSecondaryContainer: VelloTokensPremium.white,
        tertiary: VelloTokensPremium.warningLight,
        surface: VelloTokensPremium.darkSurfaceVariant,
        onSurface: VelloTokensPremium.darkOnSurface,
        surfaceVariant: VelloTokensPremium.textPrimary,
        onSurfaceVariant: VelloTokensPremium.darkOnSurfaceVariant,
        background: VelloTokensPremium.darkSurface,
        onBackground: VelloTokensPremium.darkOnSurface,
        error: VelloTokensPremium.dangerLight,
        onError: VelloTokensPremium.darkSurface,
        errorContainer: VelloTokensPremium.danger,
        onErrorContainer: VelloTokensPremium.white,
        outline: VelloTokensPremium.textSecondary,
        shadow: VelloTokensPremium.black87,
        scrim: VelloTokensPremium.black87,
      ),

      // 📦 Scaffold Dark - Fundo escuro para as telas
      scaffoldBackgroundColor: VelloTokensPremium.darkSurface,

      // 📝 Typography Premium Dark - Textos otimizados para modo escuro
      textTheme: _buildPremiumTextTheme(isDark: true),

      // 🔧 Components Dark (usando mesmo padrão, cores ajustadas automaticamente pelo ColorScheme)
      appBarTheme: _buildPremiumAppBarTheme(),
      elevatedButtonTheme: _buildPremiumElevatedButtonTheme(),
      filledButtonTheme: _buildPremiumFilledButtonTheme(),
      textButtonTheme: _buildPremiumTextButtonTheme(),
      outlinedButtonTheme: _buildPremiumOutlinedButtonTheme(),
      cardTheme: _buildPremiumCardTheme(),
      inputDecorationTheme: _buildPremiumInputTheme(),
      bottomNavigationBarTheme: _buildPremiumBottomNavTheme(),
      navigationBarTheme: _buildPremiumNavigationBarTheme(),
      dialogTheme: _buildPremiumDialogTheme(),
      bottomSheetTheme: _buildPremiumBottomSheetTheme(),
      tabBarTheme: _buildPremiumTabBarTheme(),
      chipTheme: _buildPremiumChipTheme(),
      progressIndicatorTheme: _buildPremiumProgressIndicatorTheme(),
      floatingActionButtonTheme: _buildPremiumFabTheme(),
      switchTheme: _buildPremiumSwitchTheme(),
      checkboxTheme: _buildPremiumCheckboxTheme(),
      radioTheme: _buildPremiumRadioTheme(),
      snackBarTheme: _buildPremiumSnackBarTheme(),

      // ➖ Divisores para tema escuro
      dividerTheme: const DividerThemeData(
        color: VelloTokensPremium.textSecondary,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ========== 📝 TEXT THEME PREMIUM ==========

  /// 🔤 Constrói o tema de texto premium
  /// 📐 Define hierarquia tipográfica Material Design 3
  /// 🎨 Ajusta cores automaticamente para modo claro/escuro
  /// @param isDark - Se deve usar cores para tema escuro
  static TextTheme _buildPremiumTextTheme({bool isDark = false}) {
    // 🎯 Define cores do texto baseado no tema
    final Color textColor = isDark ? VelloTokensPremium.darkOnSurface : VelloTokensPremium.textPrimary;
    final Color textColorVariant = isDark ? VelloTokensPremium.darkOnSurfaceVariant : VelloTokensPremium.textSecondary;

    return TextTheme(
      // 🔍 Display - Textos grandes para títulos principais
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        color: textColor,
        height: 1.12,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: textColor,
        height: 1.16,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: textColor,
        height: 1.22,
      ),

      // 📰 Headlines - Títulos de seções
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.29,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.33,
      ),

      // 🏷️ Titles - Títulos de componentes
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: textColor,
        height: 1.27,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: textColor,
        height: 1.5,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: textColor,
        height: 1.43,
      ),

      // 📄 Body - Texto do corpo principal
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        color: textColor,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: textColor,
        height: 1.43,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: textColorVariant,
        height: 1.33,
      ),

      // 🏷️ Labels - Rótulos e textos de botões
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: textColor,
        height: 1.43,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColor,
        height: 1.33,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColorVariant,
        height: 1.45,
      ),
    );
  }

  // ========== 🔧 COMPONENT THEMES PREMIUM ==========

  /// 📱 Tema da AppBar premium
  /// ✨ Configuração elegante da barra superior
  static AppBarTheme _buildPremiumAppBarTheme() {
    return AppBarTheme(
      elevation: 0, // 🌊 Sem sombra por padrão
      scrolledUnderElevation: 2, // 📜 Sombra quando há scroll
      surfaceTintColor: Colors.transparent, // 🎨 Sem tint automático
      centerTitle: true, // 🎯 Título centralizado
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      iconTheme: const IconThemeData(size: 24), // 🔲 Ícones padronizados
    );
  }

  /// 🔘 Tema do ElevatedButton premium
  /// ✨ Botões elevados com sombra e estados interativos
  static ElevatedButtonThemeData _buildPremiumElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 2, // 🌊 Elevação padrão
        shape: const RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusLarge),
        padding: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceL, vertical: VelloTokensPremium.spaceM),
        minimumSize: const Size(64, VelloTokensPremium.minTouchTarget), // 👆 Área mínima de toque
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ).copyWith(
        // 🎭 Estados interativos da elevação
        elevation: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.pressed)) return 1; // ⬇️ Pressed
          if (states.contains(MaterialState.hovered)) return 4; // 🖱️ Hover
          if (states.contains(MaterialState.disabled)) return 0; // 🚫 Disabled
          return 2; // 🌊 Default
        }),
      ),
    );
  }

  /// 🔲 Tema do FilledButton premium
  /// ✨ Botões preenchidos com aparência sólida
  static FilledButtonThemeData _buildPremiumFilledButtonTheme() {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusMedium),
        padding: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceL, vertical: VelloTokensPremium.spaceM),
        minimumSize: const Size(64, 48), // 👆 Área mínima de toque
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  /// 📝 Tema do TextButton premium
  /// ✨ Botões de texto limpos e minimalistas
  static TextButtonThemeData _buildPremiumTextButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusMedium),
        padding: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceM, vertical: VelloTokensPremium.spaceS),
        minimumSize: const Size(64, 40), // 👆 Área mínima de toque
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  /// 🔲⬜ Tema do OutlinedButton premium
  /// ✨ Botões com contorno elegante
  static OutlinedButtonThemeData _buildPremiumOutlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusMedium),
        padding: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceL, vertical: VelloTokensPremium.spaceM),
        minimumSize: const Size(64, 48), // 👆 Área mínima de toque
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ).copyWith(
        // 🎨 Estados da borda
        side: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return const BorderSide(color: VelloTokensPremium.gray300, width: 1); // 🚫 Disabled
          }
          return const BorderSide(width: 1); // ✅ Ativo
        }),
      ),
    );
  }

  /// 🃏 Tema do Card premium
  /// ✨ Cards com elevação e bordas arredondadas
  static CardThemeData _buildPremiumCardTheme() {
    return const CardThemeData(
      elevation: 2, // 🌊 Elevação suave
      surfaceTintColor: Colors.transparent, // 🎨 Sem tint automático
      shape: RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusLarge),
      margin: EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceM, vertical: VelloTokensPremium.spaceS),
    );
  }

  /// ⌨️ Tema de Input premium
  /// ✨ Campos de entrada com foco visual claro
  static InputDecorationTheme _buildPremiumInputTheme() {
    return InputDecorationTheme(
      filled: true, // 🎨 Preenchimento de fundo
      border: const OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusLarge,
        borderSide: BorderSide.none, // 🚫 Sem borda por padrão
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusLarge,
        borderSide: BorderSide(color: VelloTokensPremium.gray300, width: 1), // ⚪ Borda neutra
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusLarge,
        borderSide: BorderSide(color: VelloTokensPremium.brandPrimary, width: 2), // 🎯 Destaque no foco
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusLarge,
        borderSide: BorderSide(color: VelloTokensPremium.danger, width: 1), // ❌ Erro
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusLarge,
        borderSide: BorderSide(color: VelloTokensPremium.danger, width: 2), // ❌ Erro com foco
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: VelloTokensPremium.spaceM),
      hintStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      labelStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// 📱 Tema do BottomNavigationBar premium
  /// ✨ Navegação inferior com ícones fixos
  static BottomNavigationBarThemeData _buildPremiumBottomNavTheme() {
    return const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed, // 🔒 Posições fixas
      elevation: 8, // 🌊 Elevação para destaque
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
    );
  }

  /// 🧭 Tema do NavigationBar premium (Material 3)
  /// ✨ Nova navegação com indicadores modernos
  static NavigationBarThemeData _buildPremiumNavigationBarTheme() {
    return NavigationBarThemeData(
      surfaceTintColor: Colors.transparent, // 🎨 Sem tint automático
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w500); // ✅ Selecionado
        }
        return const TextStyle(fontSize: 12, fontWeight: FontWeight.w400); // ⚪ Não selecionado
      }),
      iconTheme: MaterialStateProperty.resolveWith((states) {
        return const IconThemeData(size: 24); // 🔲 Ícones padronizados
      }),
    );
  }

  /// 💬 Tema do Dialog premium
  /// ✨ Diálogos com bordas arredondadas e elevação
  static DialogThemeData _buildPremiumDialogTheme() {
    return const DialogThemeData(
      surfaceTintColor: Colors.transparent, // 🎨 Sem tint automático
      elevation: 8, // 🌊 Elevação para destaque
      shape: RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusXLarge),
      insetPadding: EdgeInsets.all(VelloTokensPremium.spaceL),
    );
  }

  /// 📋 Tema do BottomSheet premium
  /// ✨ Bottom sheets com cantos arredondados superiores
  static BottomSheetThemeData _buildPremiumBottomSheetTheme() {
    return const BottomSheetThemeData(
      surfaceTintColor: Colors.transparent, // 🎨 Sem tint automático
      elevation: 8, // 🌊 Elevação para destaque
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)), // 🔺 Cantos superiores arredondados
      ),
    );
  }

  /// 📑 Tema do TabBar premium
  /// ✨ Abas com indicadores elegantes
  static TabBarThemeData _buildPremiumTabBarTheme() {
    return const TabBarThemeData(
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500), // ✅ Aba ativa
      unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400), // ⚪ Aba inativa
      indicatorSize: TabBarIndicatorSize.label, // 📏 Indicador do tamanho do texto
    );
  }

  /// 🏷️ Tema do Chip premium
  /// ✨ Chips compactos com bordas arredondadas
  static ChipThemeData _buildPremiumChipTheme() {
    return ChipThemeData(
      padding: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceM, vertical: VelloTokensPremium.spaceS),
      shape: const RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusSmall),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), // 🏷️ Texto principal
      secondaryLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400), // 🏷️ Texto secundário
    );
  }

  /// ⏳ Tema do ProgressIndicator premium
  /// ✨ Indicadores de progresso com fundo suave
  static ProgressIndicatorThemeData _buildPremiumProgressIndicatorTheme() {
    return const ProgressIndicatorThemeData(
      refreshBackgroundColor: VelloTokensPremium.gray100, // 🔄 Fundo do refresh
    );
  }

  /// ➕ Tema do FloatingActionButton premium
  /// ✨ Botão de ação principal com elevação
  static FloatingActionButtonThemeData _buildPremiumFabTheme() {
    return const FloatingActionButtonThemeData(
      elevation: 6, // 🌊 Elevação destacada
      shape: CircleBorder(), // ⚪ Formato circular
    );
  }

  /// 🔄 Tema do Switch premium
  /// ✨ Switches com ícone de confirmação
  static SwitchThemeData _buildPremiumSwitchTheme() {
    return SwitchThemeData(
      thumbIcon: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Icon(Icons.check, size: 16); // ✅ Ícone quando ativo
        }
        return null; // ⚪ Sem ícone quando inativo
      }),
    );
  }

  /// ☑️ Tema do Checkbox premium
  /// ✨ Checkboxes com bordas arredondadas
  static CheckboxThemeData _buildPremiumCheckboxTheme() {
    return CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))), // 🔲 Cantos arredondados
      side: MaterialStateBorderSide.resolveWith((states) {
        if (states.contains(MaterialState.disabled)) {
          return const BorderSide(color: VelloTokensPremium.gray300, width: 2); // 🚫 Disabled
        }
        return const BorderSide(width: 2); // ✅ Ativo
      }),
    );
  }

  /// ⚪ Tema do Radio premium
  /// ✨ Radio buttons com área de toque otimizada
  static RadioThemeData _buildPremiumRadioTheme() {
    return RadioThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // 👆 Área de toque compacta
    );
  }

  /// 📢 Tema do SnackBar premium
  /// ✨ Notificações flutuantes com bordas arredondadas
  static SnackBarThemeData _buildPremiumSnackBarTheme() {
    return const SnackBarThemeData(
      behavior: SnackBarBehavior.floating, // 🌊 Comportamento flutuante
      shape: RoundedRectangleBorder(borderRadius: VelloTokensPremium.radiusMedium),
      insetPadding: EdgeInsets.all(VelloTokensPremium.spaceM),
    );
  }
}