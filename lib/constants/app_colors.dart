// ============================================================================
// ETAPA 5: UNIFICAÇÃO DE DESIGN TOKENS
// ============================================================================
// 
// ⚠️  ARQUIVO DEPRECIADO - USE VelloTokens EM VEZ DE VelloColors
// 
// Este arquivo foi consolidado em /lib/theme/vello_tokens.dart
// 
// MIGRAÇÃO OBRIGATÓRIA:
// Substitua: import '../constants/app_colors.dart'
// Por:       import '../../theme/vello_tokens_premium.dart';  
// 
// E troque VelloColors por VelloTokens em todo o código
// ============================================================================

import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// Classe de compatibilidade temporária
/// Forwards para VelloTokens para evitar quebras durante a migração
@deprecated
class VelloColors {
  // Forwards para VelloTokens - USE VelloTokens DIRETAMENTE
  @deprecated
  static const Color azul = VelloTokensPremium.brandPrimaryBlue;
  @deprecated
  static const Color laranja = VelloTokensPremium.brandPrimaryOrange;
  @deprecated
  static const Color cinzaClaro = VelloTokensPremium.grayLight;
  @deprecated
  static const Color azulEscuro = VelloTokensPremium.brandPrimaryBlueDark;
  @deprecated
  static const Color azulClaro = VelloTokensPremium.brandPrimaryBlueLight;
  @deprecated
  static const Color laranjaEscuro = VelloTokensPremium.brandPrimaryOrangeDark;
  @deprecated
  static const Color laranjaClaro = VelloTokensPremium.brandPrimaryOrangeLight;
  @deprecated
  static const Color sucesso = VelloTokensPremium.successGreen;
  @deprecated
  static const Color erro = VelloTokensPremium.errorRed;
  @deprecated
  static const Color aviso = VelloTokensPremium.warningYellow;
  @deprecated
  static const Color info = VelloTokensPremium.infoCyan;
  @deprecated
  static const Color branco = VelloTokensPremium.white;
  @deprecated
  static const Color preto = VelloTokensPremium.black;
  @deprecated
  static const Color cinza100 = VelloTokensPremium.gray_100;
  @deprecated
  static const Color cinza200 = VelloTokensPremium.gray_200;
  @deprecated
  static const Color cinza300 = VelloTokensPremium.gray_300;
  @deprecated
  static const Color cinza400 = VelloTokensPremium.gray_400;
  @deprecated
  static const Color cinza500 = VelloTokensPremium.gray_500;
  @deprecated
  static const Color cinza600 = VelloTokensPremium.gray_600;
  @deprecated
  static const Color cinza700 = VelloTokensPremium.gray_700;
  @deprecated
  static const Color cinza800 = VelloTokensPremium.gray_800;
  @deprecated
  static const Color cinza900 = VelloTokensPremium.gray_900;
  @deprecated
  static const Color emergencia = VelloTokensPremium.errorEmergency;
  @deprecated
  static const Color emergenciaClaro = VelloTokensPremium.emergencyLight;

  // Gradientes
  @deprecated
  static const LinearGradient gradientePrimario = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [VelloTokensPremium.brandPrimaryBlue, VelloTokensPremium.brandPrimaryBlueDark],
  );

  @deprecated
  static const LinearGradient gradienteSecundario = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [VelloTokensPremium.brandPrimaryOrange, VelloTokensPremium.brandPrimaryOrangeDark],
  );

  @deprecated
  static const LinearGradient gradienteEmergencia = VelloTokensPremium.gradientEmergency;

  // Sombras
  @deprecated
  static BoxShadow get sombraPadrao => VelloTokensPremium.shadowDefault;

  @deprecated
  static BoxShadow get sombraElevada => VelloTokensPremium.shadowElevated;

  // Métodos
  @deprecated
  static Color obterCor(String nomeCor) => VelloTokensPremium.getColorByName(nomeCor);

  @deprecated
  static Color comOpacidade(Color cor, double opacidade) => VelloTokensPremium.withOpacity(cor, opacidade);
}