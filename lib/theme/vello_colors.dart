// ============================================================================
// 📝 ETAPA 5: UNIFICAÇÃO DE DESIGN TOKENS
// ============================================================================
// 
// ⚠️  ARQUIVO DEPRECIADO - USE VelloTokens EM VEZ DE VelloColors
// 
// 🔄 Este arquivo foi COMPLETAMENTE SUBSTITUÍDO por vello_tokens.dart
// 
// 🚀 MIGRAÇÃO OBRIGATÓRIA:
// ❌ Substitua: import 'vello_colors.dart'  
// ✅ Por:       import 'vello_tokens.dart'
// 
// 🔧 E troque VelloColors por VelloTokens em todo o código
// ============================================================================

import 'package:flutter/material.dart';
import 'vello_tokens.dart';

/// 📦 Classe de compatibilidade temporária  
/// 🔗 Forwards para VelloTokens para evitar quebras durante a migração
/// ⚠️ Será removida em versões futuras - migre para VelloTokens
@deprecated
class VelloColors {
  // 🎨 Core brand → VelloTokens
  /// 🧡 Cor primária da marca (DEPRECIADO - use VelloTokens.brandPrimary)
  @deprecated
  static const Color primary = VelloTokensPremium.brandPrimary;
  /// 🧡 Cor primária clara (DEPRECIADO - use VelloTokens.brandPrimaryLight)
  @deprecated
  static const Color primaryLight = VelloTokensPremium.brandPrimaryLight;
  /// 🧡 Cor primária escura (DEPRECIADO - use VelloTokens.brandPrimaryDark)
  @deprecated
  static const Color primaryDark = VelloTokensPremium.brandPrimaryDark;
  /// ⚪ Cor sobre primária (DEPRECIADO - use VelloTokens.white)
  @deprecated
  static const Color onPrimary = VelloTokensPremium.white;

  /// 🔵 Cor secundária (DEPRECIADO - use VelloTokens.brandSecondary)
  @deprecated
  static const Color secondary = VelloTokensPremium.brandSecondary;
  /// 🔵 Cor secundária clara (DEPRECIADO - use VelloTokens.brandSecondaryLight)
  @deprecated
  static const Color secondaryLight = VelloTokensPremium.brandSecondaryLight;
  /// 🔵 Cor secundária escura (DEPRECIADO - use VelloTokens.brandSecondaryDark)
  @deprecated
  static const Color secondaryDark = VelloTokensPremium.brandSecondaryDark;
  /// ⚪ Cor sobre secundária (DEPRECIADO - use VelloTokens.white)
  @deprecated
  static const Color onSecondary = VelloTokensPremium.white;

  // 🏠 Surfaces & background → VelloTokens
  /// 🏠 Cor de fundo (DEPRECIADO - use VelloTokens.background)
  @deprecated
  static const Color background = VelloTokensPremium.background;
  /// 📄 Cor de superfície (DEPRECIADO - use VelloTokens.whiteVariant)
  @deprecated
  static const Color surface = VelloTokensPremium.whiteVariant;
  /// ⚫ Cor sobre superfície (DEPRECIADO - use VelloTokens.onSurface)
  @deprecated
  static const Color onSurface = VelloTokensPremium.onSurface;
  /// 📄 Variação de superfície (DEPRECIADO - use VelloTokens.whiteContainerHighest)
  @deprecated
  static const Color surfaceVariant = VelloTokensPremium.whiteContainerHighest;
  /// ⚫ Cor sobre variação de superfície (DEPRECIADO - use VelloTokens.onSurfaceVariant)
  @deprecated
  static const Color onSurfaceVariant = VelloTokensPremium.onSurfaceVariant;
  /// ⚫ Cor sobre fundo (DEPRECIADO - use VelloTokens.onBackground)
  @deprecated
  static const Color onBackground = VelloTokensPremium.onBackground;

  // ❌ Error → VelloTokens
  /// ❌ Cor de erro (DEPRECIADO - use VelloTokens.error)
  @deprecated
  static const Color error = VelloTokensPremium.error;
  /// ⚪ Cor sobre erro (DEPRECIADO - use VelloTokens.white)
  @deprecated
  static const Color onError = VelloTokensPremium.white;
  /// 🔴 Container de erro (DEPRECIADO - use VelloTokens.dangerContainer)
  @deprecated
  static const Color errorContainer = VelloTokensPremium.dangerContainer;
  /// ⚫ Cor sobre container de erro (DEPRECIADO - use VelloTokens.onDangerContainer)
  @deprecated
  static const Color onErrorContainer = VelloTokensPremium.onDangerContainer;

  // 🔧 Misc → VelloTokens
  /// ⭐ Cor de avaliação (DEPRECIADO - use VelloTokens.rating)
  @deprecated
  static const Color rating = VelloTokensPremium.rating;
  /// ➖ Cor do divisor (DEPRECIADO - use VelloTokens.divider)
  @deprecated
  static const Color divider = VelloTokensPremium.divider;
  /// 🌊 Cor de sombra (DEPRECIADO - use VelloTokens.grayShadow)
  @deprecated
  static const Color shadow = VelloTokensPremium.grayShadow;
  /// 🎭 Cor de scrim (DEPRECIADO - use VelloTokens.grayScrim)
  @deprecated
  static const Color scrim = VelloTokensPremium.grayScrim;
  /// 🚫 Cor desabilitada (DEPRECIADO - use VelloTokens.grayDisabled)
  @deprecated
  static const Color disabled = VelloTokensPremium.grayDisabled;
  /// 📦 Container mais alto (DEPRECIADO - use VelloTokens.whiteContainerHighest)
  @deprecated
  static const Color surfaceContainerHighest = VelloTokensPremium.whiteContainerHighest;

