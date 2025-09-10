import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🚨 TELA DE REPORTAR INCIDENTES
/// Classe principal para reportar problemas durante viagens
/// ✅ Funciona com geolocalização e envio para Firebase
class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

/// 🔧 ESTADO DA TELA DE INCIDENTES
/// Gerencia formulário, localização e envio de dados
/// ⚠️ Importante: Controla permissions de geolocalização
class _ReportIncidentScreenState extends State<ReportIncidentScreen> {

  // 🎨 CORES TEMÁTICAS DA INTERFACE
  /// 🔵 Cor azul principal do tema Vello
  static const Color velloBlue = Color(0xFF2563EB);
  /// 🟠 Cor laranja de destaque do tema Vello
  static const Color velloOrange = Color(0xFFEA580C);
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = Color(0xFFF8FAFC);

  // 📝 CONTROLADORES DE FORMULÁRIO
  /// ✅ Controlador para campo de descrição do incidente
  final TextEditingController _descriptionController = TextEditingController();

  // 💾 DADOS DO FORMULÁRIO
  /// 🎯 Tipo de incidente selecionado pelo usuário
  String? _selectedIncidentType;
  /// 📍 Posição atual do usuário (GPS)
  Position? _currentPosition;
  /// ⏳ Estado de carregamento da localização
  bool _isLoadingLocation = false;

