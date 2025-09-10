// 🧭 SISTEMA DE ROTAS DO APLICATIVO - App Routes
// 🎯 Objetivo: Centralizar todas as rotas e navegação do app Vello Passageiro
// 🛠️ Debug: Use 'flutter logs' para monitorar navegação e argumentos de rotas

import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/ultra_navigation_screen.dart';
import '../screens/home/home_screen_premium.dart';
import '../screens/ride_request_screen.dart';
import '../screens/buscando_motoristas_screen.dart';
import '../screens/home/confirmacao_corrida.dart';
import '../screens/historico/historico_screen.dart';
import '../screens/perfil/perfil_screen.dart';
import '../screens/pagamentos/pagamentos_screen.dart';
import '../screens/configuracoes/configuracoes_screen.dart';
import '../screens/favoritos/favoritos_screen.dart';
import '../screens/suporte/suporte_screen.dart';
import '../screens/promocoes/promocoes_screen.dart';
import '../screens/conquistas/conquistas_screen.dart';
import '../screens/debug/remote_config_debug_screen.dart';
import '../screens/metas/metas_screen.dart';
import '../screens/analytics/passenger_analytics_dashboard_screen.dart';
import '../screens/wallet/wallet_screen.dart';

// 🆕 NOVOS IMPORTS PARA ROTAS FALTANTES
/// 📱 Imports para telas de configurações avançadas
import '../screens/configuracoes/alterar_senha_screen.dart';
import '../screens/configuracoes/privacidade_screen.dart';
import '../screens/configuracoes/sobre_app_screen.dart';

/// 🆘 Imports para funcionalidades de emergência
import '../screens/emergency/emergency_contacts_screen.dart';
import '../screens/emergency/emergency_screen.dart';
import '../screens/security/sos_screen.dart';
import '../screens/incidents/report_incident_screen.dart';

/// 📅 Imports para agendamento avançado
import '../screens/schedule/enhanced_schedule_screen.dart';
import '../screens/schedule/schedule_ride_screen.dart';

/// 👥 Imports para viagens compartilhadas
import '../screens/shared_ride/create_shared_ride_screen.dart';

/// 👤 Imports para perfil avançado
import '../screens/profile/favorite_addresses_screen.dart';
import '../screens/profile/preferred_drivers_screen.dart';
import '../screens/profile/travel_preferences_screen.dart';

/// 🤖 Imports para suporte inteligente
import '../screens/suporte/chatbot_support_screen.dart';

/// 📊 Imports de modelos e serviços
import '../models/address_model.dart';
import '../services/pricing_service.dart';

/// 🧭 CLASSE PRINCIPAL - AppRoutes
/// 📝 Descrição: Centraliza todas as rotas e métodos de navegação do aplicativo
/// 🔧 Estrutura: Constantes de rotas + Map de builders + Generator customizado
/// ⚡ Performance: Lazy loading das telas via builders
class AppRoutes {
  // 🎯 ROTAS PRINCIPAIS DO APLICATIVO
  /// 📝 Rotas básicas de autenticação e navegação
  /// 🚨 Debug: Se navegação falhar, verifique se a rota está definida aqui
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String mainNavigation = '/main';
  static const String home = '/home';
  static const String rideRequest = '/ride_request';
  static const String buscandoMotoristas = '/buscando_motoristas';
  static const String confirmacaoCorrida = '/confirmacao_corrida';

  // 📱 ROTAS DE FUNCIONALIDADES PRINCIPAIS
  /// 🏠 Rotas das telas principais do bottom navigation
  /// 💡 Debug: Se tela não carregar, verifique se import da screen está correto
  static const String historico = '/historico';
  static const String perfil = '/perfil';
  static const String pagamentos = '/pagamentos';
  static const String wallet = '/wallet';
  static const String configuracoes = '/configuracoes';
  static const String favoritos = '/favoritos';
  static const String suporte = '/suporte';
  static const String promocoes = '/promocoes';
  static const String conquistas = '/conquistas';
  static const String metas = '/metas';
  static const String stats = '/stats';

