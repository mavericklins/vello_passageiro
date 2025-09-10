import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';
import '../models/vello_points.dart';
import '../services/vello_points_service.dart';
import '../core/logger_service.dart';
import 'common/vello_card.dart';
import 'common/vello_button.dart';

/// 💰 Tela principal da carteira de pontos Vello
/// 🔧 Exibe saldo, histórico e funcionalidades de pontos
/// ⚙️ Integra com VelloPointsService para operações
/// ✅ Design premium com animações e gradientes
class WalletScreen extends StatefulWidget {
  /// 👤 ID do usuário proprietário da carteira
  final String userId;

  /// 🔧 Construtor do WalletScreen
  const WalletScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

/// 🔧 Estado interno da tela de carteira
class _WalletScreenState extends State<WalletScreen>
    with TickerProviderStateMixin {
  /// 💰 Instância do serviço de pontos
  final VelloPointsService _pointsService = VelloPointsService();
  
  /// 💳 Dados da carteira atual
  VelloWallet? _wallet;
  /// 📋 Lista de transações recentes
  List<VelloPoints> _transactions = [];
  /// ⏳ Estado de carregamento da carteira
  bool _isLoadingWallet = true;
  /// ⏳ Estado de carregamento das transações
  bool _isLoadingTransactions = true;
  /// 🔄 Estado de atualização/refresh
  bool _isRefreshing = false;

  /// 🎭 Controladores de animação
  late AnimationController _balanceAnimationController;
  late AnimationController _cardAnimationController;
  
  /// 📈 Animações
  late Animation<double> _balanceAnimation;
  late Animation<Offset> _cardSlideAnimation;
  late Animation<double> _cardFadeAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa controladores de animação
    _balanceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _cardAnimationController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    /// 📈 Configura animações
    _balanceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _balanceAnimationController,
      curve: Curves.elasticOut,
    ));

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _cardFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeOut,
    ));

    /// 🔄 Carrega dados iniciais
    _loadWalletData();
  }

  @override
  void dispose() {
    /// 🧹 Limpeza dos controladores
    _balanceAnimationController.dispose();
    _cardAnimationController.dispose();
    super.dispose();
  }

  /// 📊 Carrega dados da carteira e transações
  /// 🔧 Executa carregamento paralelo para performance
  Future<void> _loadWalletData() async {
    try {
      /// 🔄 Carregamento paralelo da carteira e transações
      final Future<VelloWallet?> walletFuture = _pointsService.getUserWallet(widget.userId);
      final Future<List<VelloPoints>> transactionsFuture = _pointsService.getTransactionHistory(widget.userId, limit: 20);

      /// ⏳ Aguarda ambas as operações
      final results = await Future.wait([walletFuture, transactionsFuture]);
      
      final wallet = results[0] as VelloWallet?;
      final transactions = results[1] as List<VelloPoints>;

      if (mounted) {
        setState(() {
          _wallet = wallet;
          _transactions = transactions;
          _isLoadingWallet = false;
          _isLoadingTransactions = false;
        });

        /// ▶️ Inicia animações
        _balanceAnimationController.forward();
        _cardAnimationController.forward();

        /// 📝 Log de sucesso
        LoggerService.info('💰 Carteira carregada: ${wallet?.totalPoints ?? 0} pontos', context: 'WalletScreen');
      }
    } catch (e) {
      /// ❌ Erro no carregamento
      LoggerService.error('🐛 Erro ao carregar dados da carteira: $e', context: 'WalletScreen');
      
      if (mounted) {
        setState(() {
          _isLoadingWallet = false;
          _isLoadingTransactions = false;
        });
        
        _showErrorSnackBar('Erro ao carregar dados da carteira');
      }
    }
  }

  /// 🔄 Atualiza dados da carteira (pull to refresh)
  /// 🔧 Recarrega dados com feedback visual
  Future<void> _refreshWalletData() async {
    setState(() => _isRefreshing = true);
    
    try {
      await _loadWalletData();
      
      /// ✅ Feedback de sucesso
      if (mounted) {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Carteira atualizada!'),
            backgroundColor: VelloTokensPremium.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      /// ❌ Erro na atualização
      LoggerService.error('🐛 Erro na atualização da carteira: $e', context: 'WalletScreen');
      _showErrorSnackBar('Erro ao atualizar carteira');
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  /// 🚨 Exibe snackbar de erro
  /// 🎨 Feedback visual consistente para erros
  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ $message'),
          backgroundColor: VelloTokensPremium.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: VelloTokensPremium.radiusSmall,
          ),
        ),
      );
    }
  }

  /// 💳 Constrói card principal do saldo
  /// 🎨 Design premium com gradiente e animações
  Widget _buildBalanceCard() {
    return AnimatedBuilder(
      animation: _balanceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _balanceAnimation.value,
          child: VelloCard.gradient(
            gradient: LinearGradient(
              colors: [
                VelloTokensPremium.brandPrimary,
                VelloTokensPremium.brandPrimaryDark,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            margin: const EdgeInsets.all(VelloTokensPremium.spaceM),
            child: Padding(
              padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🏷️ Header do card
                  Row(
                    children: [
                      /// 💰 Ícone da carteira
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: VelloTokensPremium.white.withOpacity(0.2),
                          borderRadius: VelloTokensPremium.radiusSmall,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet,
                          color: VelloTokensPremium.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: VelloTokensPremium.spaceM),
                      const Text(
                        'Minha Carteira Vello',
                        style: TextStyle(
                          color: VelloTokensPremium.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      /// 🔄 Botão de atualizar
                      IconButton(
                        onPressed: _isRefreshing ? null : _refreshWalletData,
                        icon: _isRefreshing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: VelloTokensPremium.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.refresh,
                                color: VelloTokensPremium.white,
                              ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: VelloTokensPremium.spaceXL),
                  
                  /// 💰 Saldo principal
                  if (_isLoadingWallet)
                    /// ⏳ Loading do saldo
                    const Center(
                      child: CircularProgressIndicator(
                        color: VelloTokensPremium.white,
                      ),
                    )
                  else if (_wallet != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 💰 Pontos disponíveis
                        const Text(
                          'Pontos Disponíveis',
                          style: TextStyle(
                            color: VelloTokensPremium.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            /// 🌟 Ícone de pontos
                            const Icon(
                              Icons.stars,
                              color: VelloTokensPremium.warning,
                              size: 32,
                            ),
                            const SizedBox(width: VelloTokensPremium.spaceS),
                            /// 🔢 Valor dos pontos
                            Text(
                              '${_wallet!.availableBalance.toStringAsFixed(0)} pts',
                              style: const TextStyle(
                                color: VelloTokensPremium.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: VelloTokensPremium.spaceL),
                        
                        /// 📊 Estatísticas em linha
                        Row(
                          children: [
                            /// 📈 Total ganho
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.trending_up,
                                label: 'Total Ganho',
                                value: '${_wallet!.totalEarned.toStringAsFixed(0)} pts',
                              ),
                            ),
                            /// 📏 Divisor
                            Container(
                              width: 1,
                              height: 40,
                              color: VelloTokensPremium.white.withOpacity(0.3),
                            ),
                            /// 📉 Total resgatado
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.redeem,
                                label: 'Total Resgatado',
                                value: '${_wallet!.totalRedeemed.toStringAsFixed(0)} pts',
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    /// ❌ Erro no carregamento
                    const Center(
                      child: Text(
                        '❌ Erro ao carregar saldo',
                        style: TextStyle(
                          color: VelloTokensPremium.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 📊 Constrói item de estatística
  /// 🎨 Componente para estatísticas do card principal
  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: VelloTokensPremium.white70,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: VelloTokensPremium.white70,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: VelloTokensPremium.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// 🎯 Constrói seção de ações rápidas
  /// 🔧 Botões para funcionalidades principais
  Widget _buildQuickActions() {
    return SlideTransition(
      position: _cardSlideAnimation,
      child: FadeTransition(
        opacity: _cardFadeAnimation,
        child: VelloCard.standard(
          margin: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceM),
          child: Padding(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🏷️ Título da seção
                Text(
                  'Ações Rápidas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceM),
                
                /// 🎯 Botões de ação
                Row(
                  children: [
                    /// 💸 Botão usar pontos
                    Expanded(
                      child: VelloButton.outlined(
                        text: 'Usar Pontos',
                        icon: Icons.redeem,
                        onPressed: _showUsePointsDialog,
                        size: VelloButtonSize.small,
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceM),
                    /// 🎁 Botão ganhar pontos
                    Expanded(
                      child: VelloButton.primary(
                        text: 'Ganhar Pontos',
                        icon: Icons.card_giftcard,
                        onPressed: _showEarnPointsInfo,
                        size: VelloButtonSize.small,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 📋 Constrói seção de histórico de transações
  /// 🔧 Lista de transações recentes com design premium
  Widget _buildTransactionHistory() {
    return SlideTransition(
      position: _cardSlideAnimation,
      child: FadeTransition(
        opacity: _cardFadeAnimation,
        child: VelloCard.standard(
          margin: const EdgeInsets.all(VelloTokensPremium.spaceM),
          child: Padding(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 📋 Header da seção
                Row(
                  children: [
                    Text(
                      'Histórico de Pontos',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    /// 🔗 Botão ver todos
                    TextButton(
                      onPressed: _showFullHistory,
                      child: const Text('Ver todos'),
                    ),
                  ],
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceM),
                
                /// 📋 Lista de transações
                if (_isLoadingTransactions)
                  /// ⏳ Loading das transações
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(VelloTokensPremium.spaceXL),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_transactions.isNotEmpty)
                  /// 📋 Lista de transações
                  Column(
                    children: _transactions
                        .take(5) // 🔢 Limita a 5 transações recentes
                        .map((transaction) => _buildTransactionItem(transaction))
                        .toList(),
                  )
                else
                  /// 📱 Estado vazio
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.history,
                            size: 48,
                            color: VelloTokensPremium.textSecondary,
                          ),
                          const SizedBox(height: VelloTokensPremium.spaceM),
                          Text(
                            'Nenhuma transação ainda',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: VelloTokensPremium.textSecondary,
                            ),
                          ),
                          const SizedBox(height: VelloTokensPremium.spaceS),
                          Text(
                            'Faça uma viagem para começar a ganhar pontos!',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: VelloTokensPremium.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 📋 Constrói item individual de transação
  /// 🎨 Design consistente para cada transação
  Widget _buildTransactionItem(VelloPoints transaction) {
    final isPositive = transaction.amount > 0;
    final color = isPositive ? VelloTokensPremium.success : VelloTokensPremium.danger;
    final icon = _getTransactionIcon(transaction.type);
    
    return Container(
      margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceS),
      padding: const EdgeInsets.all(VelloTokensPremium.spaceM),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusSmall,
        border: Border.all(
          color: color.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          /// 🎨 Ícone da transação
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusSmall,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          
          const SizedBox(width: VelloTokensPremium.spaceM),
          
          /// 📝 Informações da transação
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTransactionDate(transaction.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          /// 💰 Valor da transação
          Text(
            '${isPositive ? '+' : ''}${transaction.amount.toStringAsFixed(0)} pts',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// 🎨 Obtém ícone para tipo de transação
  /// 🔧 Ícones específicos para cada tipo
  IconData _getTransactionIcon(PointsTransactionType type) {
    switch (type) {
      case PointsTransactionType.ride:
        return Icons.directions_car;
      case PointsTransactionType.rating:
        return Icons.star;
      case PointsTransactionType.referral:
        return Icons.person_add;
      case PointsTransactionType.redemption:
        return Icons.redeem;
      case PointsTransactionType.bonus:
        return Icons.card_giftcard;
      case PointsTransactionType.refund:
        return Icons.undo;
    }
  }

  /// 📅 Formata data da transação
  /// 🎨 Formato amigável para exibição
  String _formatTransactionDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Hoje às ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Ontem';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} dias atrás';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// 💸 Exibe diálogo para usar pontos
  /// 🎨 Modal para resgate de pontos
  void _showUsePointsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💸 Usar Pontos'),
        content: const Text(
          'Você pode usar seus pontos para obter descontos nas suas próximas viagens!\n\n'
          '• 100 pontos = R\$ 5,00 de desconto\n'
          '• O desconto é aplicado automaticamente na cotação\n'
          '• Pontos não expiram',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusMedium,
        ),
      ),
    );
  }

  /// 🎁 Exibe informações sobre como ganhar pontos
  /// 📚 Modal educativo sobre o programa
  void _showEarnPointsInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎁 Como Ganhar Pontos'),
        content: const Text(
          'Ganhe pontos Vello de várias formas:\n\n'
          '🚗 Viagens: 50 pontos + 1 ponto por R\$ 2,00\n'
          '⭐ Avaliação 5 estrelas: +25 pontos bônus\n'
          '👥 Indique amigos: 100 pontos por indicação\n'
          '🎉 Promoções especiais: pontos extras\n\n'
          'Continue usando o Vello para acumular mais pontos!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusMedium,
        ),
      ),
    );
  }

  /// 📋 Navega para histórico completo
  /// 🔗 Abre tela com todas as transações
  void _showFullHistory() {
    Navigator.pushNamed(context, '/points-history', arguments: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// 🎨 AppBar personalizada
      appBar: AppBar(
        title: const Text(
          'Carteira de Pontos',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: VelloTokensPremium.brandPrimary,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
      ),
      /// 🎨 Fundo com gradiente sutil
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              VelloTokensPremium.brandPrimary.withOpacity(0.05),
              VelloTokensPremium.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _refreshWalletData,
          color: VelloTokensPremium.brandPrimary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                /// 💳 Card principal do saldo
                _buildBalanceCard(),
                
                const SizedBox(height: VelloTokensPremium.spaceM),
                
                /// 🎯 Ações rápidas
                _buildQuickActions(),
                
                const SizedBox(height: VelloTokensPremium.spaceM),
                
                /// 📋 Histórico de transações
                _buildTransactionHistory(),
                
                /// 📏 Espaço final para scroll
                const SizedBox(height: VelloTokensPremium.spaceXL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}