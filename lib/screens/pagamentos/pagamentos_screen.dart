import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../routes/app_routes.dart';

/// 💳 TELA DE PAGAMENTOS
/// Classe principal que gerencia métodos de pagamento e histórico financeiro
/// ✅ Funciona com interface premium e múltiplas opções de pagamento
class PagamentosScreen extends StatefulWidget {
  const PagamentosScreen({super.key});

  @override
  State<PagamentosScreen> createState() => _PagamentosScreenState();
}

/// 🔧 ESTADO DA TELA DE PAGAMENTOS
/// Gerencia animações e interações da interface de pagamentos
/// ⚠️ Importante: Controla animações e dispose de resources
class _PagamentosScreenState extends State<PagamentosScreen>
    with TickerProviderStateMixin {
  
  // 🎬 CONTROLADOR DE ANIMAÇÃO
  /// ✅ Controlador principal para fade in da tela
  late AnimationController _fadeController;
  /// 📱 Animação de fade para entrada suave da tela
  late Animation<double> _fadeAnimation;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura animação principal da tela
  /// ✅ Executa automaticamente ao carregar a tela
  @override
  void initState() {
    super.initState();
    
    // 🎬 Configuração do controlador de fade
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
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
    
    // 🚀 Inicia a animação
    _fadeController.forward();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera o controlador de animação
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói toda a tela de pagamentos com animações
  /// ✅ Retorna interface premium com cartão, métodos e histórico
  @override
  Widget build(BuildContext context) {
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
                        // 💳 Ícone da tela com gradiente de sucesso
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientSuccess,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandSecondary,
                          ),
                          child: const Icon(
                            Icons.payment,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📝 Título da tela
                        Text(
                          'Pagamentos',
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
                      // 💳 CARTÃO PRINCIPAL PREMIUM COM ANIMAÇÃO
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 600),
                        tween: Tween(begin: 0.0, end: 1.0),
                        curve: VelloTokensPremium.curveDefault,
                        builder: (context, animation, child) {
                          return Transform.scale(
                            scale: animation,
                            child: GlassContainer(
                              intensity: GlassIntensity.strong,
                              padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: VelloTokensPremium.gradientPrimary,
                                  borderRadius: VelloTokensPremium.radiusLG,
                                  boxShadow: VelloTokensPremium.shadowBrandPrimary,
                                ),
                                padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                                child: const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 💳 CABEÇALHO DO CARTÃO
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Cartão Principal',
                                          style: TextStyle(
                                            color: VelloTokensPremium.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Icon(
                                          Icons.credit_card,
                                          color: VelloTokensPremium.white,
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 16),
                                    // 🔢 NÚMERO DO CARTÃO (MASCARADO)
                                    Text(
                                      '**** **** **** 1234',
                                      style: TextStyle(
                                        color: VelloTokensPremium.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    // 👤 NOME DO PORTADOR
                                    Text(
                                      'João Silva',
                                      style: TextStyle(
                                        color: VelloTokensPremium.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    // 📅 DATA DE VALIDADE
                                    Text(
                                      '12/28',
                                      style: TextStyle(
                                        color: VelloTokensPremium.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // 💳 SEÇÃO DE MÉTODOS DE PAGAMENTO PREMIUM
                      Text(
                        'Métodos de Pagamento',
                        style: VelloTokensPremium.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceLG),

                      // 📋 LISTA DE MÉTODOS DE PAGAMENTO
                      GlassContainer(
                        intensity: GlassIntensity.medium,
                        padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                        child: Column(
                          children: [
                            // 💳 CARTÃO DE CRÉDITO
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.credit_card,
                              title: 'Cartão de Crédito',
                              subtitle: 'Visa **** 1234',
                              isDefault: true,
                              color: VelloTokensPremium.brandPrimaryPrimary,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'Cartão de Crédito');
                              },
                            ),
                            _buildDivider(),
                            // 💰 CARTÃO DE DÉBITO
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.account_balance_wallet,
                              title: 'Cartão de Débito',
                              subtitle: 'Mastercard **** 5678',
                              isDefault: false,
                              color: VelloTokensPremium.brandPrimarySecondary,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'Cartão de Débito');
                              },
                            ),
                            _buildDivider(),
                            // 🔷 PIX
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.pix,
                              title: 'PIX',
                              subtitle: 'Pagamento instantâneo',
                              isDefault: false,
                              color: VelloTokensPremium.brandPrimarySuccess,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'PIX');
                              },
                            ),
                            _buildDivider(),
                            // 💵 DINHEIRO
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.money,
                              title: 'Dinheiro',
                              subtitle: 'Pagamento em espécie',
                              isDefault: false,
                              color: VelloTokensPremium.brandPrimaryWarning,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'Dinheiro');
                              },
                            ),
                            _buildDivider(),
                            // 👛 CARTEIRA DIGITAL
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.account_balance_wallet,
                              title: 'Carteira Digital',
                              subtitle: 'Saldo disponível: R\$ 50,00',
                              isDefault: false,
                              color: VelloTokensPremium.brandPrimaryAccent,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'Carteira Digital');
                              },
                            ),
                            _buildDivider(),
                            // ⭐ VELLO POINTS
                            _buildPremiumPaymentMethod(
                              context: context,
                              icon: Icons.stars,
                              title: 'Vello Points',
                              subtitle: '1.250 pontos disponíveis',
                              isDefault: false,
                              color: VelloTokensPremium.brandPrimaryError,
                              onTap: () {
                                _showPaymentMethodDialog(context, 'Vello Points');
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // ➕ BOTÃO ADICIONAR MÉTODO PREMIUM
                      PremiumButton(
                        text: 'Adicionar Método de Pagamento',
                        icon: Icons.add,
                        variant: ButtonVariant.outline,
                        size: ButtonSize.large,
                        width: double.infinity,
                        onPressed: () {
                          _showAddPaymentMethodDialog(context);
                        },
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // 📊 HISTÓRICO FINANCEIRO PREMIUM
                      Text(
                        'Histórico Financeiro',
                        style: VelloTokensPremium.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceLG),

                      // 💼 LISTA DE TRANSAÇÕES
                      GlassContainer(
                        intensity: GlassIntensity.medium,
                        padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                        child: Column(
                          children: [
                            // 🚗 TRANSAÇÃO: VIAGEM SHOPPING
                            _buildPremiumTransactionItem(
                              icon: Icons.directions_car,
                              title: 'Viagem para Shopping Center',
                              subtitle: '15/01/2024 - 14:30',
                              amount: 'R\$ 15,50',
                              isPositive: false,
                              color: VelloTokensPremium.brandPrimarySecondary,
                            ),
                            _buildDivider(),
                            // 🎁 TRANSAÇÃO: DESCONTO
                            _buildPremiumTransactionItem(
                              icon: Icons.local_offer,
                              title: 'Desconto Primeira Viagem',
                              subtitle: '15/01/2024 - 14:30',
                              amount: 'R\$ 5,00',
                              isPositive: true,
                              color: VelloTokensPremium.brandPrimarySuccess,
                            ),
                            _buildDivider(),
                            // ✈️ TRANSAÇÃO: VIAGEM AEROPORTO
                            _buildPremiumTransactionItem(
                              icon: Icons.directions_car,
                              title: 'Viagem para Aeroporto',
                              subtitle: '14/01/2024 - 08:15',
                              amount: 'R\$ 32,80',
                              isPositive: false,
                              color: VelloTokensPremium.brandPrimarySecondary,
                            ),
                          ],
                        ),
                      ),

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

  /// 💳 CONSTRUÇÃO DE MÉTODO DE PAGAMENTO PREMIUM
  /// Cria item clicável para cada método de pagamento disponível
  /// ✅ Retorna widget com design premium e funcionalidade completa
  /// @param context Contexto da aplicação
  /// @param icon Ícone do método de pagamento
  /// @param title Título do método
  /// @param subtitle Informações adicionais
  /// @param isDefault Se é o método padrão
  /// @param color Cor temática do método
  /// @param onTap Função executada ao tocar
  Widget _buildPremiumPaymentMethod({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDefault,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.02),
        borderRadius: VelloTokensPremium.radiusLG,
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
                // 🎨 ÍCONE COLORIDO DO MÉTODO
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                    border: Border.all(
                      color: color.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceLG),
                // 📝 INFORMAÇÕES DO MÉTODO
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
                // ✅ BADGE PADRÃO (SE APLICÁVEL)
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: VelloTokensPremium.spaceSM,
                      vertical: VelloTokensPremium.spaceXS,
                    ),
                    decoration: BoxDecoration(
                      gradient: VelloTokensPremium.gradientSuccess,
                      borderRadius: VelloTokensPremium.radiusFull,
                      boxShadow: VelloTokensPremium.shadowSM,
                    ),
                    child: Text(
                      'Padrão',
                      style: VelloTokensPremium.labelSmall.copyWith(
                        color: VelloTokensPremium.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(width: VelloTokensPremium.spaceMD),
                // ➡️ SETA NAVEGAÇÃO
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceXS),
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

  /// 💰 CONSTRUÇÃO DE ITEM DE TRANSAÇÃO PREMIUM
  /// Cria item individual do histórico financeiro
  /// ✅ Retorna widget com ícone, detalhes e valor colorido
  /// @param icon Ícone da transação
  /// @param title Título da transação
  /// @param subtitle Data e hora da transação
  /// @param amount Valor da transação
  /// @param isPositive Se é crédito (true) ou débito (false)
  /// @param color Cor temática da transação
  Widget _buildPremiumTransactionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required bool isPositive,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: VelloTokensPremium.spaceMD),
      child: Row(
        children: [
          // 🎨 ÍCONE DA TRANSAÇÃO
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          // 📝 DETALHES DA TRANSAÇÃO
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
          // 💰 VALOR DA TRANSAÇÃO
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: VelloTokensPremium.spaceMD,
              vertical: VelloTokensPremium.spaceXS,
            ),
            decoration: BoxDecoration(
              color: (isPositive 
                ? VelloTokensPremium.brandPrimarySuccess 
                : VelloTokensPremium.brandPrimarySecondary).withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusFull,
              border: Border.all(
                color: (isPositive 
                  ? VelloTokensPremium.brandPrimarySuccess 
                  : VelloTokensPremium.brandPrimarySecondary).withOpacity(0.3),
              ),
            ),
            child: Text(
              '${isPositive ? '+' : '-'} $amount',
              style: VelloTokensPremium.labelMedium.copyWith(
                color: isPositive 
                  ? VelloTokensPremium.brandPrimarySuccess 
                  : VelloTokensPremium.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ➖ CONSTRUÇÃO DO DIVISOR
  /// Cria linha sutil para separar itens nas listas
  /// ✅ Retorna widget com gradiente suave
  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceLG),
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            VelloTokensPremium.slate200,
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  /// 💳 EXIBIÇÃO DO DIÁLOGO DE MÉTODO DE PAGAMENTO
  /// Mostra modal com detalhes de um método específico
  /// ✅ Funciona com informações customizadas por tipo
  /// @param context Contexto da aplicação
  /// @param paymentType Tipo do método de pagamento
  void _showPaymentMethodDialog(BuildContext context, String paymentType) {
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
                // 💳 ÍCONE DO MÉTODO
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientPrimary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.payment,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXL),
                
                // 📝 TÍTULO DO MÉTODO
                Text(
                  paymentType,
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // ℹ️ INFORMAÇÕES ESPECÍFICAS DO MÉTODO
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (paymentType == 'PIX') ...[
                      const Text('• Pagamento instantâneo'),
                      const Text('• Sem taxas adicionais'),
                      const Text('• Disponível 24h'),
                    ] else if (paymentType == 'Carteira Digital') ...[
                      const Text('• Saldo atual: R\$ 50,00'),
                      const Text('• Recarregue sua carteira'),
                      const Text('• Pagamentos rápidos'),
                    ] else if (paymentType == 'Vello Points') ...[
                      const Text('• 1.250 pontos disponíveis'),
                      const Text('• 1 ponto = R\$ 0,01'),
                      const Text('• Ganhe pontos a cada viagem'),
                    ] else if (paymentType == 'Dinheiro') ...[
                      const Text('• Pagamento em espécie'),
                      const Text('• Tenha o valor exato'),
                      const Text('• Confirme com o motorista'),
                    ] else ...[
                      const Text('• Cartão seguro e confiável'),
                      const Text('• Pagamento automático'),
                      const Text('• Histórico de transações'),
                    ],
                  ],
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXXL),
                
                // 🎯 BOTÕES DE AÇÃO
                Row(
                  children: [
                    Expanded(
                      child: PremiumButton(
                        text: 'Fechar',
                        variant: ButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    Expanded(
                      child: PremiumButton(
                        text: 'Definir Padrão',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          Navigator.of(context).pop();
                          // ✅ Confirmação de sucesso
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$paymentType configurado como padrão!'),
                              backgroundColor: VelloTokensPremium.brandPrimarySuccess,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: VelloTokensPremium.radiusLG,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// ➕ EXIBIÇÃO DO DIÁLOGO ADICIONAR MÉTODO
  /// Mostra modal para escolher novo método de pagamento
  /// ✅ Funciona com opções de cartão e conta bancária
  /// @param context Contexto da aplicação
  void _showAddPaymentMethodDialog(BuildContext context) {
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
                // ➕ ÍCONE ADICIONAR
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSecondary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.add_card,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceXL),
                
                // 📝 TÍTULO DO DIÁLOGO
                Text(
                  'Adicionar Método',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // 📋 OPÇÕES DE MÉTODO
                Column(
                  children: [
                    // 💳 CARTÃO DE CRÉDITO
                    _buildMethodOption(
                      icon: Icons.credit_card,
                      title: 'Cartão de Crédito',
                      onTap: () {
                        Navigator.of(context).pop();
                        _showPaymentMethodDialog(context, 'Cartão de Crédito');
                      },
                    ),
                    const SizedBox(height: VelloTokensPremium.spaceMD),
                    // 💰 CARTÃO DE DÉBITO
                    _buildMethodOption(
                      icon: Icons.account_balance_wallet,
                      title: 'Cartão de Débito',
                      onTap: () {
                        Navigator.of(context).pop();
                        _showPaymentMethodDialog(context, 'Cartão de Débito');
                      },
                    ),
                    const SizedBox(height: VelloTokensPremium.spaceMD),
                    // 🏦 CONTA BANCÁRIA
                    _buildMethodOption(
                      icon: Icons.account_balance,
                      title: 'Conta Bancária',
                      onTap: () {
                        Navigator.of(context).pop();
                        // ⚠️ Funcionalidade em desenvolvimento
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Funcionalidade em desenvolvimento'),
                            backgroundColor: VelloTokensPremium.brandPrimaryWarning,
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
                
                const SizedBox(height: VelloTokensPremium.spaceXXL),
                
                // ❌ BOTÃO CANCELAR
                PremiumButton(
                  text: 'Cancelar',
                  variant: ButtonVariant.outline,
                  width: double.infinity,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 🎯 CONSTRUÇÃO DE OPÇÃO DE MÉTODO
  /// Cria botão para cada tipo de método disponível para adicionar
  /// ✅ Retorna widget clicável com ícone e título
  /// @param icon Ícone do método
  /// @param title Título do método
  /// @param onTap Função executada ao tocar
  Widget _buildMethodOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
        decoration: BoxDecoration(
          color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.05),
          borderRadius: VelloTokensPremium.radiusLG,
          border: Border.all(
            color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            // 🎨 ÍCONE DO MÉTODO
            Container(
              padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
              decoration: BoxDecoration(
                color: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.1),
                borderRadius: VelloTokensPremium.radiusMD,
              ),
              child: Icon(
                icon,
                color: VelloTokensPremium.brandPrimaryPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: VelloTokensPremium.spaceLG),
            // 📝 TÍTULO DO MÉTODO
            Expanded(
              child: Text(
                title,
                style: VelloTokensPremium.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}