  // 📋 TIPOS DE INCIDENTES DISPONÍVEIS
  /// ✅ Lista completa de categorias de incidentes
  final List<String> _incidentTypes = [
    '🚗 Problema com o Veículo',
    '👨‍✈️ Comportamento do Motorista',
    '🛣️ Problema na Rota',
    '💰 Problema com Pagamento',
    '⚠️ Segurança Pessoal',
    '📱 Problema no App',
    '🕐 Atraso Excessivo',
    '🔧 Outros Problemas',
  ];

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Obtém localização atual do usuário automaticamente
  /// ✅ Executa quando a tela é carregada
  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera controlador do formulário
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  /// 📍 OBTENÇÃO DA LOCALIZAÇÃO ATUAL
  /// Solicita permissão e obtém coordenadas GPS do usuário
  /// ✅ Funciona com tratamento completo de permissions
  /// ❌ Em caso de erro, mantém _currentPosition como null
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // 📍 Verifica se serviços de localização estão habilitados
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // ❌ Serviços de localização desabilitados
        if (mounted) {
          _showErrorSnackBar('Serviços de localização desabilitados.');
        }
        return;
      }

      // 📍 Verifica permissões de localização
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        // 🔒 Solicita permissão se negada
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // ❌ Permissão negada pelo usuário
          if (mounted) {
            _showErrorSnackBar('Permissão de localização negada.');
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // ❌ Permissão permanentemente negada
        if (mounted) {
          _showErrorSnackBar('Permissão de localização permanentemente negada.');
        }
        return;
      }

      // ✅ Obtém posição atual com alta precisão
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      // ❌ Erro ao obter localização
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
        _showErrorSnackBar('Erro ao obter localização: $e');
      }
    }
  }

  /// 📤 ENVIO DO RELATÓRIO DE INCIDENTE
  /// Valida dados e envia incidente para o Firebase
  /// ✅ Funciona com validação completa e feedback ao usuário
  /// ❌ Mostra erros específicos se validação falhar
  Future<void> _reportIncident() async {
    // ⚠️ Validação: Tipo de incidente obrigatório
    if (_selectedIncidentType == null) {
      _showErrorSnackBar('Por favor, selecione o tipo de incidente.');
      return;
    }

    // ⚠️ Validação: Localização obrigatória para relatório
    if (_currentPosition == null) {
      _showErrorSnackBar('Localização não disponível. Tente novamente.');
      return;
    }

    try {
      // 👤 Obtém usuário atual autenticado
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showErrorSnackBar('Usuário não autenticado.');
        return;
      }

      // 💾 Dados do incidente para envio
      final incidentData = {
        'userId': user.uid,
        'userEmail': user.email,
        'incidentType': _selectedIncidentType,
        'description': _descriptionController.text.trim(),
        'location': {
          'latitude': _currentPosition!.latitude,
          'longitude': _currentPosition!.longitude,
        },
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'reported', // Status inicial do incidente
      };

      // 📤 Envia dados para coleção 'incidents' no Firestore
      await FirebaseFirestore.instance
          .collection('incidents')
          .add(incidentData);

      // ✅ Sucesso - Mostra confirmação e volta para tela anterior
      if (mounted) {
        _showSuccessSnackBar('Incidente reportado com sucesso!');

        // 🧹 Limpa formulário após envio
        setState(() {
          _selectedIncidentType = null;
          _descriptionController.clear();
        });

        // ⏰ Aguarda um momento e volta para tela anterior
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    } catch (e) {
      // ❌ Erro no envio - Mostra mensagem de erro
      if (mounted) {
        _showErrorSnackBar('Erro ao reportar incidente: $e');
      }
    }
  }

  /// ❌ EXIBIÇÃO DE MENSAGEM DE ERRO
  /// Mostra SnackBar vermelho com mensagem de erro
  /// @param message Mensagem de erro para exibir
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: VelloTokensPremium.brandPrimaryError,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// ✅ EXIBIÇÃO DE MENSAGEM DE SUCESSO
  /// Mostra SnackBar verde com mensagem de confirmação
  /// @param message Mensagem de sucesso para exibir
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: VelloTokensPremium.brandPrimarySuccess,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói toda a tela de reportar incidentes
  /// ✅ Retorna interface completa com formulário e validações
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🎨 Background com cor clara
      backgroundColor: velloLightGray,

      // 🏠 APP BAR DA TELA
      appBar: AppBar(
        title: const Text(
          "Reportar Incidente",
          style: TextStyle(
            color: velloBlue,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: VelloTokensPremium.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: velloBlue),
        // 🎨 Borda inferior sutil
        bottom: PreferredSize(
          // ✅ CORREÇÃO: Usar Size.fromHeight() ao invés de Size.fromHeightth()
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  velloBlue.withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),

      // 📱 CORPO PRINCIPAL DA TELA
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ℹ️ TEXTO EXPLICATIVO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    velloBlue.withOpacity(0.05),
                    velloOrange.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: velloBlue.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // 🛡️ Ícone de segurança
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: velloBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.security,
                      color: velloBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 📝 Texto informativo
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Sua Segurança é Prioridade",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: velloBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Reporte qualquer problema para melhorarmos nosso serviço.",
                          style: TextStyle(
                            fontSize: 14,
                            color: velloBlue.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 📋 FORMULÁRIO PRINCIPAL
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: VelloTokensPremium.white,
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
                  // 🎯 SELEÇÃO DO TIPO DE INCIDENTE
                  const Text(
                    "Tipo de Incidente",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 📝 Dropdown com tipos de incidente
                  DropdownButtonFormField<String>(
                    value: _selectedIncidentType,
                    decoration: InputDecoration(
                      hintText: "Selecione o tipo de incidente",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: velloOrange, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      filled: true,
                      fillColor: velloLightGray,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    items: _incidentTypes.map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedIncidentType = newValue;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // 📝 CAMPO DE DESCRIÇÃO OPCIONAL
                  const Text(
                    "Descrição (Opcional)",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 📄 Campo de texto multilinha
                  TextField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Detalhes adicionais sobre o incidente...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: velloOrange, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      filled: true,
                      fillColor: velloLightGray,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📍 INFORMAÇÕES DE LOCALIZAÇÃO
                  Row(
                    children: [
                      Icon(Icons.location_on, color: velloBlue),
                      const SizedBox(width: 8),
                      _isLoadingLocation
                          ? const CircularProgressIndicator(strokeWidth: 2, color: velloOrange)
                          : Expanded(
                              child: Text(
                                _currentPosition != null
                                    ? 'Localização: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}'
                                    : 'Obtendo localização...',
                                style: const TextStyle(color: velloBlue),
                              ),
                            ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🚨 BOTÃO PRINCIPAL DE ENVIO
            ElevatedButton(
              onPressed: _isLoadingLocation ? null : _reportIncident,
              style: ElevatedButton.styleFrom(
                backgroundColor: velloOrange,
                foregroundColor: VelloTokensPremium.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 50),
                elevation: 2,
                shadowColor: velloOrange.withOpacity(0.3),
              ),
              child: _isLoadingLocation
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: VelloTokensPremium.white, strokeWidth: 2),
                    )
                  : const Text(
                      "Reportar Incidente",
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