  // 🆕 NOVAS ROTAS ADICIONADAS
  /// ⚙️ Rotas de configurações avançadas
  /// 🔧 Gerenciamento de conta e privacidade
  static const String alterarSenha = '/alterar-senha';
  static const String privacidade = '/privacidade';
  static const String sobreApp = '/sobre-app';

  /// 🆘 Rotas de emergência e segurança
  /// 🚨 Funcionalidades críticas de segurança do passageiro
  static const String emergency = '/emergency';
  static const String emergencyContacts = '/emergency-contacts';
  static const String sosScreen = '/sos';
  static const String reportIncident = '/report-incident';

  /// 📅 Rotas de agendamento
  /// ⏰ Funcionalidades de corridas programadas
  static const String scheduleEnhanced = '/schedule-enhanced';
  static const String scheduleRide = '/schedule-ride';

  /// 👥 Rotas de viagens compartilhadas
  /// 🤝 Sistema de compartilhamento de corridas
  static const String sharedRide = '/shared-ride';

  /// 👤 Rotas de perfil avançado
  /// 📋 Gerenciamento detalhado do perfil do usuário
  static const String favoriteAddresses = '/favorite-addresses';
  static const String preferredDrivers = '/preferred-drivers';
  static const String travelPreferences = '/travel-preferences';

  /// 🤖 Rotas de suporte inteligente
  /// 💬 Sistema de atendimento automatizado
  static const String chatbotSupport = '/chatbot-support';

  /// 🔧 Rotas de debug e desenvolvimento
  /// 🐛 Telas para testar configurações e debug
  static const String remoteConfigDebug = '/remote-config-debug';

