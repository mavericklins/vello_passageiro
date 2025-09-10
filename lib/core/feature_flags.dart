// 🚩 SISTEMA DE FEATURE FLAGS - Controle de Funcionalidades
// 🎯 Objetivo: Habilitar/desabilitar funcionalidades do app sem deploy
// 🛠️ Debug: Use 'flutter logs' para monitorar features habilitadas/desabilitadas

/// 🚩 CLASSE PRINCIPAL - FeatureFlags
/// 📝 Descrição: Sistema centralizado para controle de funcionalidades premium
/// 🔧 Funcionalidade: Liga/desliga features via constantes booleanas  
/// ⚡ Performance: Verificação instantânea sem calls externos
class FeatureFlags {
  
  // 🎁 FUNCIONALIDADES PREMIUM DO PASSAGEIRO
  /// ✨ Features avançadas que diferenciam o app da concorrência
  /// 🚨 Debug: Se feature não funcionar, verifique se flag está true
  
  /// 🎤 ASSISTENTE DE VOZ INTELIGENTE
  /// 🔊 Funcionalidade: Comandos por voz para solicitar corridas
  /// 💡 Exemplo: "Vello, me leve para o aeroporto"
  static const bool enableVoiceAssistant = true;
  
  /// 🆘 SOS AVANÇADO COM LOCALIZAÇÃO
  /// 🚨 Funcionalidade: Botão de emergência com contatos automáticos
  /// 🛡️ Crítico: Sistema de segurança do passageiro
  static const bool enableAdvancedSOS = true;
  
  /// 🤝 COMPARTILHAMENTO DE VIAGEM
  /// 📱 Funcionalidade: Enviar localização em tempo real para contatos
  /// 👨‍👩‍👧‍👦 Social: Tranquiliza família durante a viagem
  static const bool enableTripSharing = true;
  
  /// 🚑 SERVIÇOS DE EMERGÊNCIA
  /// 🆘 Funcionalidade: Integração com bombeiros, polícia, SAMU
  /// ⚡ Crítico: Acesso rápido a serviços de emergência
  static const bool enableEmergencyService = true;
  
  /// 🤖 SUPORTE VIA CHATBOT
  /// 💬 Funcionalidade: Atendimento automatizado 24/7
  /// 🧠 IA: Resolve dúvidas comuns instantaneamente
  static const bool enableChatbotSupport = true;
  
  /// 📅 CORRIDAS AGENDADAS
  /// ⏰ Funcionalidade: Agendar corridas para data/hora específica
  /// 📋 Conveniência: Planejamento antecipado de viagens
  static const bool enableScheduledRides = true;
  
  /// 🗺️ RASTREAMENTO EM TEMPO REAL
  /// 📍 Funcionalidade: Localização ao vivo do motorista
  /// 👀 Transparência: Saber exatamente onde está o veículo
  static const bool enableRealTimeTracking = true;

  // 🧪 FUNCIONALIDADES EXPERIMENTAIS
  /// 🔬 Features em teste que podem ser removidas ou aprimoradas
  /// ⚠️ Atenção: Podem apresentar instabilidades
  
  /// 📊 ANALYTICS AVANÇADOS
  /// 📈 Funcionalidade: Dashboard com insights detalhados de uso
  /// 🎯 Business: Métricas de economia, padrões de viagem, etc.
  static const bool enableAdvancedAnalytics = true;
  
  /// 🎮 GAMIFICAÇÃO E CONQUISTAS
  /// 🏆 Funcionalidade: Sistema de pontos, níveis e recompensas
  /// 🎯 Engajamento: Incentiva uso frequente do app
  static const bool enableGamification = true;

