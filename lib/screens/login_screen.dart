import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/strings.dart';
import '../services/secure_storage_service.dart';
import '../theme/vello_tokens_premium.dart';
import '../utils/validators.dart';
import '../core/error_handler.dart';
import '../core/logger_service.dart';
import '../routes/app_routes.dart';

// Widgets premium
import '../widgets/premium/premium_button.dart';
import '../widgets/premium/glass_container.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  // Animações
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _logoController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoRotationAnimation;

  @override
  void initState() {
    super.initState();
    
    // Inicializar animações
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));

    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _logoRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeInOut,
    ));

    // Iniciar animações
    _fadeController.forward();
    _slideController.forward();
    _logoController.repeat();
    
    _carregarCredenciaisSalvas();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _logoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _carregarCredenciaisSalvas() async {
    try {
      final rememberMeData = await SecureStorageService.getRememberMeData();
      final emailSalvo = rememberMeData['email'];
      final rememberMe = rememberMeData['rememberMe'] == 'true';

      if (rememberMe && emailSalvo != null) {
        setState(() {
          _emailController.text = emailSalvo;
          _rememberMe = true;
        });
        LoggerService.info('📧 Email carregado do armazenamento seguro: $emailSalvo', context: 'LoginScreen');
      }
    } catch (e) {
      LoggerService.warning('⚠️ Erro ao carregar credenciais: $e', context: 'LoginScreen');
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      LoggerService.info('🔐 Iniciando login para: ${_emailController.text}', context: 'LoginScreen');

      final sanitizedEmail = Validators.sanitizeEmail(_emailController.text);
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: sanitizedEmail,
        password: _passwordController.text,
      );

      if (credential.user != null) {
        LoggerService.success('✅ Login bem-sucedido: ${credential.user!.email}', context: 'LoginScreen');

        await _salvarDadosSegurosPosLogin(credential.user!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.loginRealizadoSucesso),
              backgroundColor: VelloTokensPremium.brandPrimarySuccess,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: VelloTokensPremium.radiusLG,
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }

        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.mainNavigation);
        }
      }

    } on FirebaseAuthException catch (e) {
      String mensagemErro;

      switch (e.code) {
        case 'user-not-found':
          mensagemErro = AppStrings.erroUsuarioNaoEncontrado;
          break;
        case 'wrong-password':
          mensagemErro = AppStrings.erroSenhaIncorreta;
          break;
        case 'invalid-email':
          mensagemErro = AppStrings.erroEmailInvalido;
          break;
        case 'user-disabled':
          mensagemErro = AppStrings.erroContaDesabilitada;
          break;
        case 'too-many-requests':
          mensagemErro = AppStrings.erroMuitasTentativas;
          break;
        default:
          mensagemErro = 'Erro no login: ${e.message}';
      }

      LoggerService.error('❌ Erro de autenticação: ${e.code} - $mensagemErro', context: 'LoginScreen', error: e);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensagemErro),
            backgroundColor: VelloTokensPremium.brandPrimaryError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: VelloTokensPremium.radiusLG,
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }

    } catch (e) {
      LoggerService.error('❌ Erro inesperado no login: $e', context: 'LoginScreen');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.erroInesperado),
            backgroundColor: VelloTokensPremium.brandPrimaryError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: VelloTokensPremium.radiusLG,
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _salvarDadosSegurosPosLogin(User user) async {
    try {
      await SecureStorageService.saveAuthToken(user.uid);
      await SecureStorageService.saveRememberMeData(
        _emailController.text.trim(), 
        _rememberMe
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _emailController.text.trim());
      await prefs.setBool('user_logged_in', true);
      await prefs.setString('ultimo_login', DateTime.now().toIso8601String());

      LoggerService.info('🔐 Dados seguros salvos - Token: ✓, Email: ✓, Sem senha em texto plano', context: 'LoginScreen');

    } catch (e) {
      LoggerService.warning('⚠️ Erro ao salvar dados seguros: $e', context: 'LoginScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VelloTokensPremium.white,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: VelloTokensPremium.space6XL),

                      // Logo Premium
                      _buildLogo(),

                      const SizedBox(height: VelloTokensPremium.space5XL),

                      // Card de Login Premium
                      _buildLoginCard(),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // Link para registro
                      _buildRegisterLink(),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // Informação de segurança
                      _buildSecurityInfo(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _logoController,
            builder: (context, child) {
              return Transform.scale(
                scale: _logoScaleAnimation.value,
                child: Transform.rotate(
                  angle: _logoRotationAnimation.value * 0.05, // Rotação muito sutil
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: VelloTokensPremium.white,
                      borderRadius: VelloTokensPremium.radiusXL,
                      boxShadow: [
                        BoxShadow(
                          color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: VelloTokensPremium.radiusXL,
                      child: Image.asset(
                        'assets/logo.png',
                        width: 70,
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),
          Text(
            AppStrings.appName,
            style: VelloTokensPremium.displayLarge.copyWith(
              color: VelloTokensPremium.brandPrimarySecondary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Sua jornada começa aqui',
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: VelloTokensPremium.radiusXL,
        boxShadow: VelloTokensPremium.shadowLG,
        border: Border.all(
          color: VelloTokensPremium.slate200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Título
          Text(
            AppStrings.tituloLogin,
            style: VelloTokensPremium.displaySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: VelloTokensPremium.brandPrimarySecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VelloTokensPremium.spaceXS),
          Text(
            AppStrings.subtituloLogin,
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: VelloTokensPremium.spaceXXL * 1.5),

          // Formulário
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Campo Email Premium
                _buildPremiumTextField(
                  controller: _emailController,
                  label: AppStrings.labelEmail,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.erroEmailObrigatorio;
                    }
                    if (!Validators.isValidEmail(value)) {
                      return AppStrings.erroEmailInvalido;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // Campo Senha Premium
                _buildPremiumTextField(
                  controller: _passwordController,
                  label: AppStrings.labelSenha,
                  icon: Icons.lock_outlined,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: VelloTokensPremium.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.erroSenhaObrigatoria;
                    }
                    if (value.length < 6) {
                      return AppStrings.erroSenhaMinima;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // Lembrar-me e Esqueceu senha
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                      activeColor: VelloTokensPremium.brandPrimaryPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: VelloTokensPremium.radiusXS,
                      ),
                    ),
                    Text(
                      AppStrings.lembrarMe,
                      style: VelloTokensPremium.bodyMedium,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        // Implementar "Esqueceu a senha?"
                      },
                      child: Text(
                        AppStrings.esqueceuSenha,
                        style: VelloTokensPremium.bodyMedium.copyWith(
                          color: VelloTokensPremium.brandPrimaryPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // Botão Login Premium
                PremiumButton(
                  text: AppStrings.botaoEntrar,
                  onPressed: _isLoading ? null : _login,
                  isLoading: _isLoading,
                  width: double.infinity,
                  size: ButtonSize.large,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: VelloTokensPremium.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: VelloTokensPremium.bodyMedium.copyWith(
          color: VelloTokensPremium.textSecondary,
        ),
        prefixIcon: Icon(
          icon,
          color: VelloTokensPremium.brandPrimaryPrimary,
          size: 20,
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: VelloTokensPremium.radiusLG,
          borderSide: BorderSide(
            color: VelloTokensPremium.slate300,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: VelloTokensPremium.radiusLG,
          borderSide: BorderSide(
            color: VelloTokensPremium.slate300,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: VelloTokensPremium.radiusLG,
          borderSide: BorderSide(
            color: VelloTokensPremium.brandPrimaryPrimary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: VelloTokensPremium.radiusLG,
          borderSide: BorderSide(
            color: VelloTokensPremium.brandPrimaryError,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: VelloTokensPremium.radiusLG,
          borderSide: BorderSide(
            color: VelloTokensPremium.brandPrimaryError,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: VelloTokensPremium.slate50,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: VelloTokensPremium.spaceLG,
          vertical: VelloTokensPremium.spaceLG,
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.naoTemConta,
            style: VelloTokensPremium.bodyMedium.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed('/register');
            },
            child: Text(
              AppStrings.linkCadastrese,
              style: VelloTokensPremium.bodyMedium.copyWith(
                color: VelloTokensPremium.brandPrimaryPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityInfo() {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: VelloTokensPremium.brandPrimarySuccess.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              Icons.security,
              color: VelloTokensPremium.brandPrimarySuccess,
              size: 20,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          Expanded(
            child: Text(
              AppStrings.infoSeguranca,
              style: VelloTokensPremium.bodySmall.copyWith(
                color: VelloTokensPremium.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}