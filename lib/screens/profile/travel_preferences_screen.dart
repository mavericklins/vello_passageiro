import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// ⚙️ TELA DE PREFERÊNCIAS DE VIAGEM
/// Classe principal para gerenciar preferências do usuário durante viagens
/// ✅ Funciona com switches, Firebase e persistência de dados
class TravelPreferencesScreen extends StatefulWidget {
  const TravelPreferencesScreen({Key? key}) : super(key: key);

  @override
  _TravelPreferencesScreenState createState() => _TravelPreferencesScreenState();
}

/// 🔧 ESTADO DA TELA DE PREFERÊNCIAS
/// Gerencia estado dos switches e salvamento no Firebase
/// ⚠️ Importante: Carrega preferências existentes na inicialização
class _TravelPreferencesScreenState extends State<TravelPreferencesScreen> {
  /// 🔥 Instância do serviço Firebase
  final FirebaseService _firebaseService = FirebaseService.instance;
  
  /// 📊 MAPA DE PREFERÊNCIAS DO USUÁRIO
  /// Armazena estado atual de todas as preferências de viagem
  /// ✅ Inicializado com valores padrão (false)
  Map<String, dynamic> _preferences = {
    'silence': false,        // 🔇 Viagem em silêncio
    'music': false,         // 🎵 Música ambiente
    'air_conditioning': false, // ❄️ Ar condicionado
  };

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🔵 Cor azul alternativa do tema
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlueAlt;
  /// 🟠 Cor primária laranja
  static const Color velloOrange = VelloTokensPremium.brandPrimary;
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.gray100;
  /// ⚪ Cor de fundo dos cards
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Carrega preferências existentes do Firebase
  /// ✅ Executa automaticamente ao abrir a tela
  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  /// 💾 CARREGAMENTO DAS PREFERÊNCIAS EXISTENTES
  /// Busca preferências salvas no Firebase e atualiza estado local
  /// ✅ Funciona com fallback para valores padrão
  /// ⚠️ Usa valores padrão se não existir preferência salva
  Future<void> _loadPreferences() async {
    final loadedPreferences = await _firebaseService.getTravelPreferences();
    setState(() {
      _preferences = {
        'silence': loadedPreferences['silence'] ?? false,
        'music': loadedPreferences['music'] ?? false,
        'air_conditioning': loadedPreferences['air_conditioning'] ?? false,
      };
    });
  }

  /// 💾 SALVAMENTO DAS PREFERÊNCIAS
  /// Persiste preferências atuais no Firebase
  /// ✅ Funciona com confirmação visual de sucesso
  /// ❌ Trata erros e mostra feedback apropriado
  Future<void> _savePreferences() async {
    try {
      // 💾 Salvar no Firebase
      await _firebaseService.saveTravelPreferences(_preferences);
      // ✅ Confirmação de sucesso
      _showSnackBar("Preferências salvas com sucesso!", Colors.green);
    } catch (e) {
      // ❌ Erro - registrar log e mostrar mensagem
      LoggerService.info("Erro ao salvar preferências: $e", context: 'travel_preferences_screen');
      _showSnackBar("Erro ao salvar preferências. Tente novamente.", Colors.red);
    }
  }

  /// 📢 EXIBIÇÃO DE MENSAGEM SNACKBAR
  /// Mostra mensagem flutuante com cor personalizada
  /// ✅ Funciona com design consistente
  /// @param message Texto da mensagem
  /// @param color Cor de fundo da mensagem
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa com switches de preferências
  /// ✅ Retorna interface responsiva com controles interativos
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR CUSTOMIZADA
      appBar: AppBar(
        title: const Text(
          "Preferências de Viagem",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: velloBlue,
          ),
        ),
        backgroundColor: velloCardBackground,
        foregroundColor: velloBlue,
        elevation: 0,
        // ⬅️ Botão voltar customizado
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: VelloTokensPremium.gray200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: velloBlue,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      // 📱 CORPO PRINCIPAL COM SCROLL
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📋 CARTÃO DE PREFERÊNCIAS
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📝 TEXTO EXPLICATIVO
                  const Text(
                    "Selecione suas preferências para as próximas viagens:",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // 🔇 SWITCH: VIAGEM EM SILÊNCIO
                  SwitchListTile(
                    title: const Text(
                      "Viagem em Silêncio",
                      style: TextStyle(color: velloBlue),
                    ),
                    value: _preferences['silence'] ?? false,
                    onChanged: (bool value) {
                      setState(() {
                        _preferences['silence'] = value;
                      });
                    },
                    activeColor: velloOrange,
                  ),
                  
                  // 🎵 SWITCH: MÚSICA AMBIENTE
                  SwitchListTile(
                    title: const Text(
                      "Música Ambiente",
                      style: TextStyle(color: velloBlue),
                    ),
                    value: _preferences['music'] ?? false,
                    onChanged: (bool value) {
                      setState(() {
                        _preferences['music'] = value;
                      });
                    },
                    activeColor: velloOrange,
                  ),
                  
                  // ❄️ SWITCH: AR CONDICIONADO
                  SwitchListTile(
                    title: const Text(
                      "Ar Condicionado",
                      style: TextStyle(color: velloBlue),
                    ),
                    value: _preferences['air_conditioning'] ?? false,
                    onChanged: (bool value) {
                      setState(() {
                        _preferences['air_conditioning'] = value;
                      });
                    },
                    activeColor: velloOrange,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // 💾 BOTÃO SALVAR PREFERÊNCIAS
            ElevatedButton(
              onPressed: _savePreferences,
              style: ElevatedButton.styleFrom(
                backgroundColor: velloOrange,
                foregroundColor: VelloTokensPremium.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                "Salvar Preferências",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}