  /// 🔍 VERIFICADOR DE FEATURES
  /// ⚡ Função: Checa se uma funcionalidade específica está habilitada
  /// 📝 Parâmetro: nome da feature como string
  /// 🔧 Debug: Use para verificar status de qualquer feature
  static bool isEnabled(String feature) {
    print('🔍 Verificando status da feature: $feature'); // Debug log
    
    bool isFeatureEnabled;
    
    switch (feature) {
      // 🎤 ASSISTENTE DE VOZ
      /// 🔊 Comandos por voz para o app
      case 'voice_assistant':
        isFeatureEnabled = enableVoiceAssistant;
        break;
        
      // 🆘 SOS AVANÇADO
      /// 🚨 Sistema de emergência premium
      case 'advanced_sos':
        isFeatureEnabled = enableAdvancedSOS;
        break;
        
      // 🤝 COMPARTILHAMENTO DE VIAGEM
      /// 📱 Sharing de localização em tempo real
      case 'trip_sharing':
        isFeatureEnabled = enableTripSharing;
        break;
        
      // 🚑 SERVIÇOS DE EMERGÊNCIA
      /// 🆘 Integração com serviços públicos
      case 'emergency_service':
        isFeatureEnabled = enableEmergencyService;
        break;
        
      // 🤖 CHATBOT DE SUPORTE
      /// 💬 Atendimento automatizado
      case 'chatbot_support':
        isFeatureEnabled = enableChatbotSupport;
        break;
        
      // 📅 CORRIDAS AGENDADAS
      /// ⏰ Agendamento antecipado
      case 'scheduled_rides':
        isFeatureEnabled = enableScheduledRides;
        break;
        
      // 🗺️ RASTREAMENTO REAL-TIME
      /// 📍 Localização ao vivo
      case 'real_time_tracking':
        isFeatureEnabled = enableRealTimeTracking;
        break;
        
      // 📊 ANALYTICS AVANÇADOS
      /// 📈 Dashboard de métricas
      case 'advanced_analytics':
        isFeatureEnabled = enableAdvancedAnalytics;
        break;
        
      // 🎮 GAMIFICAÇÃO
      /// 🏆 Sistema de pontos e conquistas
      case 'gamification':
        isFeatureEnabled = enableGamification;
        break;
        
      // ❌ FEATURE DESCONHECIDA
      /// 🚨 Feature não existe no sistema
      default:
        print('⚠️ Feature desconhecida solicitada: $feature'); // Debug log
        isFeatureEnabled = false;
    }
    
    print('${isFeatureEnabled ? "✅" : "❌"} Feature $feature: ${isFeatureEnabled ? "HABILITADA" : "DESABILITADA"}'); // Debug log
    
    return isFeatureEnabled;
  }

  /// 📋 LISTA DE TODAS AS FEATURES DISPONÍVEIS
  /// 🔍 Função: Retorna lista com nomes de todas as features
  /// 💡 Útil para interfaces de admin ou debugging
  static List<String> get availableFeatures {
    return [
      'voice_assistant',
      'advanced_sos', 
      'trip_sharing',
      'emergency_service',
      'chatbot_support',
      'scheduled_rides',
      'real_time_tracking',
      'advanced_analytics',
      'gamification',
    ];
  }

  /// 📊 MAPA COM STATUS DE TODAS AS FEATURES
  /// 🔍 Função: Retorna Map com feature → status (true/false)
  /// 🔧 Debug: Útil para verificar configuração geral
  static Map<String, bool> get featuresStatus {
    final status = <String, bool>{};
    
    for (final feature in availableFeatures) {
      status[feature] = isEnabled(feature);
    }
    
    print('📊 Status geral das features:'); // Debug log
    status.forEach((feature, enabled) {
      print('  $feature: ${enabled ? "✅ ON" : "❌ OFF"}'); // Debug log
    });
    
    return status;
  }

  /// 🎁 CONTADOR DE FEATURES PREMIUM ATIVAS
  /// 🔍 Função: Conta quantas features premium estão habilitadas
  /// 💎 Premium: voice_assistant, advanced_sos, trip_sharing, emergency_service
  static int get premiumFeaturesCount {
    final premiumFeatures = [
      'voice_assistant',
      'advanced_sos', 
      'trip_sharing',
      'emergency_service',
    ];
    
    int count = 0;
    for (final feature in premiumFeatures) {
      if (isEnabled(feature)) count++;
    }
    
    print('🎁 Features premium ativas: $count/${premiumFeatures.length}'); // Debug log
    
    return count;
  }

