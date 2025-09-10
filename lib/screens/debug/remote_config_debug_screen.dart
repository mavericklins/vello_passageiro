import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/remote_config_service.dart';
import '../../core/logger_service.dart';

/// 🔧 Tela de Debug do Remote Config
/// 🎯 Permite visualizar e testar todas as configurações do Remote Config
/// 📊 Útil para verificar se as configurações estão sendo carregadas corretamente
/// 🔄 Permite forçar refresh das configurações
class RemoteConfigDebugScreen extends StatefulWidget {
  const RemoteConfigDebugScreen({Key? key}) : super(key: key);

  @override
  State<RemoteConfigDebugScreen> createState() => _RemoteConfigDebugScreenState();
}

class _RemoteConfigDebugScreenState extends State<RemoteConfigDebugScreen> {
  bool _isRefreshing = false;
  Map<String, dynamic> _debugInfo = {};

  @override
  void initState() {
    super.initState();
    _loadDebugInfo();
  }

  void _loadDebugInfo() {
    setState(() {
      _debugInfo = RemoteConfigService.instance.getDebugInfo();
    });
  }

  Future<void> _refreshConfig() async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      await RemoteConfigService.instance.refresh();
      _loadDebugInfo();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Configurações atualizadas!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      LoggerService.error('Erro ao atualizar Remote Config: $e', context: 'DEBUG');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao atualizar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 Copiado para área de transferência'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remoteConfig = RemoteConfigService.instance;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Remote Config Debug'),
        actions: [
          IconButton(
            icon: _isRefreshing 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshConfig,
            tooltip: 'Atualizar configurações',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            _buildStatusCard(),
            const SizedBox(height: 16),
            
            // URLs e Endpoints
            _buildSectionCard(
              '🌐 URLs e Endpoints',
              [
                _buildConfigItem('ML Analytics URL', remoteConfig.mlAnalyticsBaseUrl),
                _buildConfigItem('Backend URL', remoteConfig.backendBaseUrl),
                _buildConfigItem('Maps API URL', remoteConfig.mapsApiUrl),
              ],
            ),
            
            // Configurações de IA
            _buildSectionCard(
              '🤖 Configurações de IA',
              [
                _buildConfigItem('Modelo OpenAI', remoteConfig.openAiModel),
                _buildConfigItem('Max Tokens', remoteConfig.openAiMaxTokens.toString()),
                _buildConfigItem('Temperature', remoteConfig.openAiTemperature.toString()),
                _buildConfigItem('Timeout (s)', remoteConfig.aiResponseTimeout.toString()),
              ],
            ),
            
            // Parâmetros de Matching
            _buildSectionCard(
              '🚗 Matching de Motoristas',
              [
                _buildConfigItem('Raio Busca (km)', remoteConfig.driverSearchRadius.toString()),
                _buildConfigItem('Raio Estendido (km)', remoteConfig.driverSearchExtendedRadius.toString()),
                _buildConfigItem('Timeout (min)', remoteConfig.driverSearchTimeout.toString()),
                _buildConfigItem('Max Candidatos', remoteConfig.driverMatchingMaxCandidates.toString()),
              ],
            ),
            
            // Velocidades
            _buildSectionCard(
              '🏃‍♂️ Velocidades e Tempos',
              [
                _buildConfigItem('Velocidade Cidade (km/h)', remoteConfig.averageCitySpeed.toString()),
                _buildConfigItem('Velocidade Rodovia (km/h)', remoteConfig.averageHighwaySpeed.toString()),
                _buildConfigItem('Multiplicador Rush', remoteConfig.trafficMultiplierRushHour.toString()),
                _buildConfigItem('Multiplicador Normal', remoteConfig.trafficMultiplierNormal.toString()),
              ],
            ),
            
            // Multiplicadores de Preço
            _buildSectionCard(
              '💰 Multiplicadores de Preço',
              [
                _buildConfigItem('Surge', remoteConfig.priceMultiplierSurge.toString()),
                _buildConfigItem('Busca Estendida', remoteConfig.priceMultiplierExtendedSearch.toString()),
                _buildConfigItem('Rush Hour', remoteConfig.priceMultiplierRushHour.toString()),
                _buildConfigItem('Noturno', remoteConfig.priceMultiplierNight.toString()),
                _buildConfigItem('Fim de Semana', remoteConfig.priceMultiplierWeekend.toString()),
                _buildConfigItem('🎯 Atual', remoteConfig.getCurrentPriceMultiplier().toString(), 
                                isHighlight: true),
              ],
            ),
            
            // Horários
            _buildSectionCard(
              '⏰ Horários de Pico',
              [
                _buildConfigItem('Rush Manhã', remoteConfig.rushHourMorning),
                _buildConfigItem('Rush Tarde', remoteConfig.rushHourEvening),
                _buildConfigItem('Período Noturno', remoteConfig.nightPeriod),
                _buildStatusItem('É Rush Manhã?', remoteConfig.isRushHourMorning()),
                _buildStatusItem('É Rush Tarde?', remoteConfig.isRushHourEvening()),
                _buildStatusItem('É Período Noturno?', remoteConfig.isNightPeriod()),
              ],
            ),
            
            // Gamificação
            _buildSectionCard(
              '🎮 Gamificação',
              [
                _buildConfigItem('XP por Corrida', remoteConfig.xpPerCompletedRide.toString()),
                _buildConfigItem('XP Viagem Longa', remoteConfig.xpBonusLongDistance.toString()),
                _buildConfigItem('XP Corrida Premium', remoteConfig.xpBonusPremiumRide.toString()),
                _buildConfigItem('XP Avaliação', remoteConfig.xpBonusRatingGiven.toString()),
                _buildConfigItem('Multiplicador Nível', remoteConfig.levelXpMultiplier.toString()),
              ],
            ),
            
            // App e Segurança
            _buildSectionCard(
              '📱 App e Segurança',
              [
                _buildConfigItem('Versão App', remoteConfig.appVersion),
                _buildConfigItem('Versão Mín.', remoteConfig.minSupportedVersion),
                _buildStatusItem('Força Update', remoteConfig.forceUpdateEnabled),
                _buildConfigItem('Max Corridas/h', remoteConfig.maxRideRequestsPerHour.toString()),
                _buildConfigItem('Timeout Sessão (min)', remoteConfig.sessionTimeout.toString()),
                _buildStatusItem('Verificação Telefone', remoteConfig.requirePhoneVerification),
              ],
            ),
            
            // Limites Operacionais
            _buildSectionCard(
              '🎯 Limites Operacionais',
              [
                _buildConfigItem('Max Paradas', remoteConfig.maxWaypointsPerRide.toString()),
                _buildConfigItem('Dist. Máx (km)', remoteConfig.maxRideDistance.toString()),
                _buildConfigItem('Dist. Mín (km)', remoteConfig.minRideDistance.toString()),
                _buildConfigItem('Janela Cancel (min)', remoteConfig.cancellationWindow.toString()),
              ],
            ),
            
            // Pagamentos
            _buildSectionCard(
              '💳 Pagamentos',
              [
                _buildConfigItem('Timeout (s)', remoteConfig.paymentTimeout.toString()),
                _buildConfigItem('Tentativas Retry', remoteConfig.retryPaymentAttempts.toString()),
                _buildConfigItem('Métodos', remoteConfig.paymentMethodsEnabled.join(', ')),
              ],
            ),
            
            // Notificações
            _buildSectionCard(
              '🔔 Notificações',
              [
                _buildStatusItem('Push', remoteConfig.pushNotificationEnabled),
                _buildStatusItem('Email', remoteConfig.emailNotificationEnabled),
                _buildStatusItem('SMS', remoteConfig.smsNotificationEnabled),
              ],
            ),
            
            // Debug Info
            if (_debugInfo.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildDebugInfoCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final remoteConfig = RemoteConfigService.instance;
    final isInitialized = remoteConfig.isInitialized;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isInitialized ? Icons.check_circle : Icons.error,
                  color: isInitialized ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status: ${isInitialized ? "Inicializado" : "Não Inicializado"}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (!isInitialized) ...[
              const SizedBox(height: 8),
              const Text(
                '⚠️ Remote Config não inicializado. Usando valores padrão.',
                style: TextStyle(color: Colors.orange),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildConfigItem(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? Colors.blue : null,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: () => _copyToClipboard(value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isHighlight ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: isHighlight ? Border.all(color: Colors.blue) : null,
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                    color: isHighlight ? Colors.blue : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Icon(
                  value ? Icons.check_circle : Icons.cancel,
                  color: value ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  value ? 'Sim' : 'Não',
                  style: TextStyle(
                    color: value ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🐛 Debug Info',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _copyToClipboard(_debugInfo.toString()),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: Text(
                  _debugInfo.toString(),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '💡 Toque para copiar as informações de debug',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}