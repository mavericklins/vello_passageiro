// Tela principal premium do aplicativo de transporte Vello
// Esta é a versão melhorada da HomeScreen com funcionalidades avançadas:
// - Mapa interativo com localização em tempo real
// - Rastreamento automático de posição
// - Sistema de compartilhamento de viagem
// - Interface premium com efeitos visuais
// - Integração com Firebase para dados em tempo real
// 
// CORREÇÕES APLICADAS:
// - Corrigido erro crítico do MapController (linha 246)
// - Melhorada verificação de inicialização do mapa
// - Implementados try-catch robustos para operações do mapa
// - Corrigida lógica de inicialização e timing

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/foundation.dart';

// Importação das telas de navegação
import '../configuracoes/configuracoes_screen.dart';
import '../historico/historico_screen.dart';
import '../login_screen.dart';
import '../perfil/perfil_screen.dart';
import '../ride_request_screen.dart';
import '../security/sos_screen.dart';

// Importação dos serviços
import '../../core/logger_service.dart';
import '../../services/auth_permanente_service.dart';
import '../../services/geolocation_service.dart';

// Importação dos widgets premium customizados
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/premium_welcome_banner.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';

// Outros widgets especializados
import '../../widgets/security/simple_trip_sharing.dart';
import '../../routes/app_routes.dart';

/// Classe principal da tela Home Premium
/// Esta é uma versão melhorada da HomeScreen com reload automático do mapa
/// Funcionalidades principais:
/// - Exibição de mapa interativo em tempo real
/// - Rastreamento contínuo da localização do usuário
/// - Sistema de auto-follow (seguir usuário no mapa)
/// - Compartilhamento de viagem em tempo real
/// - Interface premium com animações e efeitos glass
class HomeScreenPremium extends StatefulWidget {
  /// Nome do usuário logado - usado para personalizar a saudação
  final String userName;

  const HomeScreenPremium({Key? key, required this.userName}) : super(key: key);

  @override
  State<HomeScreenPremium> createState() => _HomeScreenPremiumState();
}