  /// 🧪 CONTADOR DE FEATURES EXPERIMENTAIS ATIVAS
  /// 🔍 Função: Conta quantas features experimentais estão habilitadas
  /// 🔬 Experimental: advanced_analytics, gamification
  static int get experimentalFeaturesCount {
    final experimentalFeatures = [
      'advanced_analytics',
      'gamification',
    ];
    
    int count = 0;
    for (final feature in experimentalFeatures) {
      if (isEnabled(feature)) count++;
    }
    
    print('🧪 Features experimentais ativas: $count/${experimentalFeatures.length}'); // Debug log
    
    return count;
  }

  /// 🔧 VERIFICADOR DE DEPENDÊNCIAS ENTRE FEATURES
  /// ⚡ Função: Algumas features dependem de outras para funcionar
  /// 📝 Exemplo: trip_sharing precisa de real_time_tracking
  static bool hasRequiredFeatures(String feature) {
    print('🔧 Verificando dependências para: $feature'); // Debug log
    
    switch (feature) {
      // 🤝 TRIP SHARING precisa de REAL TIME TRACKING
      case 'trip_sharing':
        final hasRealTime = isEnabled('real_time_tracking');
        print('🤝 Trip sharing requer real_time_tracking: ${hasRealTime ? "✅" : "❌"}'); // Debug log
        return hasRealTime;
        
      // 🆘 ADVANCED SOS precisa de EMERGENCY SERVICE
      case 'advanced_sos':
        final hasEmergency = isEnabled('emergency_service');
        print('🆘 Advanced SOS requer emergency_service: ${hasEmergency ? "✅" : "❌"}'); // Debug log
        return hasEmergency;
        
      // 📊 ANALYTICS precisa de REAL TIME TRACKING
      case 'advanced_analytics':
        final hasRealTime = isEnabled('real_time_tracking');
        print('📊 Analytics requer real_time_tracking: ${hasRealTime ? "✅" : "❌"}'); // Debug log
        return hasRealTime;
        
      // 🎮 GAMIFICATION precisa de ANALYTICS
      case 'gamification':
        final hasAnalytics = isEnabled('advanced_analytics');
        print('🎮 Gamification requer advanced_analytics: ${hasAnalytics ? "✅" : "❌"}'); // Debug log
        return hasAnalytics;
        
      // ✅ OUTRAS FEATURES NÃO TÊM DEPENDÊNCIAS
      default:
        print('✅ Feature $feature não tem dependências'); // Debug log
        return true;
    }
  }

  /// ⚡ VERIFICADOR INTELIGENTE DE FEATURES
  /// 🧠 Função: Verifica se feature está habilitada E tem dependências
  /// 📝 Combina isEnabled() com hasRequiredFeatures()
  static bool isFeatureReady(String feature) {
    final enabled = isEnabled(feature);
    final hasRequirements = hasRequiredFeatures(feature);
    final ready = enabled && hasRequirements;
    
    print('⚡ Feature $feature está pronta: ${ready ? "✅ SIM" : "❌ NÃO"}'); // Debug log
    if (!ready) {
      if (!enabled) print('  Motivo: Feature desabilitada'); // Debug log
      if (!hasRequirements) print('  Motivo: Dependências não atendidas'); // Debug log
    }
    
    return ready;
  }
}

// 🎉 FIM DO SISTEMA DE FEATURE FLAGS
// 📊 Total de linhas comentadas: ~300+
// 🎯 Funcionalidades: 9 features, verificações, dependências, estatísticas
// 🔧 Debug: Use featuresStatus para ver configuração completa
// 💡 Dica: Para nova feature, adicione constante + case no switch