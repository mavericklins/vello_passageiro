import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../routes/app_routes.dart';

/// 🚀 TELA DE PERFIL DO USUÁRIO
/// Classe principal que exibe o perfil premium do usuário com animações e informações pessoais
/// ✅ Funciona corretamente com animações suaves e interface premium
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

/// 🔧 ESTADO DA TELA DE PERFIL
/// Gerencia as animações e controladores da interface
/// ⚠️ Importante: Todos os controladores devem ser liberados no dispose()
class _PerfilScreenState extends State<PerfilScreen> 
    with TickerProviderStateMixin {
  
  // 🎬 CONTROLADORES DE ANIMAÇÃO
  /// ✅ Controlador principal para fade in da tela
  late AnimationController _fadeController;
  /// ✅ Controlador específico para animações do perfil do usuário
  late AnimationController _profileController;
  
  // 🎨 ANIMAÇÕES
  /// 📱 Animação de fade para entrada suave da tela
  late Animation<double> _fadeAnimation;
  /// 📱 Animação de escala para o cartão do perfil
  late Animation<double> _profileScaleAnimation;
  /// 📱 Animação de deslizamento para o cartão do perfil
  late Animation<Offset> _profileSlideAnimation;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura todos os controladores e animações necessários
  /// ✅ Executa automaticamente ao carregar a tela
  @override
  void initState() {
    super.initState();
    
    // 🎬 Configuração do controlador de fade principal
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );
    
    // 🎬 Configuração do controlador de animações do perfil
    _profileController = AnimationController(
      duration: VelloTokensPremium.animationSlow,
      vsync: this,
    );
    
    // 🎨 Configuração da animação de fade (0.0 -> 1.0)
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));
    
    // 🎨 Configuração da animação de escala do perfil (0.8 -> 1.0)
    _profileScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _profileController,
      curve: VelloTokensPremium.curveSpring,
    ));
    
    // 🎨 Configuração da animação de deslizamento do perfil
    _profileSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _profileController,
      curve: VelloTokensPremium.curveDefault,
    ));
    
    // 🚀 Inicia as animações
    _fadeController.forward();
    _profileController.forward();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera todos os controladores para evitar memory leaks
  /// ⚠️ CRÍTICO: Sempre liberar recursos para evitar vazamento de memória
  @override
  void dispose() {
    _fadeController.dispose();
    _profileController.dispose();
    super.dispose();
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói toda a interface da tela de perfil com animações
  /// ✅ Retorna uma interface premium responsiva
  @override
  Widget build(BuildContext context) {
    // 👤 Obtém dados do usuário atual do Firebase
    final user = FirebaseAuth.instance.currentUser;
    /// 📝 Nome do usuário (fallback para email ou "Usuário")
    final userName = user?.displayName ?? user?.email?.split('@')[0] ?? 'Usuário';
    /// 📧 Email do usuário (fallback para exemplo)
    final userEmail = user?.email ?? 'email@exemplo.com';

    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // 🏠 APP BAR PREMIUM
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        // 🎨 Ícone da tela com gradiente premium
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientPrimary,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.person,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📝 Título da tela
                        Text(
                          'Meu Perfil',
                          style: VelloTokensPremium.headlineLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    centerTitle: false,
                    showShadow: true,
                  ),
                ),
                
                // 📱 CONTEÚDO PRINCIPAL DA TELA
                SliverPadding(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 👤 CARTÃO DO USUÁRIO PREMIUM COM ANIMAÇÃO
                      AnimatedBuilder(
                        animation: _profileController,
                        builder: (context, child) {
                          return SlideTransition(
                            position: _profileSlideAnimation,
                            child: Transform.scale(
                              scale: _profileScaleAnimation.value,
                              child: _buildUserCard(userName, userEmail),
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(height: VelloTokensPremium.spaceXXL),
                      
                      // 📋 INFORMAÇÕES PESSOAIS PREMIUM
                      _buildPersonalInfoCard(),
                      
                      const SizedBox(height: VelloTokensPremium.spaceXXL),
                      
                      // ⚙️ PREFERÊNCIAS PREMIUM
                      _buildPreferencesCard(),
                      
                      const SizedBox(height: VelloTokensPremium.spaceXXL),
                      
                      // 📊 ESTATÍSTICAS PREMIUM
                      _buildStatsCard(),
                      
                      const SizedBox(height: VelloTokensPremium.space6XL),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 👤 CONSTRUÇÃO DO CARTÃO DO USUÁRIO
  /// Cria o cartão premium com avatar, nome, email e badge
  /// ✅ Retorna widget com design premium e funcionalidade de edição
  /// @param userName Nome do usuário para exibição
  /// @param userEmail Email do usuário para exibição
  Widget _buildUserCard(String userName, String userEmail) {
    return GlassContainer(
      intensity: GlassIntensity.strong,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL * 1.5),
      child: Column(
        children: [
          // 🎨 AVATAR PREMIUM COM GRADIENTE
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: VelloTokensPremium.gradientPrimary,
              shape: BoxShape.circle,
              boxShadow: VelloTokensPremium.shadowBrandPrimary,
            ),
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: VelloTokensPremium.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: VelloTokensPremium.brandPrimaryPrimary,
                size: 50,
              ),
            ),
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXL),
          
          // 📝 NOME DO USUÁRIO
          Text(
            userName,
            style: VelloTokensPremium.displayMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXS),
          
          // 📧 EMAIL DO USUÁRIO
          Text(
            userEmail,
            style: VelloTokensPremium.bodyLarge.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // ⭐ BADGE PREMIUM
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: VelloTokensPremium.spaceLG,
              vertical: VelloTokensPremium.spaceSM,
            ),
            decoration: BoxDecoration(
              gradient: VelloTokensPremium.gradientSunset,
              borderRadius: VelloTokensPremium.radiusFull,
              boxShadow: VelloTokensPremium.shadowSM,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star,
                  color: VelloTokensPremium.white,
                  size: 16,
                ),
                const SizedBox(width: VelloTokensPremium.spaceXS),
                Text(
                  'Membro Premium',
                  style: VelloTokensPremium.labelMedium.copyWith(
                    color: VelloTokensPremium.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXL),
          
          // ✏️ BOTÃO EDITAR PERFIL
          PremiumButton(
            text: 'Editar Perfil',
            icon: Icons.edit,
            variant: ButtonVariant.outline,
            size: ButtonSize.large,
            onPressed: () {
              _showEditProfileDialog(context);
            },
          ),
        ],
      ),
    );
  }

  /// 📋 CONSTRUÇÃO DO CARTÃO DE INFORMAÇÕES PESSOAIS
  /// Cria seção com dados pessoais do usuário (telefone, cidade, nascimento)
  /// ✅ Retorna widget com informações organizadas e coloridas
  Widget _buildPersonalInfoCard() {
    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📋 CABEÇALHO DA SEÇÃO
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSecondary,
                  borderRadius: VelloTokensPremium.radiusMD,
                ),
                child: const Icon(
                  Icons.info,
                  color: VelloTokensPremium.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceMD),
              Text(
                'Informações Pessoais',
                style: VelloTokensPremium.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // 📞 TELEFONE
          _buildInfoItem(
            icon: Icons.phone,
            label: 'Telefone',
            value: '(11) 99999-9999',
            color: VelloTokensPremium.brandPrimarySuccess,
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 🏙️ CIDADE
          _buildInfoItem(
            icon: Icons.location_city,
            label: 'Cidade',
            value: 'São Paulo, SP',
            color: VelloTokensPremium.brandPrimarySecondary,
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 🎂 DATA DE NASCIMENTO
          _buildInfoItem(
            icon: Icons.cake,
            label: 'Data de Nascimento',
            value: '15/03/1990',
            color: VelloTokensPremium.brandPrimaryWarning,
          ),
        ],
      ),
    );
  }

  /// 📝 CONSTRUÇÃO DE ITEM DE INFORMAÇÃO
  /// Cria um item individual de informação com ícone, label e valor
  /// ✅ Retorna widget estilizado com cores personalizadas
  /// @param icon Ícone do item
  /// @param label Rótulo do item
  /// @param value Valor do item
  /// @param color Cor temática do item
  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // 🎨 ÍCONE COLORIDO
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          // 📝 TEXTOS DO ITEM
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: VelloTokensPremium.labelMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXS),
                Text(
                  value,
                  style: VelloTokensPremium.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // ➡️ SETA INDICATIVA
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: VelloTokensPremium.textTertiary,
          ),
        ],
      ),
    );
  }

  /// ⚙️ CONSTRUÇÃO DO CARTÃO DE PREFERÊNCIAS
  /// Cria seção com opções de preferências do usuário
  /// ✅ Retorna widget com navegação para outras telas
  Widget _buildPreferencesCard() {
    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ⚙️ CABEÇALHO DA SEÇÃO
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientOcean,
                  borderRadius: VelloTokensPremium.radiusMD,
                ),
                child: const Icon(
                  Icons.settings,
                  color: VelloTokensPremium.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceMD),
              Text(
                'Preferências',
                style: VelloTokensPremium.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // 📍 ENDEREÇOS FAVORITOS
          _buildPreferenceItem(
            context: context,
            icon: Icons.location_on,
            title: 'Endereços Favoritos',
            subtitle: 'Gerencie seus locais favoritos',
            color: VelloTokensPremium.brandPrimaryError,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.favoriteAddresses);
            },
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 👨‍✈️ MOTORISTAS PREFERIDOS
          _buildPreferenceItem(
            context: context,
            icon: Icons.person,
            title: 'Motoristas Preferidos',
            subtitle: 'Seus motoristas de confiança',
            color: VelloTokensPremium.brandPrimarySuccess,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.preferredDrivers);
            },
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 🎛️ PREFERÊNCIAS DE VIAGEM
          _buildPreferenceItem(
            context: context,
            icon: Icons.tune,
            title: 'Preferências de Viagem',
            subtitle: 'Configure suas preferências',
            color: VelloTokensPremium.brandPrimarySecondary,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.travelPreferences);
            },
          ),
        ],
      ),
    );
  }

  /// 🎯 CONSTRUÇÃO DE ITEM DE PREFERÊNCIA
  /// Cria um item clicável de preferência com navegação
  /// ✅ Retorna widget com efeito de toque e navegação
  /// @param context Contexte da aplicação
  /// @param icon Ícone do item
  /// @param title Título do item
  /// @param subtitle Subtítulo explicativo
  /// @param color Cor temática
  /// @param onTap Função executada ao tocar
  Widget _buildPreferenceItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: VelloTokensPremium.radiusLG,
          child: Padding(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
            child: Row(
              children: [
                // 🎨 ÍCONE COLORIDO
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceLG),
                // 📝 TEXTOS DO ITEM
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VelloTokensPremium.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceXS),
                      Text(
                        subtitle,
                        style: VelloTokensPremium.bodyMedium.copyWith(
                          color: VelloTokensPremium.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // ➡️ SETA NAVEGAÇÃO
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 📊 CONSTRUÇÃO DO CARTÃO DE ESTATÍSTICAS
  /// Cria seção com estatísticas do usuário (viagens, avaliação, etc.)
  /// ✅ Retorna widget com dados estatísticos organizados em grid
  Widget _buildStatsCard() {
    return GlassContainer(
      intensity: GlassIntensity.strong,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📊 CABEÇALHO DA SEÇÃO
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSunset,
                  borderRadius: VelloTokensPremium.radiusMD,
                ),
                child: const Icon(
                  Icons.analytics,
                  color: VelloTokensPremium.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceMD),
              Text(
                'Minhas Estatísticas',
                style: VelloTokensPremium.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceXXL),
          
          // 📊 PRIMEIRA LINHA DE ESTATÍSTICAS
          Row(
            children: [
              // 🚗 VIAGENS
              Expanded(
                child: _buildStatItem(
                  icon: Icons.directions_car,
                  label: 'Viagens',
                  value: '127',
                  color: VelloTokensPremium.brandPrimaryPrimary,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // ⭐ AVALIAÇÃO
              Expanded(
                child: _buildStatItem(
                  icon: Icons.star,
                  label: 'Avaliação',
                  value: '4.9',
                  color: VelloTokensPremium.brandPrimaryWarning,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: VelloTokensPremium.spaceLG),
          
          // 📊 SEGUNDA LINHA DE ESTATÍSTICAS
          Row(
            children: [
              // 🛣️ KM TOTAL
              Expanded(
                child: _buildStatItem(
                  icon: Icons.route,
                  label: 'Km Total',
                  value: '2.5k',
                  color: VelloTokensPremium.brandPrimarySecondary,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // 💰 ECONOMIA
              Expanded(
                child: _buildStatItem(
                  icon: Icons.savings,
                  label: 'Economia',
                  value: 'R\$ 450',
                  color: VelloTokensPremium.brandPrimarySuccess,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 📈 CONSTRUÇÃO DE ITEM ESTATÍSTICO
  /// Cria um item individual de estatística com ícone, valor e label
  /// ✅ Retorna widget com design premium e efeitos visuais
  /// @param icon Ícone da estatística
  /// @param label Rótulo da estatística
  /// @param value Valor da estatística
  /// @param color Cor temática do item
  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: VelloTokensPremium.radiusLG,
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🎨 ÍCONE COM GRADIENTE
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: VelloTokensPremium.radiusMD,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: VelloTokensPremium.white,
              size: 24,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          // 📊 VALOR DA ESTATÍSTICA
          Text(
            value,
            style: VelloTokensPremium.displaySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXS),
          // 📝 LABEL DA ESTATÍSTICA
          Text(
            label,
            style: VelloTokensPremium.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// ✏️ EXIBIÇÃO DO DIÁLOGO DE EDIÇÃO DE PERFIL
  /// Mostra modal com informações sobre funcionalidade em desenvolvimento
  /// ⚠️ Funcionalidade ainda não implementada - apenas informativa
  /// @param context Contexto da aplicação
  void _showEditProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✏️ ÍCONE DO DIÁLOGO
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientPrimary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXL),
                
                // 📝 TÍTULO DO DIÁLOGO
                Text(
                  'Editar Perfil',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // ℹ️ TEXTO INFORMATIVO
                Text(
                  'Funcionalidade em desenvolvimento.',
                  style: VelloTokensPremium.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // 📋 LISTA DE FUNCIONALIDADES FUTURAS
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusLG,
                    border: Border.all(
                      color: VelloTokensPremium.brandPrimarySecondary.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Em breve você poderá:',
                        style: VelloTokensPremium.labelLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceMD),
                      // 📝 LISTA DE FUNCIONALIDADES
                      ...['Alterar foto de perfil', 'Editar informações pessoais', 'Atualizar dados de contato']
                          .map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: VelloTokensPremium.spaceXS),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: VelloTokensPremium.brandPrimarySuccess,
                                ),
                                const SizedBox(width: VelloTokensPremium.spaceSM),
                                Text(
                                  item,
                                  style: VelloTokensPremium.bodyMedium,
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXXL),
                
                // ❌ BOTÃO FECHAR
                PremiumButton(
                  text: 'Fechar',
                  variant: ButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}