  // 🏷️ Aliases legados → VelloTokens  
  /// 🧡 Laranja (DEPRECIADO - use VelloTokens.laranja)
  @deprecated
  static const Color laranja = VelloTokensPremium.laranja;
  /// 🧡 Laranja claro (DEPRECIADO - use VelloTokens.laranjaClaro)
  @deprecated
  static const Color laranjaClaro = VelloTokensPremium.laranjaClaro;
  /// 🧡 Laranja transparente (DEPRECIADO - use VelloTokens.laranjaTransparente)
  @deprecated
  static const Color laranjaTransparente = VelloTokensPremium.laranjaTransparente;
  /// 🟡 Creme (DEPRECIADO - use VelloTokens.creme)
  @deprecated
  static const Color creme = VelloTokensPremium.creme;
  /// ⚪ Branco (DEPRECIADO - use VelloTokens.branco)
  @deprecated
  static const Color branco = VelloTokensPremium.branco;
  /// 🔵 Azul (DEPRECIADO - use VelloTokens.azul)
  @deprecated
  static const Color azul = VelloTokensPremium.azul;
  /// ⚫ Cinza (DEPRECIADO - use VelloTokens.cinza)
  @deprecated
  static const Color cinza = VelloTokensPremium.cinza;
  /// ⚫ Preto transparente (DEPRECIADO - use VelloTokens.pretoTransparente)
  @deprecated
  static const Color pretoTransparente = VelloTokensPremium.pretoTransparente;

  /// 🌅 Gradiente laranja (DEPRECIADO - use VelloTokens.gradientPrimary)
  @deprecated
  static const LinearGradient gradienteLaranja = VelloTokensPremium.gradientPrimary;
  /// ❌ Erro (DEPRECIADO - use VelloTokens.erro)
  @deprecated
  static const Color erro = VelloTokensPremium.erro;
  
  // ✅ Success colors → VelloTokens
  /// ✅ Cor de sucesso (DEPRECIADO - use VelloTokens.successAlt)
  @deprecated
  static const Color success = VelloTokensPremium.successAlt;
  /// ⚪ Cor sobre sucesso (DEPRECIADO - use VelloTokens.white)
  @deprecated
  static const Color onSuccess = VelloTokensPremium.white;
  /// 🟢 Container de sucesso (DEPRECIADO - use VelloTokens.successContainer)
  @deprecated
  static const Color successContainer = VelloTokensPremium.successContainer;
  /// ⚫ Cor sobre container de sucesso (DEPRECIADO - use VelloTokens.onSuccessContainer)
  @deprecated
  static const Color onSuccessContainer = VelloTokensPremium.onSuccessContainer;
  
  // ⚠️ Warning colors → VelloTokens
  /// ⚠️ Cor de aviso (DEPRECIADO - use VelloTokens.warningOrange)
  @deprecated
  static const Color warning = VelloTokensPremium.warningOrange;
  /// ⚪ Cor sobre aviso (DEPRECIADO - use VelloTokens.white)
  @deprecated
  static const Color onWarning = VelloTokensPremium.white;
  /// 🟡 Container de aviso (DEPRECIADO - use VelloTokens.warningContainer)
  @deprecated
  static const Color warningContainer = VelloTokensPremium.warningContainer;
  /// ⚫ Cor sobre container de aviso (DEPRECIADO - use VelloTokens.onWarningContainer)
  @deprecated
  static const Color onWarningContainer = VelloTokensPremium.onWarningContainer;
  
  // 📦 Additional surface colors → VelloTokens
  /// 📦 Container de superfície (DEPRECIADO - use VelloTokens.whiteContainer)
  @deprecated
  static const Color surfaceContainer = VelloTokensPremium.whiteContainer;
  /// 📦 Container baixo (DEPRECIADO - use VelloTokens.whiteContainerLow)
  @deprecated
  static const Color surfaceContainerLow = VelloTokensPremium.whiteContainerLow;
  /// 📦 Container alto (DEPRECIADO - use VelloTokens.whiteContainerHigh)
  @deprecated
  static const Color surfaceContainerHigh = VelloTokensPremium.whiteContainerHigh;
  
  // 🌅 Additional gradients → VelloTokens
  /// 🌅 Gradiente primário (DEPRECIADO - use VelloTokens.gradientPrimary)
  @deprecated
  static const LinearGradient primaryGradient = VelloTokensPremium.gradientPrimary;
  
  /// 🌅 Gradiente secundário (DEPRECIADO - use VelloTokens.gradientSecondary)
  @deprecated
  static const LinearGradient secondaryGradient = VelloTokensPremium.gradientSecondary;
  
  /// 🌅 Gradiente de sucesso (DEPRECIADO - use VelloTokens.gradientSuccess)
  @deprecated
  static const LinearGradient successGradient = VelloTokensPremium.gradientSuccess;
}