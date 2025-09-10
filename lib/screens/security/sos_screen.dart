import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/emergency_service.dart';
import '../../services/advanced_security_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';
import 'package:share_plus/share_plus.dart';

/// 🚨 TELA DE EMERGÊNCIA SOS
/// Classe principal que gerencia situações de emergência do usuário
/// ✅ Funciona com botão SOS, localização GPS e contatos de emergência
class SOSScreen extends StatefulWidget {
  @override
  _SOSScreenState createState() => _SOSScreenState();
}

/// 🔧 ESTADO DA TELA SOS  
/// Gerencia estado de emergência, localização e contatos
/// ⚠️ Importante: Controla permissions de GPS e estados de emergência
class _SOSScreenState extends State<SOSScreen> {
  /// 🚨 Estado atual da emergência (ativo/inativo)
  bool _emergenciaAtiva = false;
  /// ⏳ Estado de carregamento das operações
  bool _isLoading = false;
  /// 📍 Posição GPS atual do usuário
  Position? _currentPosition;
  /// 📞 Lista de contatos de emergência cadastrados
  List<EmergencyContact> _emergencyContacts = [];

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🔵 Cor azul principal do tema
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Cor laranja de destaque
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Obtém localização atual e carrega contatos de emergência
  /// ✅ Executa automaticamente ao abrir a tela
  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _loadEmergencyContacts();
  }

  /// 📍 OBTENÇÃO DA LOCALIZAÇÃO ATUAL
  /// Solicita permissões e obtém coordenadas GPS precisas
  /// ✅ Funciona com tratamento de permissions completo
  /// ❌ Em caso de erro, registra no LoggerService
  Future<void> _getCurrentLocation() async {
    try {
      // 🔐 Verifica e solicita permissões de localização
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      // 📍 Obtém posição com alta precisão
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {});
    } catch (e) {
      // ❌ Log de erro para debugging
      LoggerService.error('Erro ao obter localização: $e', context: 'SosScreen');
    }
  }

  /// 📞 CARREGAMENTO DOS CONTATOS DE EMERGÊNCIA
  /// Escuta stream de contatos do EmergencyService
  /// ✅ Atualiza automaticamente quando contatos mudam
  /// ❌ Registra erros de carregamento
  void _loadEmergencyContacts() {
    EmergencyService.getEmergencyContacts().listen(
      (contacts) {
        // ✅ Atualiza lista se widget ainda está montado
        if (mounted) {
          setState(() {
            _emergencyContacts = contacts;
          });
        }
      },
      onError: (error) {
        // ❌ Log de erro para debugging
        LoggerService.error('Erro ao carregar contatos de emergência: $error', context: 'SosScreen');
      },
    );
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa de emergência SOS
  /// ✅ Retorna interface com botão SOS, localização e ações rápidas
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR DE EMERGÊNCIA
      appBar: AppBar(
        title: Text(
          'SOS - Emergência',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: VelloTokensPremium.white,
          ),
        ),
        backgroundColor: Colors.red,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
        // ⬅️ Botão voltar customizado
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: VelloTokensPremium.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.arrow_back,
              color: VelloTokensPremium.white,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // 📱 CORPO PRINCIPAL DA TELA
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // 🚨 CABEÇALHO DE EMERGÊNCIA
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  // ⚠️ Ícone de alerta grande
                  Icon(
                    Icons.warning,
                    size: 80,
                    color: Colors.red,
                  ),
                  SizedBox(height: 16),
                  // 📝 Título principal
                  Text(
                    'Central de Emergência',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                  ),
                  SizedBox(height: 8),
                  // 📄 Texto explicativo
                  Text(
                    'Sua segurança é nossa prioridade. Em caso de emergência, toque no botão SOS.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 32),

            // 🚨 BOTÃO SOS PRINCIPAL
            GestureDetector(
              onTap: _emergenciaAtiva ? null : _ativarEmergencia,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: _emergenciaAtiva ? Colors.grey : Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      spreadRadius: 8,
                      blurRadius: 20,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: _isLoading
                      ? // ⏳ Indicador de carregamento
                      CircularProgressIndicator(
                          color: VelloTokensPremium.white,
                          strokeWidth: 4,
                        )
                      : // 🚨 Texto do botão SOS
                      Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'SOS',
                              style: TextStyle(
                                color: VelloTokensPremium.white,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'TOQUE AQUI',
                              style: TextStyle(
                                color: VelloTokensPremium.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            SizedBox(height: 32),

            // 📍 INFORMAÇÕES DE LOCALIZAÇÃO
            if (_currentPosition != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: VelloTokensPremium.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: VelloTokensPremium.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🏷️ Cabeçalho da localização
                    Row(
                      children: [
                        Icon(Icons.location_on, color: velloOrange, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Sua Localização Atual',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: velloBlue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    // 📊 Coordenadas GPS
                    Text(
                      'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      'Long: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
            ],

            // ⚡ AÇÕES RÁPIDAS DE EMERGÊNCIA
            _buildQuickActions(),

            SizedBox(height: 24),

            // 📞 CONTATOS DE EMERGÊNCIA
            _buildEmergencyContacts(),
          ],
        ),
      ),
    );
  }

  /// ⚡ CONSTRUÇÃO DAS AÇÕES RÁPIDAS
  /// Cria seção com botões para polícia, SAMU, bombeiros e compartilhar localização
  /// ✅ Retorna widget com 4 botões de ação organizados em grid
  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Título da seção
            Text(
              'Ações de Emergência',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),
            SizedBox(height: 16),
            // 📞 PRIMEIRA LINHA: Polícia e SAMU
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Polícia',
                    '190',
                    Icons.local_police,
                    Colors.blue,
                    () => _makeEmergencyCall('190'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'SAMU',
                    '192',
                    Icons.medical_services,
                    Colors.red,
                    () => _makeEmergencyCall('192'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            // 🚒 SEGUNDA LINHA: Bombeiros e Compartilhar
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Bombeiros',
                    '193',
                    Icons.fire_truck,
                    Colors.orange,
                    () => _makeEmergencyCall('193'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Compartilhar',
                    'Localização',
                    Icons.share_location,
                    velloOrange,
                    _shareLocation,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🎯 CONSTRUÇÃO DE BOTÃO DE AÇÃO
  /// Cria botão individual para ações de emergência
  /// ✅ Retorna widget clicável com ícone, título e subtítulo
  /// @param title Título do botão
  /// @param subtitle Subtítulo explicativo
  /// @param icon Ícone do botão
  /// @param color Cor temática
  /// @param onTap Função executada ao tocar
  Widget _buildActionButton(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            // 🎨 Ícone colorido
            Icon(icon, color: color, size: 28),
            SizedBox(height: 8),
            // 📝 Título principal
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            // 📄 Subtítulo
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📞 CONSTRUÇÃO DA SEÇÃO DE CONTATOS DE EMERGÊNCIA
  /// Cria widget mostrando contatos cadastrados ou orientação para cadastrar
  /// ✅ Retorna seção informativa sobre contatos de emergência
  Widget _buildEmergencyContacts() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ CABEÇALHO DA SEÇÃO
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Contatos de Emergência',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
                // 🔧 Botão gerenciar contatos
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/emergency-contacts'),
                  child: Text(
                    'Gerenciar',
                    style: TextStyle(color: velloOrange),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            // 📋 CONTEÚDO DINÂMICO BASEADO NA QUANTIDADE DE CONTATOS
            if (_emergencyContacts.isEmpty) ...[
              // 📭 Estado vazio - nenhum contato
              Text(
                'Nenhum contato cadastrado ainda.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Configure seus contatos de emergência para que sejam notificados automaticamente quando o SOS for acionado.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ] else ...[
              // ✅ Estado com contatos - mostra quantidade
              Text(
                '${_emergencyContacts.length} contato${_emergencyContacts.length > 1 ? 's' : ''} cadastrado${_emergencyContacts.length > 1 ? 's' : ''}.',
                style: TextStyle(
                  fontSize: 14,
                  color: velloBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Seus contatos serão notificados automaticamente quando o SOS for acionado.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 🚨 ATIVAÇÃO DA EMERGÊNCIA
  /// Dispara alerta SOS e ativa recursos de segurança avançados
  /// ✅ Funciona com notificação de contatos e ativação de recursos
  /// ❌ Mostra erro caso falhe e reverte estado
  void _ativarEmergencia() async {
    setState(() {
      _emergenciaAtiva = true;
      _isLoading = true;
    });

    try {
      // 🚨 Disparar alerta de emergência
      final alertId = await EmergencyService.triggerEmergencyAlert(
        type: EmergencyType.general,
        notes: 'SOS acionado pelo passageiro',
      );

      if (alertId != null) {
        // 🛡️ Ativar recursos avançados de segurança
        await AdvancedSecurityService().activateEmergency();

        // ✅ Confirmação de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('SOS acionado! Seus contatos foram notificados.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );

        // 📋 Mostrar opções adicionais
        _showEmergencyActionsDialog();
      }
    } catch (e) {
      // ❌ Tratamento de erro
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao acionar SOS: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // 🔄 Resetar estados
      setState(() {
        _isLoading = false;
        _emergenciaAtiva = false;
      });
    }
  }

  /// 📋 EXIBIÇÃO DO DIÁLOGO DE AÇÕES DE EMERGÊNCIA
  /// Mostra modal com informações sobre ações tomadas após ativar SOS
  /// ✅ Permite cancelar emergência ou confirmar ações
  void _showEmergencyActionsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        // 🏷️ Título do diálogo
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('SOS Acionado'),
          ],
        ),
        // 📄 Conteúdo informativo
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Emergência ativada com sucesso!'),
            SizedBox(height: 12),
            Text('• Contatos notificados'),
            Text('• Localização compartilhada'),
            Text('• Central de emergência acionada'),
          ],
        ),
        // 🎯 Botões de ação
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _cancelarEmergencia();
            },
            child: Text('Cancelar SOS'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('OK', style: TextStyle(color: VelloTokensPremium.white)),
          ),
        ],
      ),
    );
  }

  /// ❌ CANCELAMENTO DA EMERGÊNCIA
  /// Cancela estado de emergência e notifica serviços
  /// ✅ Funciona com confirmação visual
  void _cancelarEmergencia() async {
    await AdvancedSecurityService().cancelEmergency();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Emergência cancelada.'),
        backgroundColor: velloOrange,
      ),
    );
  }

  /// 📞 REALIZAÇÃO DE CHAMADA DE EMERGÊNCIA
  /// Faz ligação para número de emergência especificado
  /// ✅ Utiliza EmergencyService para fazer chamada
  /// @param number Número de telefone para ligar
  void _makeEmergencyCall(String number) async {
    await EmergencyService.makeEmergencyCall(number);
  }

  /// 📍 COMPARTILHAMENTO DE LOCALIZAÇÃO
  /// Compartilha localização atual via múltiplos canais
  /// ✅ Funciona com WhatsApp, SMS e outras opções de compartilhamento
  /// ❌ Orienta usuário a cadastrar contatos se não houver nenhum
  void _shareLocation() async {
    // ⚠️ Validação: localização deve estar disponível
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Localização não disponível. Tente novamente.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // ⚠️ Validação: deve ter contatos cadastrados
    if (_emergencyContacts.isEmpty) {
      // 📋 Mostrar diálogo orientando a cadastrar contatos
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 8),
              Text('Nenhum Contato Cadastrado'),
            ],
          ),
          content: Text(
            'Você precisa cadastrar contatos de emergência para compartilhar sua localização.\n\nDeseja cadastrar agora?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/emergency-contacts');
              },
              style: ElevatedButton.styleFrom(backgroundColor: velloOrange),
              child: Text('Cadastrar Contatos', style: TextStyle(color: VelloTokensPremium.white)),
            ),
          ],
        ),
      );
      return;
    }

    // 📍 Preparar dados para compartilhamento
    final lat = _currentPosition!.latitude;
    final lng = _currentPosition!.longitude;
    final mapsLink = 'https://maps.google.com/?q=$lat,$lng';
    
    // 📝 Mensagem formatada para envio
    final message = '''
[SOS] Preciso de ajuda urgente!

📍 Minha localização atual:
$mapsLink

🕐 ${DateTime.now().toString().substring(0, 19)}

Coordenadas: $lat, $lng

📱 Enviado pelo aplicativo Vello
    ''';

    // 📤 Tentar compartilhar via Share (opções múltiplas)
    try {
      await Share.share(message);
      
      // ✅ Confirmação de sucesso
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Localização compartilhada!'),
          backgroundColor: velloOrange,
        ),
      );
    } catch (e) {
      // ❌ Fallback: usar WhatsApp diretamente
      LoggerService.error('Erro ao compartilhar localização: $e', context: 'SosScreen');
      
      // 📱 Enviar via WhatsApp para cada contato
      for (final contact in _emergencyContacts) {
        final phoneNumber = contact.phone.replaceAll(RegExp(r'[^\d]'), '');
        await EmergencyService.shareLocationWhatsApp(phoneNumber, lat, lng);
      }
      
      // ✅ Confirmação de envio via WhatsApp
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Localização enviada via WhatsApp para seus contatos!'),
          backgroundColor: velloOrange,
        ),
      );
    }
  }
}