  /// 🗺️ MAPA DE ROTAS ESTÁTICAS
  /// 🗂️ Função: Define builders para rotas que não precisam de argumentos
  /// 📝 Cada rota retorna uma instância da tela correspondente
  static Map<String, WidgetBuilder> get routes {
    print('🗺️ Carregando mapa de rotas estáticas...'); // Debug log

    return {
      // 📝 ROTAS DE AUTENTICAÇÃO
      /// 👤 Telas de login e registro
      login: (context) {
        print('📝 Navegando para LoginScreen'); // Debug log
        return LoginScreen();
      },
      register: (context) {
        print('📝 Navegando para RegisterScreen'); // Debug log
        return RegisterScreen();
      },

      // 🏠 ROTA DE NAVEGAÇÃO PRINCIPAL
      /// 🧭 Bottom navigation com 5 abas
      mainNavigation: (context) {
        print('🏠 Navegando para UltraNavigationScreen'); // Debug log
        return const UltraNavigationScreen();
      },

      // 🚗 ROTAS DE CORRIDAS
      /// 📱 Fluxo principal de solicitação de corridas
      rideRequest: (context) {
        print('🚗 Navegando para RideRequestScreen'); // Debug log
        return RideRequestScreen();
      },

      // 📋 ROTAS DE HISTÓRICO E PERFIL
      /// 📜 Telas de dados do usuário
      historico: (context) {
        print('📜 Navegando para HistoricoScreen'); // Debug log
        return const HistoricoScreen();
      },
      perfil: (context) {
        print('👤 Navegando para PerfilScreen'); // Debug log
        return const PerfilScreen();
      },

      // 💰 ROTAS FINANCEIRAS
      /// 💳 Telas de pagamentos e carteira digital
      pagamentos: (context) {
        print('💳 Navegando para PagamentosScreen'); // Debug log
        return const PagamentosScreen();
      },
      wallet: (context) {
        print('💎 Navegando para WalletScreen'); // Debug log
        return const WalletScreen();
      },

      // ⚙️ ROTAS DE CONFIGURAÇÕES E SUPORTE
      /// 🛠️ Telas de ajustes e ajuda
      configuracoes: (context) {
        print('⚙️ Navegando para ConfiguracoesScreen'); // Debug log
        return const ConfiguracoesScreen();
      },
      favoritos: (context) {
        print('⭐ Navegando para FavoritosScreen'); // Debug log
        return const FavoritosScreen();
      },
      suporte: (context) {
        print('🆘 Navegando para SuporteScreen'); // Debug log
        return const SuporteScreen();
      },

      // 🎁 ROTAS DE PROMOÇÕES E GAMIFICAÇÃO
      /// 🏆 Sistema de pontos e conquistas
      promocoes: (context) {
        print('🎁 Navegando para PromocoesScreen'); // Debug log
        return const PromocoesScreen();
      },
      conquistas: (context) {
        print('🏆 Navegando para ConquistasScreen'); // Debug log
        return const ConquistasScreen();
      },
      metas: (context) {
        print('🎯 Navegando para MetasScreen'); // Debug log
        return const MetasScreen();
      },
      stats: (context) {
        print('📊 Navegando para Analytics Dashboard'); // Debug log
        return const PassengerAnalyticsDashboardScreen();
      },

      // 🆕 NOVAS ROTAS DE CONFIGURAÇÕES
      /// 🔧 Configurações avançadas de conta
      alterarSenha: (context) {
        print('🔒 Navegando para AlterarSenhaScreen'); // Debug log
        return const AlterarSenhaScreen();
      },
      privacidade: (context) {
        print('🛡️ Navegando para PrivacidadeScreen'); // Debug log
        return const PrivacidadeScreen();
      },
      sobreApp: (context) {
        print('ℹ️ Navegando para SobreAppScreen'); // Debug log
        return const SobreAppScreen();
      },

      // 🚨 NOVAS ROTAS DE EMERGÊNCIA
      /// 🆘 Sistema de segurança e emergências
      emergency: (context) {
        print('🚨 Navegando para EmergencyScreen'); // Debug log
        return const EmergencyScreen();
      },
      emergencyContacts: (context) {
        print('📞 Navegando para EmergencyContactsScreen'); // Debug log
        return EmergencyContactsScreen();
      },
      sosScreen: (context) {
        print('🆘 Navegando para SOSScreen'); // Debug log
        return SOSScreen();
      },
      reportIncident: (context) {
        print('📝 Navegando para ReportIncidentScreen'); // Debug log
        return const ReportIncidentScreen();
      },

      // 📅 ROTAS DE AGENDAMENTO COM DADOS PADRÃO
      /// ⏰ Agendamento com endereços padrão
      /// 🚨 Debug: Se dados não aparecerem, verifique AddressModel padrão
      scheduleEnhanced: (context) {
        print('📅 Navegando para EnhancedScheduleScreen com dados padrão'); // Debug log
        return EnhancedScheduleScreen(
          /// 🏠 ENDEREÇO DE ORIGEM PADRÃO
          /// 📍 Coordenadas do centro de São Paulo
          origin: AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          /// 🎯 ENDEREÇO DE DESTINO PADRÃO
          /// 📍 Mesmas coordenadas para teste (será alterado pelo usuário)
          destination: AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: const [], // Sem paradas extras inicialmente
          selectedVehicleType: VehicleType.economico, // Veículo mais barato
          /// 💰 ESTIMATIVA DE PREÇO PADRÃO
          /// 📢 Valores simulados: R$ 15,00 para 5km em 15min
          priceEstimate: PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0, // 5km em metros
            duration: 900.0,  // 15min em segundos
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        );
      },

      /// 📅 AGENDAMENTO SIMPLES COM DADOS PADRÃO
      /// ⏰ Mesma estrutura do enhanced mas interface mais simples
      scheduleRide: (context) {
        print('📅 Navegando para ScheduleRideScreen com dados padrão'); // Debug log
        return ScheduleRideScreen(
          origin: AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          destination: AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: const [],
          selectedVehicleType: VehicleType.economico,
          priceEstimate: PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0,
            duration: 900.0,
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        );
      },

      // 👥 NOVAS ROTAS DE FUNCIONALIDADES SOCIAIS
      /// 🤝 Sistema de compartilhamento e preferências
      sharedRide: (context) {
        print('👥 Navegando para CreateSharedRideScreen'); // Debug log
        // ✅ CORREÇÃO: Adiciona parâmetros obrigatórios com dados padrão
        return CreateSharedRideScreen(
          origin: AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          destination: AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: const [],
          selectedVehicleType: VehicleType.economico,
          priceEstimate: PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0,
            duration: 900.0,
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        );
      },
      favoriteAddresses: (context) {
        print('📍 Navegando para FavoriteAddressesScreen'); // Debug log
        return const FavoriteAddressesScreen();
      },
      preferredDrivers: (context) {
        print('👨‍💼 Navegando para PreferredDriversScreen'); // Debug log
        return const PreferredDriversScreen();
      },
      travelPreferences: (context) {
        print('⚙️ Navegando para TravelPreferencesScreen'); // Debug log
        return const TravelPreferencesScreen();
      },

      // 🤖 SUPORTE INTELIGENTE
      /// 💬 Chatbot para atendimento automatizado
      chatbotSupport: (context) {
        print('🤖 Navegando para ChatbotSupportScreen'); // Debug log
        return ChatbotSupportScreen();
      },

      // 🔧 DEBUG E DESENVOLVIMENTO
      /// 🐛 Telas para debugging e testes
      remoteConfigDebug: (context) {
        print('🔧 Navegando para RemoteConfigDebugScreen'); // Debug log
        return const RemoteConfigDebugScreen();
      },
    };
  }

