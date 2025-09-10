// ============================================================================
// ARQUIVO DEPRECIADO - ETAPA 5: UNIFICAÇÃO DE DESIGN TOKENS
// ============================================================================
// 
// Este arquivo continha definições de cores duplicadas que foram consolidadas
// em /lib/theme/vello_tokens.dart
//
// O conteúdo original foi migrado para VelloTokens com os seguintes mapeamentos:
// - VelloColors.azul → VelloTokensPremium.brandPrimaryBlue
// - VelloColors.laranja → VelloTokensPremium.brandPrimary  
// - VelloColors.sucesso → VelloTokensPremium.successGreen
// - VelloColors.erro → VelloTokensPremium.errorRed
// - etc.
//
// MIGRAÇÃO NECESSÁRIA:
// 1. Substituir import '../../theme/vello_tokens_premium.dart';
// 2. Trocar VelloColors por VelloTokens  
// 3. Atualizar nomes de propriedades conforme mapeamento
//
// Este arquivo será removido em versão futura
// ============================================================================

import 'package:flutter/material.dart';

@deprecated
class VelloColors {
  // Cores principais da identidade Vello
  @deprecated
  static const Color azul = Color(0xFF1B3A57);      // → VelloTokensPremium.brandPrimaryBlue
  @deprecated  
  static const Color laranja = Color(0xFFFF8C42);   // → VelloTokensPremium.brandPrimaryOrange
  @deprecated
  static const Color cinzaClaro = Color(0xFFF8F9FA); // → VelloTokensPremium.grayLight
  
  // Variações do azul
  @deprecated
  static const Color azulEscuro = Color(0xFF0F2A3F); // → VelloTokensPremium.brandPrimaryBlueDark
  @deprecated
  static const Color azulClaro = Color(0xFF2B4A67);  // → VelloTokensPremium.brandPrimaryBlueLight
  
  // Variações do laranja  
  @deprecated
  static const Color laranjaEscuro = Color(0xFFE67A35); // → VelloTokensPremium.brandPrimaryOrangeDark
  @deprecated
  static const Color laranjaClaro = Color(0xFFFFAD6F);  // → VelloTokensPremium.brandPrimaryOrangeLight
  
  // Cores de status
  @deprecated
  static const Color sucesso = Color(0xFF28a745);    // → VelloTokensPremium.successGreen
  @deprecated
  static const Color erro = Color(0xFFdc3545);       // → VelloTokensPremium.errorRed
  @deprecated
  static const Color aviso = Color(0xFFffc107);      // → VelloTokensPremium.warningYellow
  @deprecated
  static const Color info = Color(0xFF17a2b8);       // → VelloTokensPremium.infoCyan
  
  // Cores neutras
  @deprecated
  static const Color branco = Color(0xFFFFFFFF);     // → VelloTokensPremium.white
  @deprecated
  static const Color preto = Color(0xFF000000);      // → VelloTokensPremium.black
  
  // Cores de emergência
  @deprecated
  static const Color emergencia = Color(0xFFE53E3E); // → VelloTokensPremium.errorEmergency
  @deprecated
  static const Color emergenciaClaro = Color(0xFFFED7D7); // → VelloTokensPremium.emergencyLight
}