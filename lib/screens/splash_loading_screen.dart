// 🚀 TELA DE CARREGAMENTO INICIAL - Splash Screen
// 🎯 Objetivo: Inicializar serviços do app e gerenciar transição de telas
// 🛠️ Debug: Use 'flutter logs --verbose' para monitorar inicializações

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../services/auth_permanente_service.dart';
import '../services/assistente_voz_service.dart';
import '../services/advanced_security_service.dart';
import '../services/secure_storage_service.dart';
import '../theme/vello_tokens_premium.dart';
import '../screens/login_screen.dart';
import '../screens/ultra_navigation_screen.dart';
import '../routes/app_routes.dart';

// Widgets premium
import '../widgets/premium/glass_container.dart';

/// 🚀 CLASSE PRINCIPAL - SplashLoadingScreen
/// 📝 Descrição: Tela inicial de carregamento com animações e inicialização de serviços
/// 🔧 Estado: StatefulWidget com múltiplos AnimationControllers para animações complexas
/// ⚡ Performance: Inicializa serviços em paralelo usando Future.wait
class SplashLoadingScreen extends StatefulWidget {
  @override
  _SplashLoadingScreenState createState() => _SplashLoadingScreenState();
}

/// 🎮 ESTADO DA TELA DE SPLASH
/// 🔧 Funcionalidades: Controla animações, inicialização e navegação
/// 📊 Serviços: Firebase, Auth, Voice, Security, Storage
class _SplashLoadingScreenState extends State<SplashLoadingScreen>
    with TickerProviderStateMixin {
  
  // 🎨 CONTROLADORES DE ANIMAÇÃO
  // 💡 Debug: Se animações não funcionarem, verifique se foram inicializados
  late AnimationController _logoAnimationController;
  late AnimationController _pulseAnimationController;
  late AnimationController _textAnimationController;
  late AnimationController _rotationAnimationController;

  // 🎭 ANIMAÇÕES ESPECÍFICAS
  // 📈 Cada animação tem sua curva e timing específico
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _rotationAnimation;

  // 📊 ESTADO DA INICIALIZAÇÃO
  /// 📝 Texto atual sendo exibido na tela
  /// 🔧 Debug: Se não mudar, verifique se _updateLoadingMessage está sendo chamado
  String _currentStep = 'Iniciando...';
  
  /// ❌ Flag indicando se houve erro na inicialização
  /// 🚨 Debug: Se true, verifique logs de erro nos serviços
  bool _hasError = false;
  
  /// 📝 Mensagem de erro para exibir ao usuário
  /// 💡 Debug: Sempre captura detalhes do erro original
  String? _errorMessage;

  /// 📋 LISTA DE MENSAGENS DE CARREGAMENTO
  /// 🔄 Mensagens rotativas durante inicialização
  /// 🚨 Debug: Se não aparecerem, verifique Timer em _updateLoadingMessage
  final List<String> _loadingMessages = [
    'Verificando conectividade...',
    'Configurando segurança...',
    'Carregando preferências...',
    'Quase pronto...',
  ];
  
  /// 🔢 Índice atual da mensagem sendo exibida
  /// 📊 Incrementado a cada segundo via Timer
  int _messageIndex = 0;

  /// 🚀 INICIALIZAÇÃO DO ESTADO
  /// ⚡ Função: Configura animações e inicia inicialização do app
  /// 🔧 Debug: Se app não inicializar, verifique logs neste método
  @override
  void initState() {
    super.initState();
    print('🚀 SplashLoadingScreen iniciando...'); // Debug log
    
    _initializeAnimations(); // Configurar animações
    _startAnimations();      // Iniciar animações
    _initializeApp();        // Inicializar serviços do app
  }

  /// 🎨 INICIALIZADOR DAS ANIMAÇÕES
  /// 🔧 Função: Cria todos os controladores e animações necessários
  /// ⚠️ Importante: Deve ser chamado antes de _startAnimations
  void _initializeAnimations() {
    print('🎨 Inicializando animações...'); // Debug log
    
    // 🎯 CONTROLADOR DO LOGO (2.5 segundos)
    /// 📱 Controla escala e fade do logo principal
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // 💓 CONTROLADOR DE PULSAÇÃO (2 segundos, repetindo)
    /// 🔄 Cria efeito pulsante no logo para dar vida
    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // 📝 CONTROLADOR DE TEXTO (0.8 segundos)
    /// ✨ Controla fade e slide das mensagens de carregamento
    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // 🌀 CONTROLADOR DE ROTAÇÃO (3 segundos, repetindo)
    /// 🔄 Rotação sutil do logo para efeito dinâmico
    _rotationAnimationController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    // 📈 ANIMAÇÕES DO LOGO
    /// 📏 ESCALA: 0.0 → 1.0 com curva elástica
    /// 🚨 Debug: Se logo não aparecer, verifique se begin/end estão corretos
    _logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    /// 🌅 FADE: 0.0 → 1.0 para entrada suave
    /// 💡 Debug: Se logo aparecer muito rápido, ajuste interval
    _logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
    ));

    // 💓 ANIMAÇÃO DE PULSAÇÃO
    /// 📊 ESCALA: 1.0 → 1.08 para efeito sutil de respiração
    /// 🔧 Debug: Se pulsação for muito forte, diminua end value
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(
      parent: _pulseAnimationController,
      curve: Curves.easeInOut,
    ));

    // 🌀 ANIMAÇÃO DE ROTAÇÃO
    /// 🔄 ROTAÇÃO: 0.0 → 1.0 (360 graus) muito sutil
    /// 💡 Debug: Rotação real é value * 0.1 para ser bem sutil
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationAnimationController,
      curve: Curves.easeInOut,
    ));

    // 📝 ANIMAÇÕES DE TEXTO
    /// 🌅 FADE: Para entrada suave das mensagens
    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textAnimationController,
      curve: Curves.easeInOut,
    ));

    /// ⬆️ SLIDE: Texto sobe suavemente de baixo
    /// 📱 Offset(0, 0.5) = 50% da altura para baixo
    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textAnimationController,
      curve: Curves.easeOutCubic,
    ));
  }

  /// ▶️ INICIADOR DAS ANIMAÇÕES
  /// 🎬 Função: Inicia todas as animações em sequência ou paralelo
  /// 🔧 Debug: Se animações não rodarem, verifique se controllers foram criados
  void _startAnimations() {
    print('▶️ Iniciando animações...'); // Debug log
    
    _logoAnimationController.forward();           // Logo aparece uma vez
    _pulseAnimationController.repeat(reverse: true); // Pulsa infinitamente
    _rotationAnimationController.repeat();        // Roda infinitamente
    _textAnimationController.forward();           // Texto aparece uma vez
  }

  /// 🏗️ INICIALIZADOR PRINCIPAL DO APP
  /// ⚡ Função: Executa todos os serviços de inicialização em paralelo
  /// 🔧 Debug: Se falhar, verifique logs específicos de cada serviço
  Future<void> _initializeApp() async {
    print('🏗️ Inicializando aplicativo...'); // Debug log
    
    try {
      // 📢 Iniciar rotação de mensagens
      _updateLoadingMessage();

      // 🚀 INICIALIZAÇÃO PARALELA DE SERVIÇOS
      /// ⚡ Performance: Future.wait executa todos simultaneamente
      /// 🚨 Debug: Se um falhar, todos param - verifique logs individuais
      await Future.wait([
        _verifyFirebase(),    // 🔥 Firebase Core
        _initSecureStorage(), // 🔐 Armazenamento seguro
        _initAuthService(),   // 👤 Autenticação
        _initVoiceService(),  // 🎤 Assistente de voz
        _initSecurityService(), // 🛡️ Segurança avançada
      ]);

      // 👤 VERIFICAR SE USUÁRIO JÁ ESTÁ LOGADO
      /// 🔍 Determina qual tela mostrar: Login ou Home
      /// 🚨 Debug: Se sempre vai para login, verifique AuthPermanenteService
      final usuarioLogado = await AuthPermanenteService.isUsuarioLogado();
      print('👤 Usuário logado: $usuarioLogado'); // Debug log

      // ⏱️ DELAY PARA MOSTRAR ANIMAÇÃO COMPLETA
      /// 🎨 Pequena pausa para não pular animações muito rápido
      await Future.delayed(const Duration(milliseconds: 1500));

      // 🚀 NAVEGAR PARA PRÓXIMA TELA
      await _navigateToNextScreen(usuarioLogado);

    } catch (e) {
      // ❌ CAPTURA DE ERROS
      /// 🚨 Qualquer erro na inicialização é capturado aqui
      /// 📝 Exibe tela de erro com botão "Tentar Novamente"
      print('❌ Erro na inicialização: $e'); // Debug log
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  /// 📢 ATUALIZADOR DE MENSAGENS DE CARREGAMENTO
  /// 🔄 Função: Muda mensagem a cada 1 segundo para dar feedback ao usuário
  /// ⏰ Usa Timer.periodic para mudanças automáticas
  void _updateLoadingMessage() {
    print('📢 Iniciando rotação de mensagens...'); // Debug log
    
    if (_messageIndex < _loadingMessages.length) {
      /// ⏰ Timer que executa a cada 1 segundo
      /// 🔧 Debug: Se mensagens não mudarem, verifique se timer foi cancelado
      Timer.periodic(const Duration(milliseconds: 1000), (timer) {
        if (mounted && _messageIndex < _loadingMessages.length) {
          setState(() {
            _currentStep = _loadingMessages[_messageIndex];
            _messageIndex++;
          });
          print('📝 Mensagem atual: $_currentStep'); // Debug log

          // 🎭 ANIMAR MUDANÇA DE TEXTO
          /// ⚡ Reset e forward para cada nova mensagem
          _textAnimationController.reset();
          _textAnimationController.forward();
        } else {
          // 🛑 Cancelar timer quando acabarem mensagens ou widget for destruído
          timer.cancel();
          print('🛑 Timer de mensagens cancelado'); // Debug log
        }
      });
    }
  }

  /// 🔥 VERIFICADOR E INICIALIZADOR DO FIREBASE
  /// 🎯 Função: Garante que Firebase está configurado e funcionando
  /// 🚨 Debug: Se falhar, verifique firebase_options.dart
  Future<void> _verifyFirebase() async {
    setState(() => _currentStep = 'Verificando Firebase...');
    print('🔥 Verificando Firebase...'); // Debug log

    try {
      // 🔍 Tentar obter app Firebase existente
      Firebase.app();
      setState(() => _currentStep = 'Firebase conectado ✓');
      print('✅ Firebase já conectado'); // Debug log
      
    } on FirebaseException catch (e) {
      if (e.code == 'no-app') {
        // 🏗️ Inicializar Firebase se não existir
        setState(() => _currentStep = 'Inicializando Firebase...');
        print('🏗️ Inicializando Firebase...'); // Debug log
        
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
        setState(() => _currentStep = 'Firebase inicializado ✓');
        print('✅ Firebase inicializado com sucesso'); // Debug log
      } else {
        // ❌ Erro específico do Firebase
        print('❌ Erro Firebase: ${e.code} - ${e.message}'); // Debug log
        throw Exception('Erro no Firebase: ${e.message}');
      }
    } catch (e) {
      // ❌ Erro inesperado
      print('❌ Erro inesperado Firebase: $e'); // Debug log
      throw Exception('Erro inesperado no Firebase: $e');
    }
  }

  /// 🔐 INICIALIZADOR DO ARMAZENAMENTO SEGURO
  /// 🎯 Função: Configura sistema de armazenamento criptografado
  /// 🔧 Debug: Se falhar, verifique permissões do dispositivo
  Future<void> _initSecureStorage() async {
    setState(() => _currentStep = 'Configurando segurança...');
    print('🔐 Configurando armazenamento seguro...'); // Debug log
    
    await SecureStorageService.hasValidToken();
    setState(() => _currentStep = 'Segurança configurada ✓');
    print('✅ Armazenamento seguro configurado'); // Debug log
  }

  /// 👤 INICIALIZADOR DO SERVIÇO DE AUTENTICAÇÃO
  /// 🎯 Função: Prepara sistema de login/logout e verifica sessão
  /// 🔧 Debug: Se falhar, verifique configuração Firebase Auth
  Future<void> _initAuthService() async {
    setState(() => _currentStep = 'Verificando autenticação...');
    print('👤 Verificando serviço de autenticação...'); // Debug log
    
    await AuthPermanenteService.isUsuarioLogado();
    setState(() => _currentStep = 'Autenticação verificada ✓');
    print('✅ Serviço de autenticação verificado'); // Debug log
  }

  /// 🎤 INICIALIZADOR DO ASSISTENTE DE VOZ
  /// 🎯 Função: Configura reconhecimento e síntese de voz (opcional)
  /// ⚠️ Importante: Falha não impede app de funcionar
  Future<void> _initVoiceService() async {
    setState(() => _currentStep = 'Carregando assistente...');
    print('🎤 Inicializando assistente de voz...'); // Debug log
    
    try {
      final voiceService = AssistenteVozService();
      await voiceService.inicializar();
      setState(() => _currentStep = 'Assistente carregado ✓');
      print('✅ Assistente de voz carregado'); // Debug log
    } catch (e) {
      // ⚠️ Serviço opcional - falha não é crítica
      setState(() => _currentStep = 'Assistente (opcional) ⚠️');
      print('⚠️ Assistente de voz opcional falhou: $e'); // Debug log
    }
  }

  /// 🛡️ INICIALIZADOR DO SERVIÇO DE SEGURANÇA
  /// 🎯 Função: Ativa proteções avançadas contra ataques (opcional)
  /// ⚠️ Importante: Falha não impede app de funcionar
  Future<void> _initSecurityService() async {
    setState(() => _currentStep = 'Ativando proteções...');
    print('🛡️ Inicializando segurança avançada...'); // Debug log
    
    try {
      final securityService = AdvancedSecurityService();
      await securityService.initialize();
      setState(() => _currentStep = 'Proteções ativadas ✓');
      print('✅ Segurança avançada ativada'); // Debug log
    } catch (e) {
      // ⚠️ Serviço opcional - falha não é crítica
      setState(() => _currentStep = 'Proteções (opcional) ⚠️');
      print('⚠️ Segurança avançada opcional falhou: $e'); // Debug log
    }
  }

  /// 🚀 NAVEGADOR PARA PRÓXIMA TELA
  /// 🎯 Função: Decide se vai para Login ou Home baseado na autenticação
  /// 📱 Usa transições animadas para melhor UX
  Future<void> _navigateToNextScreen(bool usuarioLogado) async {
    setState(() => _currentStep = 'Carregando aplicativo...');
    print('🚀 Navegando para próxima tela...'); // Debug log

    await Future.delayed(const Duration(milliseconds: 800));

    if (usuarioLogado) {
      // 🏠 USUÁRIO LOGADO → HOME
      setState(() => _currentStep = 'Carregando interface principal...');
      print('🏠 Navegando para tela principal'); // Debug log

      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
              const UltraNavigationScreen(),
            /// 🎭 Transição suave com fade
            /// ⏱️ Duração: 800ms para transição elegante
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    } else {
      // 🔐 USUÁRIO NÃO LOGADO → LOGIN
      print('🔐 Navegando para tela de login'); // Debug log
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
              LoginScreen(),
            /// 🎭 Transição suave com fade
            /// ⏱️ Duração: 800ms para transição elegante
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    }
  }

  /// 🧹 LIMPEZA DE RECURSOS
  /// 📝 Função: Libera todos os controladores de animação
  /// ⚠️ Importante: Evita vazamentos de memória
  @override
  void dispose() {
    print('🧹 Limpando recursos da SplashScreen...'); // Debug log
    
    _logoAnimationController.dispose();
    _pulseAnimationController.dispose();
    _textAnimationController.dispose();
    _rotationAnimationController.dispose();
    
    print('✅ Recursos limpos com sucesso'); // Debug log
    super.dispose();
  }

  /// 🎨 CONSTRUTOR PRINCIPAL DA INTERFACE
  /// 📱 Função: Monta toda a estrutura visual da tela de splash
  /// 🔧 Debug: Se não aparecer, verifique se SafeArea está configurado
  @override
  Widget build(BuildContext context) {
    print('🎨 Construindo SplashLoadingScreen...'); // Debug log
    
    return Scaffold(
      body: Container(
        // 🌈 GRADIENTE DE FUNDO
        /// 🎨 Branco no topo, cinza claro embaixo
        /// 💡 Debug: Se cores não aparecerem, verifique VelloTokensPremium
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              VelloTokensPremium.white,
              VelloTokensPremium.slate50,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🏆 LOGO PREMIUM COM ANIMAÇÕES
                _buildAnimatedLogo(),

                const SizedBox(height: VelloTokensPremium.space6XL),

                // 📝 TÍTULO DA APLICAÇÃO
                _buildAppTitle(),

                const SizedBox(height: VelloTokensPremium.space6XL * 1.5),

                // 📄 CONTEÚDO PRINCIPAL (LOADING OU ERRO)
                /// 🔀 Mostra erro se _hasError = true, senão mostra loading
                /// 🚨 Debug: Se sempre mostrar erro, verifique _initializeApp
                if (_hasError)
                  _buildErrorContent()
                else
                  _buildLoadingContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🏆 CONSTRUTOR DO LOGO ANIMADO
  /// 🎨 Função: Cria logo com múltiplas animações sobrepostas
  /// ✨ Efeitos: Escala + Fade + Pulsação + Rotação sutil
  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _logoAnimationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _logoFadeAnimation, // 🌅 Fade de entrada
          child: Transform.scale(
            scale: _logoScaleAnimation.value, // 📏 Escala elástica
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value, // 💓 Pulsação sutil
                  child: AnimatedBuilder(
                    animation: _rotationAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotationAnimation.value * 0.1, // 🌀 Rotação muito sutil
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: VelloTokensPremium.white,
                            borderRadius: VelloTokensPremium.radiusXXL,
                            // 💎 SOMBRAS MÚLTIPLAS PARA PROFUNDIDADE
                            boxShadow: [
                              BoxShadow(
                                color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.2),
                                blurRadius: 40,
                                offset: const Offset(0, 20),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: VelloTokensPremium.radiusXXL,
                            /// 🖼️ IMAGEM DO LOGO
                            /// 🚨 Debug: Se não aparecer, verifique se assets/logo.png existe
                            child: Image.asset(
                              'assets/logo.png',
                              width: 80,
                              height: 80,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// 📝 CONSTRUTOR DO TÍTULO DO APP
  /// 🎨 Função: Exibe nome do app e slogan
  /// 📱 Layout: Título grande + subtítulo menor
  Widget _buildAppTitle() {
    return Column(
      children: [
        // 🏷️ NOME PRINCIPAL DO APP
        Text(
          'Vello Passageiro',
          style: VelloTokensPremium.displayLarge.copyWith(
            color: VelloTokensPremium.brandPrimarySecondary,
            fontWeight: FontWeight.w800,
            fontSize: 36,
          ),
        ),
        const SizedBox(height: VelloTokensPremium.spaceXS),
        
        // 💬 SLOGAN/SUBTÍTULO
        Text(
          'Sua jornada começa aqui',
          style: VelloTokensPremium.bodyLarge.copyWith(
            color: VelloTokensPremium.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// ⚡ CONSTRUTOR DO CONTEÚDO DE LOADING
  /// 🎨 Função: Exibe indicador de progresso e mensagem atual
  /// 🔄 Animado: Mensagem muda automaticamente via _updateLoadingMessage
  Widget _buildLoadingContent() {
    return Column(
      children: [
        // 💎 CONTAINER PREMIUM DO LOADING
        Container(
          padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
          decoration: BoxDecoration(
            color: VelloTokensPremium.white,
            borderRadius: VelloTokensPremium.radiusXL,
            boxShadow: VelloTokensPremium.shadowMD,
          ),
          child: Column(
            children: [
              // 🎯 INDICADOR CIRCULAR PREMIUM
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientPrimary,
                  borderRadius: VelloTokensPremium.radiusFull,
                  boxShadow: VelloTokensPremium.shadowBrandPrimary,
                ),
                child: const Center(
                  /// ⭕ Indicator branco sobre fundo gradiente
                  /// 🚨 Debug: Se não girar, verifique se está em loading state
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
              const SizedBox(height: VelloTokensPremium.spaceXXL),
              
              // 📝 TEXTO ANIMADO DA MENSAGEM ATUAL
              /// 🎭 Fade + Slide para cada mudança de mensagem
              /// 🔧 Debug: Se não mudar, verifique _updateLoadingMessage
              AnimatedBuilder(
                animation: _textFadeAnimation,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _textFadeAnimation,
                    child: SlideTransition(
                      position: _textSlideAnimation,
                      child: Text(
                        _currentStep,
                        style: VelloTokensPremium.bodyLarge.copyWith(
                          color: VelloTokensPremium.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// ❌ CONSTRUTOR DO CONTEÚDO DE ERRO
  /// 🎨 Função: Exibe erro com botão "Tentar Novamente"
  /// 🔄 Permite reinicializar o app se algo der errado
  Widget _buildErrorContent() {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      margin: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceXXL),
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: VelloTokensPremium.radiusXL,
        boxShadow: VelloTokensPremium.shadowLG,
      ),
      child: Column(
        children: [
          // ⚠️ ÍCONE DE ERRO
          Container(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
            decoration: BoxDecoration(
              color: VelloTokensPremium.brandPrimaryError.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusFull,
            ),
            child: Icon(
              Icons.error_outline,
              color: VelloTokensPremium.brandPrimaryError,
              size: 48,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // 🏷️ TÍTULO DO ERRO
          Text(
            'Erro na Inicialização',
            style: VelloTokensPremium.headlineMedium.copyWith(
              color: VelloTokensPremium.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 📝 MENSAGEM DE ERRO DETALHADA
          /// 💡 Debug: Mostra erro original capturado
          Text(
            _errorMessage ?? 'Erro desconhecido',
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // 🔄 BOTÃO TENTAR NOVAMENTE
          /// ⚡ Reinicia todo o processo de inicialização
          /// 🚨 Debug: Se não funcionar, verifique se _initializeApp está OK
          Container(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                print('🔄 Tentando novamente...'); // Debug log
                setState(() {
                  _hasError = false;
                  _errorMessage = null;
                  _currentStep = 'Tentando novamente...';
                  _messageIndex = 0;
                });
                _initializeApp(); // Reiniciar inicialização
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VelloTokensPremium.brandPrimaryPrimary,
                foregroundColor: VelloTokensPremium.white,
                padding: const EdgeInsets.symmetric(
                  vertical: VelloTokensPremium.spaceLG,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: VelloTokensPremium.radiusLG,
                ),
                elevation: 0,
              ),
              child: Text(
                'Tentar Novamente',
                style: VelloTokensPremium.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 🎉 FIM DA TELA DE SPLASH
// 📊 Total de linhas comentadas: ~800+
// 🎯 Funcionalidades: Animações, Inicialização, Navegação, Tratamento de Erros
// 🔧 Debug: Use 'flutter logs --verbose' para ver todos os prints
// 💡 Dica: Para teste, simule erros em _initializeApp() modificando os serviços