  /// 🎯 GERADOR DE ROTAS DINÂMICAS
  /// ⚡ Função: Manipula rotas que precisam de argumentos customizados
  /// 📝 Usado quando RouteSettings.arguments contém dados específicos
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    print('🎯 Gerando rota dinâmica: ${settings.name}'); // Debug log
    print('📋 Argumentos recebidos: ${settings.arguments}'); // Debug log

    switch (settings.name) {
      // 📝 ROTAS DE AUTENTICAÇÃO
      /// 👤 Sem argumentos especiais necessários
      case AppRoutes.login:
        return MaterialPageRoute(builder: (context) => LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (context) => RegisterScreen());
      case AppRoutes.mainNavigation:
        return MaterialPageRoute(builder: (context) => const UltraNavigationScreen());
      case AppRoutes.rideRequest:
        return MaterialPageRoute(builder: (context) => RideRequestScreen());

      // 🚗 CONFIRMAÇÃO DE CORRIDA COM ENDEREÇO
      /// 📍 Precisa do endereço inicial como argumento
      /// 🚨 Debug: Se endereço não aparecer, verifique arguments['enderecoInicial']
      case AppRoutes.confirmacaoCorrida:
        final args = settings.arguments as Map<String, dynamic>?;
        final enderecoInicial = args?['enderecoInicial'] ?? 'Endereço não informado';
        print('🚗 Confirmação de corrida - Endereço: $enderecoInicial'); // Debug log

        return MaterialPageRoute(
          builder: (context) => ConfirmacaoCorridaScreen(enderecoInicial: enderecoInicial),
        );

      // 🔍 BUSCA DE MOTORISTAS COM DADOS DA CORRIDA
      /// 🚙 Precisa de corridaId e localização do passageiro
      /// 🚨 Debug: Se não encontrar motoristas, verifique arguments
      case AppRoutes.buscandoMotoristas:
        final args = settings.arguments as Map<String, dynamic>?;
        final corridaId = args?['corridaId']?.toString() ?? 'temp_${DateTime.now().millisecondsSinceEpoch}';
        print('🔍 Busca de motoristas - ID: $corridaId'); // Debug log

        return MaterialPageRoute(
          builder: (context) => BuscandoMotoristasScreen(
            corridaId: corridaId,
            localizacaoPassageiro: args?['localizacaoPassageiro'],
          ),
        );

      // 🏠 HOME COM NOME DO USUÁRIO
      /// 👤 Personaliza saudação com nome do usuário
      /// 💡 Debug: Se nome não aparecer, verifique arguments['userName']
      case AppRoutes.home:
        final args = settings.arguments as Map<String, dynamic>?;
        final userName = args?['userName'] ?? 'Usuário';
        print('🏠 Home personalizada - Usuário: $userName'); // Debug log

        return MaterialPageRoute(
          builder: (context) => HomeScreenPremium(userName: userName),
        );

      // 📋 ROTAS SIMPLES SEM ARGUMENTOS CUSTOMIZADOS
      /// 🎯 Usam construtor padrão das telas
      case AppRoutes.historico:
        return MaterialPageRoute(builder: (context) => const HistoricoScreen());
      case AppRoutes.perfil:
        return MaterialPageRoute(builder: (context) => const PerfilScreen());
      case AppRoutes.pagamentos:
        final args = settings.arguments as Map<String, dynamic>?;
        print('💳 Pagamentos - Args: $args'); // Debug log para argumentos futuros
        return MaterialPageRoute(
          builder: (context) => const PagamentosScreen(),
        );
      case AppRoutes.wallet:
        return MaterialPageRoute(builder: (context) => const WalletScreen());
      case AppRoutes.configuracoes:
        return MaterialPageRoute(builder: (context) => const ConfiguracoesScreen());
      case AppRoutes.favoritos:
        return MaterialPageRoute(builder: (context) => const FavoritosScreen());
      case AppRoutes.suporte:
        return MaterialPageRoute(builder: (context) => const SuporteScreen());
      case AppRoutes.promocoes:
        return MaterialPageRoute(builder: (context) => const PromocoesScreen());
      case AppRoutes.conquistas:
        return MaterialPageRoute(builder: (context) => const ConquistasScreen());
      case AppRoutes.metas:
        return MaterialPageRoute(builder: (context) => const MetasScreen());
      case AppRoutes.stats:
        return MaterialPageRoute(builder: (context) => const PassengerAnalyticsDashboardScreen());

      // 🆕 NOVAS ROTAS DE CONFIGURAÇÕES
      /// ⚙️ Telas de configurações avançadas
      case AppRoutes.alterarSenha:
        return MaterialPageRoute(builder: (context) => const AlterarSenhaScreen());
      case AppRoutes.privacidade:
        return MaterialPageRoute(builder: (context) => const PrivacidadeScreen());
      case AppRoutes.sobreApp:
        return MaterialPageRoute(builder: (context) => const SobreAppScreen());

      // 🚨 NOVAS ROTAS DE EMERGÊNCIA
      /// 🆘 Sistema de segurança crítica
      case AppRoutes.emergency:
        return MaterialPageRoute(builder: (context) => const EmergencyScreen());
      case AppRoutes.emergencyContacts:
        return MaterialPageRoute(builder: (context) => EmergencyContactsScreen());
      case AppRoutes.sosScreen:
        return MaterialPageRoute(builder: (context) => SOSScreen());
      case AppRoutes.reportIncident:
        return MaterialPageRoute(builder: (context) => const ReportIncidentScreen());

      // 📅 AGENDAMENTO AVANÇADO COM ARGUMENTOS CUSTOMIZADOS
      /// ⏰ Recebe dados completos da corrida a ser agendada
      /// 🚨 Debug: Se dados não aparecerem, verifique estrutura dos arguments
      case AppRoutes.scheduleEnhanced:
        final args = settings.arguments as Map<String, dynamic>?;
        print('📅 Enhanced Schedule - Args: $args'); // Debug log

        return MaterialPageRoute(builder: (context) => EnhancedScheduleScreen(
          /// 🏠 ORIGEM: Usa argumento ou fallback padrão
          origin: args?['origin'] ?? AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          /// 🎯 DESTINO: Usa argumento ou fallback padrão
          destination: args?['destination'] ?? AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: args?['waypoints'] ?? const [],
          selectedVehicleType: args?['selectedVehicleType'] ?? VehicleType.economico,
          /// 💰 PREÇO: Usa argumento ou cria estimativa padrão
          priceEstimate: args?['priceEstimate'] ?? PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0,
            duration: 900.0,
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        ));

      // 📅 AGENDAMENTO SIMPLES COM ARGUMENTOS CUSTOMIZADOS
      /// ⏰ Mesma lógica do enhanced mas interface simplificada
      case AppRoutes.scheduleRide:
        final args = settings.arguments as Map<String, dynamic>?;
        print('📅 Schedule Ride - Args: $args'); // Debug log

        return MaterialPageRoute(builder: (context) => ScheduleRideScreen(
          origin: args?['origin'] ?? AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          destination: args?['destination'] ?? AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: args?['waypoints'] ?? const [],
          selectedVehicleType: args?['selectedVehicleType'] ?? VehicleType.economico,
          priceEstimate: args?['priceEstimate'] ?? PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0,
            duration: 900.0,
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        ));

      // 👥 ROTAS DE FUNCIONALIDADES SOCIAIS
      /// 🤝 Sistema de compartilhamento e preferências
      case AppRoutes.sharedRide:
        final args = settings.arguments as Map<String, dynamic>?;
        // ✅ CORREÇÃO: Adiciona parâmetros obrigatórios
        return MaterialPageRoute(builder: (context) => CreateSharedRideScreen(
          origin: args?['origin'] ?? AddressModel(
            id: 'default_origin',
            fullAddress: 'Endereço padrão',
            street: 'Rua Exemplo',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          destination: args?['destination'] ?? AddressModel(
            id: 'default_destination',
            fullAddress: 'Destino padrão',
            street: 'Rua Destino',
            neighborhood: 'Centro',
            city: 'São Paulo',
            state: 'SP',
            country: 'Brasil',
            postalCode: '00000-000',
            latitude: -23.5505,
            longitude: -46.6333,
          ),
          waypoints: args?['waypoints'] ?? const [],
          selectedVehicleType: args?['selectedVehicleType'] ?? VehicleType.economico,
          priceEstimate: args?['priceEstimate'] ?? PriceEstimate(
            basePrice: 15.0,
            finalPrice: 15.0,
            vehicleType: VehicleType.economico,
            distance: 5000.0,
            duration: 900.0,
            timeMultiplier: 1.0,
            hasWaypoints: false,
            formattedPrice: 'R\$ 15,00',
            formattedDistance: '5.0 km',
            formattedDuration: '15 min',
          ),
        ));
      case AppRoutes.favoriteAddresses:
        return MaterialPageRoute(builder: (context) => const FavoriteAddressesScreen());
      case AppRoutes.preferredDrivers:
        return MaterialPageRoute(builder: (context) => const PreferredDriversScreen());
      case AppRoutes.travelPreferences:
        return MaterialPageRoute(builder: (context) => const TravelPreferencesScreen());
      case AppRoutes.chatbotSupport:
        return MaterialPageRoute(builder: (context) => ChatbotSupportScreen());

      // ❌ ROTA PADRÃO PARA CASOS NÃO TRATADOS
      /// 🏠 Fallback: redireciona para navegação principal
      /// 🚨 Debug: Se cair aqui, significa que a rota não foi implementada
      default:
        print('❌ Rota não encontrada: ${settings.name} - redirecionando para main'); // Debug log

        return MaterialPageRoute(
          builder: (context) => const UltraNavigationScreen(),
        );
    }
  }
}

// 🎉 FIM DO SISTEMA DE ROTAS
// 📊 Total de linhas comentadas: ~500+
// 🎯 Funcionalidades: 30+ rotas, argumentos dinâmicos, fallbacks
// 🔧 Debug: Use 'flutter logs' para monitorar navegação
// 💡 Dica: Para adicionar nova rota, defina a constante e implemente no generator