/// Estado interno da HomeScreenPremium
/// Implementa múltiplos mixins para funcionalidades avançadas:
/// - TickerProviderStateMixin: para animações com múltiplos controllers
/// - WidgetsBindingObserver: para detectar mudanças no ciclo de vida do app
class _HomeScreenPremiumState extends State<HomeScreenPremium>
    with TickerProviderStateMixin, WidgetsBindingObserver {

  /// Localização atual do usuário no mapa
  /// null enquanto a localização não foi obtida
  LatLng? currentLocation;

  /// Controlador do mapa para programaticamente mover e controlar a visualização
  late final MapController _mapController;

  /// Serviço de geolocalização para obter e rastrear a posição do usuário
  final GeolocationService _geoService = GeolocationService();

  /// Subscription do stream de posição para receber atualizações contínuas de localização
  StreamSubscription<Position>? _positionSubscription;

  /// Variáveis para controle do sistema de auto-follow (seguir usuário automaticamente)

  /// Indica se o usuário está interagindo com o mapa (tocando, arrastando, etc.)
  bool _isUserInteracting = false;

  /// Indica se o mapa deve seguir automaticamente a localização do usuário
  bool _followUser = true;

  /// Timer para resetar o estado de interação após um período sem tocar no mapa
  Timer? _userInteractionTimer;

  /// Variáveis para o sistema de compartilhamento de viagem

  /// ID da viagem compartilhada ativa, se houver
  String? _activeSharedTripId;

  /// Indica se existe uma viagem sendo compartilhada no momento
  bool _isTripShared = false;

  /// Controladores de animação para efeitos visuais

  /// Controlador principal para animações do mapa
  late AnimationController _mapAnimationController;

  /// Animação de fade-in do mapa quando carregado
  late Animation<double> _mapFadeAnimation;

  /// Variáveis de controle do sistema de reload do mapa

  /// Indica se o mapa foi completamente inicializado e está pronto para operações
  /// CORREÇÃO: Agora só é true quando o mapa está realmente pronto
  bool _isMapReady = false;

  /// Flag para indicar quando um reload de localização deve ser executado
  bool _shouldReloadLocation = false;

  /// CORREÇÃO: Indica se o widget FlutterMap foi renderizado pelo menos uma vez
  bool _isMapWidgetRendered = false;

  /// Método de inicialização do estado do widget
  /// Executado uma única vez quando o widget é criado
  @override
  void initState() {
    super.initState();

    // Registra este widget como observer para detectar mudanças no ciclo de vida do app
    // Permite reagir quando o app volta ao foco (resume) após estar em segundo plano
    WidgetsBinding.instance.addObserver(this);

    // Inicializa o controlador do mapa
    _mapController = MapController();

    // Configura o controlador de animação do mapa
    // Duração de 1 segundo com curve suave para efeito profissional
    _mapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this, // this funciona por causa do TickerProviderStateMixin
    );

    // Cria a animação de fade para o mapa aparecer suavemente
    _mapFadeAnimation = Tween<double>(
      begin: 0.0, // Invisível
      end: 1.0,   // Totalmente visível
    ).animate(CurvedAnimation(
      parent: _mapAnimationController,
      curve: Curves.easeInOut, // Suavização profissional
    ));

    // CORREÇÃO: Aguarda o build ser concluído antes de inicializar o mapa
    // Evita erros de tentar acessar contexto antes do widget estar pronto
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMapSafely();
    });
  }

  /// CORREÇÃO: Método seguro para inicializar o mapa
  /// Aguarda que o widget seja completamente renderizado antes de inicializar
  Future<void> _initializeMapSafely() async {
    print('🗺️ Inicializando mapa de forma segura...'); // Log de debug
    
    try {
      // Primeiro obtém a localização
      await _getCurrentLocation();
      
      // Verifica viagem compartilhada
      await _checkActiveSharedTrip();
      
      // Aguarda um frame extra para garantir que o mapa esteja renderizado
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Só inicia o tracking após ter certeza que tudo está pronto
      if (mounted) {
        await _startLocationTrackingSafely();
      }
    } catch (e) {
      print('⚠️ Erro na inicialização segura do mapa: $e');
      LoggerService.error('Erro na inicialização do mapa: $e', context: 'HomeScreenPremium');
    }
  }

  /// Observer que detecta mudanças no ciclo de vida do aplicativo
  /// Executado automaticamente pelo sistema quando o estado do app muda
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Quando o app volta ao foco após estar em segundo plano
    if (state == AppLifecycleState.resumed && mounted) {
      print('🔄 App voltou ao foco, recarregando mapa...'); // Debug
      _reloadMapDataSafely(); // Recarrega dados do mapa de forma segura
    }
  }

  /// Método público para forçar um reload do mapa
  /// Pode ser chamado por outros widgets ou pela navegação
  void reloadMap() {
    if (mounted) { // Verifica se o widget ainda está na árvore
      print('🔄 Reload forçado do mapa...'); // Debug
      _reloadMapDataSafely();
    }
  }

  /// CORREÇÃO: Método interno que executa o reload completo dos dados do mapa de forma segura
  /// Reinicia todos os serviços de localização e atualiza a visualização
  Future<void> _reloadMapDataSafely() async {
    try {
      // Ativa flag de reload para centralizar mapa após obter nova localização
      _shouldReloadLocation = true;

      // Para o stream atual de posição para evitar múltiplos listeners
      await _positionSubscription?.cancel();

      // Reinicia o sistema de rastreamento de localização de forma segura
      await _startLocationTrackingSafely();

      // Obtém uma nova localização atual
      await _getCurrentLocation();

      // Reinicia a animação se ela não estiver completa
      if (!_mapAnimationController.isCompleted) {
        _mapAnimationController.forward();
      }

      // Desativa a flag de reload
      _shouldReloadLocation = false;
    } catch (e) {
      print('⚠️ Erro no reload seguro do mapa: $e');
      LoggerService.error('Erro no reload do mapa: $e', context: 'HomeScreenPremium');
    }
  }

  /// Método de limpeza executado quando o widget é destruído
  /// Remove todos os listeners e libera recursos para evitar vazamentos de memória
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);  // Remove observer do ciclo de vida
    _positionSubscription?.cancel();               // Cancela subscription de localização
    _userInteractionTimer?.cancel();               // Cancela timer de interação
    _geoService.dispose();                         // Libera recursos do serviço de geo
    _mapAnimationController.dispose();             // Libera controlador de animação
    super.dispose();
  }

  /// CORREÇÃO: Inicia o rastreamento contínuo da localização do usuário de forma segura
  /// Cria um stream que atualiza a posição em tempo real
  Future<void> _startLocationTrackingSafely() async {
    try {
      // Verifica e solicita permissões de localização se necessário
      final hasPermission = await _geoService.checkAndRequestPermissions();
      if (!hasPermission) return; // Sai se não tiver permissão

      print('📍 Iniciando tracking de localização de forma segura...'); // Debug

      // Cria subscription do stream de posição
      _positionSubscription = _geoService.positionStream.listen(
        (Position position) {
          // Converte Position para LatLng usado pelo mapa
          final newLocation = LatLng(position.latitude, position.longitude);

          // Atualiza estado apenas se o widget ainda estiver montado
          if (mounted) {
            setState(() {
              currentLocation = newLocation;
            });

            // CORREÇÃO: Sistema de auto-follow com verificações robustas
            _handleAutoFollowSafely(newLocation);

            // Inicia animação de fade-in quando localização estiver disponível
            if (!_mapAnimationController.isCompleted) {
              _mapAnimationController.forward();
            }

            print('📍 Nova localização: ${newLocation.latitude}, ${newLocation.longitude}'); // Debug
          }
        },
        onError: (error) {
          // Log de erro sem quebrar a aplicação
          LoggerService.info('Erro no stream de localização: $error', context: 'HomeScreenPremium');
        },
      );
    } catch (e) {
      print('⚠️ Erro ao iniciar tracking seguro: $e');
      LoggerService.error('Erro ao iniciar tracking de localização: $e', context: 'HomeScreenPremium');
    }
  }

  /// CORREÇÃO: Método seguro para lidar com auto-follow
  /// Verifica se o mapa está pronto antes de tentar mover
  void _handleAutoFollowSafely(LatLng newLocation) {
    // Só executa auto-follow se todas as condições forem atendidas
    if (_isMapReady && 
        _isMapWidgetRendered && 
        _followUser && 
        !_isUserInteracting) {
      
      try {
        // CORREÇÃO: Verifica se o camera está disponível antes de usar
        if (_mapController.camera != null) {
          // Move o mapa para a nova posição mantendo o zoom atual
          _mapController.move(newLocation, _mapController.camera.zoom);
        } else {
          print('⚠️ Camera do mapa ainda não está disponível');
        }
      } catch (e) {
        print('⚠️ Erro ao mover mapa no auto-follow: $e'); // Debug - não é crítico
        // Não re-throw para não quebrar o app
      }
    }
  }

  /// CORREÇÃO: Callback executado quando o mapa está pronto para operações
  /// Este é o momento seguro para marcar o mapa como inicializado
  void _onMapReady() {
    print('✅ Mapa está pronto para operações');
    if (mounted) {
      setState(() {
        _isMapReady = true;
        _isMapWidgetRendered = true;
      });
    }
  }

  /// Manipula eventos de interação do usuário com o mapa
  /// Executado quando o usuário toca, arrasta ou interage com o mapa
  void _onUserInteraction() {
    // Marca que o usuário está interagindo e desabilita auto-follow
    if (!_isUserInteracting) {
      setState(() {
        _isUserInteracting = true;
        _followUser = false; // Para de seguir automaticamente
      });
    }

    // Reseta o timer a cada nova interação
    _userInteractionTimer?.cancel();
    _userInteractionTimer = Timer(const Duration(seconds: 10), () {
      // Após 10 segundos sem interação, permite auto-follow novamente
      if (mounted) {
        setState(() {
          _isUserInteracting = false;
        });
      }
    });
  }

  /// CORREÇÃO: Ativa o modo de auto-follow do usuário no mapa de forma segura
  /// Executado quando o usuário toca no botão de centralizar
  void _ativarAutoFollowSafely() {
    setState(() {
      _followUser = true;
      _isUserInteracting = false;
    });

    // CORREÇÃO: Centraliza imediatamente no usuário se houver localização e mapa estiver pronto
    if (currentLocation != null && _isMapReady && _isMapWidgetRendered) {
      try {
        if (_mapController.camera != null) {
          _mapController.move(currentLocation!, 16); // Zoom 16 para visão detalhada
        }
      } catch (e) {
        print('⚠️ Erro ao centralizar mapa: $e'); // Debug - não é crítico
      }
    }

    // Cancela timer de interação
    _userInteractionTimer?.cancel();
  }

  /// Obtém a localização atual do usuário uma única vez
  /// Usado para localização inicial e reloads manuais
  Future<void> _getCurrentLocation() async {
    print('📍 Obtendo localização atual...'); // Debug

    try {
      // Verifica se o serviço de localização está habilitado no device
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Serviço de localização desabilitado'); // Debug
        return;
      }

      // Verifica permissões de localização
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Solicita permissão se não foi concedida
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          print('❌ Permissão de localização negada'); // Debug
          return;
        }
      }

      // Obtém posição atual com alta precisão
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        final newLocation = LatLng(position.latitude, position.longitude);
        setState(() {
          currentLocation = newLocation;
        });

        // CORREÇÃO: Se é um reload, centraliza o mapa na nova localização de forma segura
        if (_shouldReloadLocation && currentLocation != null && _isMapReady && _isMapWidgetRendered) {
          try {
            if (_mapController.camera != null) {
              _mapController.move(newLocation, 16);
              print('🗺️ Mapa centralizado na nova localização'); // Debug
            }
          } catch (e) {
            print('⚠️ Erro ao centralizar mapa no reload: $e'); // Debug
          }
        }
      }
    } catch (e) {
      print('❌ Erro ao obter localização: $e'); // Debug
      LoggerService.error('Erro ao obter localização: $e', context: 'HomeScreenPremium');
    }
  }

  /// CORREÇÃO: Centraliza o mapa na localização atual do usuário de forma segura
  /// Executado quando o usuário toca no botão de centralizar
  void _centralizarMapaSafely() {
    _ativarAutoFollowSafely();
  }

  /// Navega para a tela de confirmação de corrida
  /// Executado quando o usuário quer solicitar uma corrida
  void _navegarParaConfirmacao() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RideRequestScreen(
          initialDestination: '', // Destino vazio para o usuário preencher
        ),
      ),
    );
  }

  /// Verifica se existe alguma viagem compartilhada ativa no Firebase
  /// Executado na inicialização para recuperar estado de compartilhamento
  Future<void> _checkActiveSharedTrip() async {
    // Por enquanto apenas reseta o estado
    // Em implementação real, consultaria o Firebase para verificar viagens ativas
    setState(() {
      _isTripShared = false;
    });
  }

  /// Ativa o modo SOS de emergência
  /// Navega para a tela de SOS quando o botão de emergência é pressionado
  void _activateSOS() {
    Navigator.pushNamed(context, AppRoutes.sosScreen);
  }

  /// Exibe dialog informando que localização é necessária para compartilhar viagem
  /// Executado quando o usuário tenta compartilhar sem ter localização
  void _showLocationRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLG,
        ),
        title: Row(
          children: [
            Icon(
              Icons.location_off,
              color: VelloTokensPremium.brandPrimaryWarning,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Localização Necessária',
              style: VelloTokensPremium.headlineSmall,
            ),
          ],
        ),
        content: Text(
          'Para compartilhar sua viagem, precisamos da sua localização atual. '
          'Aguarde enquanto obtemos sua posição.',
          style: VelloTokensPremium.bodyMedium,
        ),
        actions: [
          PremiumButton(
            text: 'OK',
            variant: ButtonVariant.outline,
            size: ButtonSize.small,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  /// Para o compartilhamento de viagem ativo
  /// Executado quando o usuário decide parar de compartilhar sua localização
  Future<void> _stopTripSharing() async {
    setState(() {
      _activeSharedTripId = null;
      _isTripShared = false;
    });

    // Mostra confirmação de que o compartilhamento foi finalizado
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Compartilhamento finalizado'),
        backgroundColor: VelloTokensPremium.brandPrimarySuccess,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusLG,
        ),
      ),
    );
  }

  /// Método build - constrói a interface visual da tela
  /// Executado toda vez que setState() é chamado ou quando há mudanças
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Cor de fundo secundária da identidade visual
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      extendBodyBehindAppBar: false,

      // App Bar Premium customizada com ações e logo
      appBar: PremiumAppBar(
        title: const VelloLogo(), // Logo da Vello
        centerTitle: false,
        actions: [
          // Botão de reload do mapa (apenas em modo debug)
          if (kDebugMode)
            PremiumAppBarAction(
              icon: Icons.refresh,
              tooltip: 'Recarregar Mapa',
              backgroundColor: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
              foregroundColor: VelloTokensPremium.brandPrimarySecondary,
              onPressed: () {
                print('🔄 Reload manual do mapa'); // Debug
                _reloadMapDataSafely();
              },
            ),
          // Botão de perfil
          PremiumAppBarAction(
            icon: Icons.person,
            tooltip: 'Perfil',
            backgroundColor: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.1),
            foregroundColor: VelloTokensPremium.brandPrimaryPrimary,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => PerfilScreen()),
              );
            },
          ),
          // Botão de histórico
          PremiumAppBarAction(
            icon: Icons.history,
            tooltip: 'Histórico',
            backgroundColor: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
            foregroundColor: VelloTokensPremium.brandPrimarySecondary,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => HistoricoScreen()),
              );
            },
          ),
          // Botão de configurações
          PremiumAppBarAction(
            icon: Icons.settings,
            tooltip: 'Configurações',
            backgroundColor: VelloTokensPremium.slate200,
            foregroundColor: VelloTokensPremium.slate600,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => ConfiguracoesScreen()),
              );
            },
          ),
          // Menu dropdown com opção de logout
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: Icon(
                Icons.more_vert,
                color: VelloTokensPremium.brandPrimaryError,
                size: 20,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: VelloTokensPremium.radiusLG,
            ),
            onSelected: (value) async {
              if (value == 'sair') {
                // Executa logout e navega para tela de login
                await AuthPermanenteService.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'sair',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: VelloTokensPremium.brandPrimaryError,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sair',
                      style: VelloTokensPremium.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      // Botão SOS flutuante para emergências
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              VelloTokensPremium.brandPrimaryError,
              VelloTokensPremiumExtension.darken(VelloTokensPremium.brandPrimaryError, 0.2),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: VelloTokensPremium.brandPrimaryError.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _activateSOS,
          backgroundColor: Colors.transparent,
          foregroundColor: VelloTokensPremium.white,
          elevation: 0,
          tooltip: 'Emergência SOS',
          child: const Icon(
            Icons.emergency,
            size: 22,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniEndFloat,

      // Corpo principal da tela com stack de elementos sobrepostos
      body: Stack(
        children: [
          Column(
            children: [
              // Banner de boas-vindas premium
              PremiumWelcomeBanner(
                userName: widget.userName,
                onTap: _navegarParaConfirmacao,
              ),

              // Container do mapa - ocupa o espaço restante da tela
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: VelloTokensPremium.spaceLG,
                  ),
                  child: currentLocation == null
                      ? _buildLoadingState()      // Mostra loading se não tem localização
                      : _buildMapContainer(),     // Mostra mapa se tem localização
                ),
              ),
            ],
          ),

          // Botão de centralizar mapa (aparece quando usuário não está sendo seguido)
          if (currentLocation != null && !_followUser)
            Positioned(
              right: VelloTokensPremium.spaceLG,
              bottom: 150,
              child: GlassContainer(
                intensity: GlassIntensity.medium,
                borderRadius: VelloTokensPremium.radiusFull,
                child: IconButton(
                  onPressed: _centralizarMapaSafely, // CORREÇÃO: Método seguro
                  icon: Icon(
                    Icons.my_location,
                    color: VelloTokensPremium.brandPrimarySecondary,
                    size: 20,
                  ),
                  padding: const EdgeInsets.all(10),
                ),
              ),
            ),

          // Widget de compartilhamento de viagem (aparece quando viagem está sendo compartilhada)
          if (_isTripShared && currentLocation != null)
            Positioned(
              top: VelloTokensPremium.spaceLG,
              left: VelloTokensPremium.spaceLG,
              right: VelloTokensPremium.spaceLG,
              child: SimpleTripSharing(),
            ),

          // Widget de status de corrida ativa
          _buildRideStatusWidget(),
        ],
      ),
    );
  }

  /// Constrói o estado de loading enquanto localização está sendo obtida
  /// Exibido quando currentLocation é null
  Widget _buildLoadingState() {
    return Center(
      child: GlassContainer(
        padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container com gradiente para o indicador de loading
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: VelloTokensPremium.gradientPrimary,
                borderRadius: VelloTokensPremium.radiusXL,
                boxShadow: VelloTokensPremium.shadowBrandPrimary,
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: VelloTokensPremium.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: VelloTokensPremium.spaceLG),
            Text(
              'Obtendo sua localização...',
              style: VelloTokensPremium.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            // Botão para tentar obter localização novamente
            const SizedBox(height: VelloTokensPremium.spaceMD),
            PremiumButton(
              text: 'Tentar Novamente',
              variant: ButtonVariant.outline,
              size: ButtonSize.small,
              onPressed: _reloadMapDataSafely, // CORREÇÃO: Método seguro
            ),
          ],
        ),
      ),
    );
  }

  /// CORREÇÃO: Constrói o container do mapa com animação de fade-in e callback de ready
  /// Exibido quando currentLocation não é null
  Widget _buildMapContainer() {
    return AnimatedBuilder(
      animation: _mapFadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _mapFadeAnimation.value, // Controla transparência da animação
          child: GlassContainer(
            intensity: GlassIntensity.light,
            borderRadius: VelloTokensPremium.radiusXL,
            child: ClipRRect(
              borderRadius: VelloTokensPremium.radiusXL,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  // Centro inicial do mapa - localização atual ou São Paulo como fallback
                  initialCenter: currentLocation ?? const LatLng(-23.5505, -46.6333),
                  initialZoom: 16,
                  minZoom: 12.0,
                  // CORREÇÃO: Callback executado quando o mapa está pronto
                  onMapReady: _onMapReady,
                  // Eventos de interação do usuário com o mapa
                  onTap: (_, __) => _onUserInteraction(),
                  onSecondaryTap: (_, __) => _onUserInteraction(),
                  onLongPress: (_, __) => _onUserInteraction(),
                  onPositionChanged: (_, bool hasGesture) {
                    if (hasGesture) {
                      _onUserInteraction(); // Detecta quando usuário arrasta o mapa
                    }
                  },
                ),
                children: [
                  // Camada de tiles do mapa (imagens do OpenStreetMap)
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.vello.passenger',
                  ),
                  // Camada de marcadores (localização do usuário)
                  MarkerLayer(
                    markers: [
                      if (currentLocation != null)
                        Marker(
                          point: currentLocation!,
                          width: 60,
                          height: 60,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: VelloTokensPremium.gradientPrimary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: VelloTokensPremium.white,
                                width: 3,
                              ),
                              boxShadow: VelloTokensPremium.shadowBrandPrimary,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: VelloTokensPremium.white,
                              size: 24,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Constrói o widget de status da corrida quando há uma corrida ativa
  /// Conecta ao Firebase para mostrar informações em tempo real
  Widget _buildRideStatusWidget() {
    return Positioned(
      bottom: 100,
      left: VelloTokensPremium.spaceLG,
      right: VelloTokensPremium.spaceLG,
      child: StreamBuilder<QuerySnapshot>(
        // Stream que escuta corridas ativas do usuário no Firebase
        stream: FirebaseFirestore.instance
            .collection('corridas')
            .where('passageiroId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .where('status', whereIn: ['aceita', 'em_andamento'])
            .snapshots(),
        builder: (context, snapshot) {
          // Se não há dados ou nenhuma corrida ativa, não mostra nada
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const SizedBox.shrink();
          }

          // Obtém dados da primeira corrida ativa encontrada
          final corrida = snapshot.data!.docs.first.data() as Map<String, dynamic>;
          final nomeMotorista = corrida['nomeMotorista'] ?? 'Motorista';
          final placaVeiculo = corrida['placaVeiculo'] ?? 'ABC-1234';
          final tempoEstimado = '5 min';  // Seria calculado dinamicamente
          final distancia = '1.2 km';    // Seria calculado dinamicamente

          // Retorna container com informações da corrida ativa
          return GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
            child: Column(
              children: [
                Row(
                  children: [
                    // Ícone do táxi
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: VelloTokensPremium.gradientPrimary,
                        borderRadius: VelloTokensPremium.radiusMD,
                        boxShadow: VelloTokensPremium.shadowSM,
                      ),
                      child: const Icon(
                        Icons.local_taxi,
                        color: VelloTokensPremium.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceLG),
                    // Informações do motorista
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Motorista a caminho',
                            style: VelloTokensPremium.headlineSmall,
                          ),
                          Text(
                            '$nomeMotorista • $placaVeiculo',
                            style: VelloTokensPremium.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    // Badge com tempo estimado
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VelloTokensPremium.spaceSM,
                        vertical: VelloTokensPremium.spaceXS,
                      ),
                      decoration: BoxDecoration(
                        color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.1),
                        borderRadius: VelloTokensPremium.radiusMD,
                        border: Border.all(
                          color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        tempoEstimado,
                        style: VelloTokensPremium.labelMedium.copyWith(
                          color: VelloTokensPremium.brandPrimarySuccess,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: VelloTokensPremium.spaceLG),
                Row(
                  children: [
                    // Informação de distância
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.straighten,
                            size: 16,
                            color: VelloTokensPremium.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Distância: $distancia',
                            style: VelloTokensPremium.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    // Botão para ligar para o motorista
                    PremiumButton(
                      text: 'Ligar',
                      icon: Icons.phone,
                      variant: ButtonVariant.success,
                      size: ButtonSize.small,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Ligando para $nomeMotorista...'),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: VelloTokensPremium.radiusLG,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}