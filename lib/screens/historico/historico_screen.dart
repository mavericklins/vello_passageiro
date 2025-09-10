import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../services/ride_request_service.dart';

/// 📖 TELA DE HISTÓRICO DE VIAGENS
/// Classe principal que exibe o histórico completo de viagens do usuário
/// ✅ Funciona com filtros, estatísticas e carregamento dinâmico
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

/// 🔧 ESTADO DA TELA DE HISTÓRICO
/// Gerencia dados das viagens, filtros e animações
/// ⚠️ Importante: Controla loading states e dispose de resources
class _HistoricoScreenState extends State<HistoricoScreen> 
    with TickerProviderStateMixin {
  
  // 🎬 CONTROLADOR DE ANIMAÇÃO
  /// ✅ Controlador para animação de fade da tela
  late AnimationController _fadeController;
  /// 📱 Animação de fade para entrada suave
  late Animation<double> _fadeAnimation;
  
  // 💾 DADOS DA TELA
  /// 📋 Lista de viagens do usuário
  List<Map<String, dynamic>> _rides = [];
  /// ⏳ Estado de carregamento dos dados
  bool _isLoading = true;
  /// 🎛️ Filtro atualmente selecionado
  String _selectedFilter = 'Todas';

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura animações e carrega dados das viagens
  /// ✅ Executa automaticamente ao abrir a tela
  @override
  void initState() {
    super.initState();
    
    // 🎬 Configuração da animação de fade
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));
    
    // 💾 Carrega histórico de viagens
    _loadRideHistory();
    // 🚀 Inicia animação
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

  /// 💾 CARREGAMENTO DO HISTÓRICO DE VIAGENS
  /// Busca e carrega todas as viagens do usuário do Firebase
  /// ✅ Funciona com tratamento de erros e loading states
  /// ❌ Em caso de erro, define loading como false
  Future<void> _loadRideHistory() async {
    try {
      // 🔗 Instância do serviço de viagens
      final rideService = RideRequestService();
      // 📱 Busca até 50 viagens mais recentes
      final rides = await rideService.getRideHistory(limit: 50);
      
      // ✅ Se widget ainda está montado, atualiza estado
      if (mounted) {
        setState(() {
          _rides = rides;
          _isLoading = false;
        });
      }
    } catch (e) {
      // ❌ Em caso de erro, apenas para o loading
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói toda a tela de histórico com filtros e lista
  /// ✅ Retorna interface responsiva com animações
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
                        // 📖 Ícone da tela
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientPrimary,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.history,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📝 Título da tela
                        Text(
                          'Histórico de Viagens',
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
                
                // 🎛️ SEÇÃO DE FILTROS PREMIUM
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                    child: _buildFilterSection(),
                  ),
                ),
                
                // 📊 ESTATÍSTICAS RÁPIDAS
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: VelloTokensPremium.spaceLG,
                    ),
                    child: _buildStatsSection(),
                  ),
                ),
                
                // 📋 LISTA DE VIAGENS
                if (_isLoading)
                  // ⏳ Estado de carregamento
                  SliverToBoxAdapter(child: _buildLoadingState())
                else if (_rides.isEmpty)
                  // 📭 Estado vazio
                  SliverToBoxAdapter(child: _buildEmptyState())
                else
                  // ✅ Lista com viagens
                  SliverPadding(
                    padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final ride = _rides[index];
                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: VelloTokensPremium.spaceLG,
                            ),
                            child: _buildRideCard(ride, index),
                          );
                        },
                        childCount: _getFilteredRides().length,
                      ),
                    ),
                  ),
                
                // 📏 Espaçamento final
                const SliverToBoxAdapter(
                  child: SizedBox(height: VelloTokensPremium.space6XL),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🎛️ CONSTRUÇÃO DA SEÇÃO DE FILTROS
  /// Cria chips de filtro para categorizar viagens
  /// ✅ Retorna widget com filtros interativos
  Widget _buildFilterSection() {
    // 📋 Lista de filtros disponíveis
    final filters = ['Todas', 'Concluídas', 'Canceladas', 'Este Mês'];
    
    return GlassContainer(
      intensity: GlassIntensity.light,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📝 Título da seção
          Text(
            'Filtrar por',
            style: VelloTokensPremium.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          // 🎯 Chips de filtro
          Wrap(
            spacing: VelloTokensPremium.spaceSM,
            children: filters.map((filter) {
              final isSelected = filter == _selectedFilter;
              return FilterChip(
                label: Text(filter),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                },
                backgroundColor: VelloTokensPremium.white,
                selectedColor: VelloTokensPremium.brandPrimaryPrimary.withOpacity(0.1),
                checkmarkColor: VelloTokensPremium.brandPrimaryPrimary,
                labelStyle: VelloTokensPremium.labelMedium.copyWith(
                  color: isSelected 
                    ? VelloTokensPremium.brandPrimaryPrimary 
                    : VelloTokensPremium.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: VelloTokensPremium.radiusFull,
                  side: BorderSide(
                    color: isSelected 
                      ? VelloTokensPremium.brandPrimaryPrimary 
                      : VelloTokensPremium.slate300,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// 📊 CONSTRUÇÃO DA SEÇÃO DE ESTATÍSTICAS
  /// Cria resumo estatístico das viagens do usuário
  /// ✅ Retorna widget com dados calculados dinamicamente
  Widget _buildStatsSection() {
    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📊 Cabeçalho da seção
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: VelloTokensPremium.gradientSecondary,
                  borderRadius: VelloTokensPremium.radiusMD,
                ),
                child: const Icon(
                  Icons.analytics,
                  color: VelloTokensPremium.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: VelloTokensPremium.spaceMD),
              Text(
                'Suas Estatísticas',
                style: VelloTokensPremium.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: VelloTokensPremium.spaceXL),
          // 📊 Primeira linha de estatísticas
          Row(
            children: [
              // 🚗 Total de viagens
              Expanded(child: _buildStatItem(
                icon: Icons.directions_car,
                label: 'Total de Viagens',
                value: '${_rides.length}',
                color: VelloTokensPremium.brandPrimaryPrimary,
              )),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // 💰 Valor total gasto
              Expanded(child: _buildStatItem(
                icon: Icons.payments,
                label: 'Valor Total',
                value: 'R\$ ${_calculateTotalSpent().toStringAsFixed(2)}',
                color: VelloTokensPremium.brandPrimarySuccess,
              )),
            ],
          ),
          const SizedBox(height: VelloTokensPremium.spaceLG),
          // 📊 Segunda linha de estatísticas
          Row(
            children: [
              // 🛣️ Distância total
              Expanded(child: _buildStatItem(
                icon: Icons.route,
                label: 'Distância Total',
                value: '${_calculateTotalDistance().toStringAsFixed(1)} km',
                color: VelloTokensPremium.brandPrimarySecondary,
              )),
              const SizedBox(width: VelloTokensPremium.spaceLG),
              // ⭐ Avaliação média
              Expanded(child: _buildStatItem(
                icon: Icons.star,
                label: 'Avaliação Média',
                value: '${_calculateAverageRating().toStringAsFixed(1)}',
                color: VelloTokensPremium.brandPrimaryWarning,
              )),
            ],
          ),
        ],
      ),
    );
  }

  /// 📈 CONSTRUÇÃO DE ITEM ESTATÍSTICO
  /// Cria um card individual com estatística específica
  /// ✅ Retorna widget estilizado com ícone e dados
  /// @param icon Ícone da estatística
  /// @param label Rótulo explicativo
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
      ),
      child: Column(
        children: [
          // 🎨 Ícone colorido
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: VelloTokensPremium.radiusMD,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          // 📊 Valor da estatística
          Text(
            value,
            style: VelloTokensPremium.headlineSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VelloTokensPremium.spaceXS),
          // 📝 Label da estatística
          Text(
            label,
            style: VelloTokensPremium.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 🚗 CONSTRUÇÃO DO CARTÃO DE VIAGEM
  /// Cria card individual para cada viagem do histórico
  /// ✅ Retorna widget com informações completas da viagem
  /// @param ride Dados da viagem
  /// @param index Índice na lista (para animações)
  Widget _buildRideCard(Map<String, dynamic> ride, int index) {
    // 📅 Tratamento seguro da data
    DateTime? rideDate;
    try {
      if (ride['timestamp'] != null) {
        rideDate = (ride['timestamp'] as Timestamp).toDate();
      }
    } catch (e) {
      // ❌ Em caso de erro, usa data atual
      rideDate = DateTime.now();
    }

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: VelloTokensPremium.curveDefault,
      builder: (context, animation, child) {
        return Transform.scale(
          scale: animation,
          child: GlassContainer(
            intensity: GlassIntensity.medium,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🚗 Cabeçalho da viagem
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 📍 Ícone e status
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getRideStatusColor(ride['status'] ?? 'completed').withOpacity(0.1),
                            borderRadius: VelloTokensPremium.radiusMD,
                          ),
                          child: Icon(
                            _getRideStatusIcon(ride['status'] ?? 'completed'),
                            color: _getRideStatusColor(ride['status'] ?? 'completed'),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceMD),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getRideStatusText(ride['status'] ?? 'completed'),
                              style: VelloTokensPremium.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color: _getRideStatusColor(ride['status'] ?? 'completed'),
                              ),
                            ),
                            if (rideDate != null)
                              Text(
                                '${rideDate.day}/${rideDate.month}/${rideDate.year} - ${rideDate.hour.toString().padLeft(2, '0')}:${rideDate.minute.toString().padLeft(2, '0')}',
                                style: VelloTokensPremium.bodySmall.copyWith(
                                  color: VelloTokensPremium.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    // 💰 Valor da viagem
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VelloTokensPremium.spaceMD,
                        vertical: VelloTokensPremium.spaceXS,
                      ),
                      decoration: BoxDecoration(
                        gradient: VelloTokensPremium.gradientSuccess,
                        borderRadius: VelloTokensPremium.radiusFull,
                      ),
                      child: Text(
                        'R\$ ${(ride['price'] ?? 0.0).toStringAsFixed(2)}',
                        style: VelloTokensPremium.labelMedium.copyWith(
                          color: VelloTokensPremium.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // 📍 Origem e destino
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                  decoration: BoxDecoration(
                    color: VelloTokensPremium.slate50,
                    borderRadius: VelloTokensPremium.radiusLG,
                  ),
                  child: Column(
                    children: [
                      // 🟢 Origem
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: VelloTokensPremium.brandPrimarySuccess,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: VelloTokensPremium.spaceMD),
                          Expanded(
                            child: Text(
                              ride['pickupAddress'] ?? 'Endereço de origem',
                              style: VelloTokensPremium.bodyMedium.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // ⋮ Linha conectora
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        child: Column(
                          children: List.generate(3, (index) => Container(
                            width: 2,
                            height: 4,
                            margin: const EdgeInsets.symmetric(vertical: 1),
                            decoration: BoxDecoration(
                              color: VelloTokensPremium.slate300,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          )),
                        ),
                      ),
                      // 🔴 Destino
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: VelloTokensPremium.brandPrimaryError,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: VelloTokensPremium.spaceMD),
                          Expanded(
                            child: Text(
                              ride['dropoffAddress'] ?? 'Endereço de destino',
                              style: VelloTokensPremium.bodyMedium.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: VelloTokensPremium.spaceLG),
                
                // 📊 Informações adicionais
                Row(
                  children: [
                    // 🛣️ Distância
                    Expanded(
                      child: _buildRideInfoItem(
                        icon: Icons.straighten,
                        label: 'Distância',
                        value: '${(ride['distance'] ?? 0.0).toStringAsFixed(1)} km',
                        color: VelloTokensPremium.brandPrimarySecondary,
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    // ⏱️ Duração
                    Expanded(
                      child: _buildRideInfoItem(
                        icon: Icons.schedule,
                        label: 'Duração',
                        value: '${ride['duration'] ?? 0} min',
                        color: VelloTokensPremium.brandPrimaryWarning,
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    // ⭐ Avaliação
                    Expanded(
                      child: _buildRideInfoItem(
                        icon: Icons.star,
                        label: 'Avaliação',
                        value: '${ride['rating'] ?? 0.0}',
                        color: VelloTokensPremium.brandPrimaryAccent,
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

  /// 📊 CONSTRUÇÃO DE ITEM DE INFORMAÇÃO DE VIAGEM
  /// Cria pequenos cards com dados específicos da viagem
  /// ✅ Retorna widget compacto com ícone e informação
  /// @param icon Ícone da informação
  /// @param label Rótulo da informação
  /// @param value Valor da informação
  /// @param color Cor temática
  Widget _buildRideInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: VelloTokensPremium.radiusMD,
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: VelloTokensPremium.spaceXS),
          Text(
            value,
            style: VelloTokensPremium.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: VelloTokensPremium.labelSmall.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// ⏳ CONSTRUÇÃO DO ESTADO DE CARREGAMENTO
  /// Exibe indicador while dados estão sendo carregados
  /// ✅ Retorna widget com spinner e mensagem
  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
      child: Column(
        children: [
          const CircularProgressIndicator(
            color: VelloTokensPremium.brandPrimaryPrimary,
            strokeWidth: 3,
          ),
          const SizedBox(height: VelloTokensPremium.spaceXL),
          Text(
            'Carregando seu histórico...',
            style: VelloTokensPremium.bodyLarge.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// 📭 CONSTRUÇÃO DO ESTADO VAZIO
  /// Exibe mensagem quando não há viagens para mostrar
  /// ✅ Retorna widget informativo e amigável
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.space6XL),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            decoration: BoxDecoration(
              gradient: VelloTokensPremium.gradientSecondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history,
              color: VelloTokensPremium.white,
              size: 48,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceXL),
          Text(
            'Nenhuma viagem encontrada',
            style: VelloTokensPremium.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: VelloTokensPremium.spaceMD),
          Text(
            'Suas viagens aparecerão aqui após serem realizadas.',
            style: VelloTokensPremium.bodyLarge.copyWith(
              color: VelloTokensPremium.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 🎛️ FILTROS DE VIAGENS
  /// Aplica filtro selecionado na lista de viagens
  /// ✅ Retorna lista filtrada baseada na seleção atual
  List<Map<String, dynamic>> _getFilteredRides() {
    switch (_selectedFilter) {
      case 'Concluídas':
        return _rides.where((ride) => ride['status'] == 'completed').toList();
      case 'Canceladas':
        return _rides.where((ride) => ride['status'] == 'cancelled').toList();
      case 'Este Mês':
        final now = DateTime.now();
        return _rides.where((ride) {
          try {
            final rideDate = (ride['timestamp'] as Timestamp).toDate();
            return rideDate.month == now.month && rideDate.year == now.year;
          } catch (e) {
            return false;
          }
        }).toList();
      default:
        return _rides;
    }
  }

  /// 💰 CÁLCULO DO VALOR TOTAL GASTO
  /// Soma todos os valores das viagens do usuário
  /// ✅ Retorna valor total com segurança contra null
  double _calculateTotalSpent() {
    return _rides.fold(0.0, (sum, ride) => sum + (ride['price'] ?? 0.0));
  }

  /// 🛣️ CÁLCULO DA DISTÂNCIA TOTAL
  /// Soma todas as distâncias das viagens do usuário
  /// ✅ Retorna distância total com segurança contra null
  double _calculateTotalDistance() {
    return _rides.fold(0.0, (sum, ride) => sum + (ride['distance'] ?? 0.0));
  }

  /// ⭐ CÁLCULO DA AVALIAÇÃO MÉDIA
  /// Calcula média das avaliações das viagens
  /// ✅ Retorna média com tratamento de divisão por zero
  double _calculateAverageRating() {
    if (_rides.isEmpty) return 0.0;
    final ratings = _rides.where((ride) => ride['rating'] != null);
    if (ratings.isEmpty) return 0.0;
    return ratings.fold(0.0, (sum, ride) => sum + ride['rating']) / ratings.length;
  }

  /// 🎨 OBTENÇÃO DA COR DO STATUS DA VIAGEM
  /// Retorna cor apropriada baseada no status
  /// ✅ Funciona com fallback para status desconhecidos
  /// @param status Status da viagem
  Color _getRideStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return VelloTokensPremium.brandPrimarySuccess;
      case 'cancelled':
        return VelloTokensPremium.brandPrimaryError;
      case 'in_progress':
        return VelloTokensPremium.brandPrimaryWarning;
      default:
        return VelloTokensPremium.brandPrimarySecondary;
    }
  }

  /// 🔷 OBTENÇÃO DO ÍCONE DO STATUS DA VIAGEM
  /// Retorna ícone apropriado baseado no status
  /// ✅ Funciona com fallback para status desconhecidos
  /// @param status Status da viagem
  IconData _getRideStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'in_progress':
        return Icons.schedule;
      default:
        return Icons.info;
    }
  }

  /// 📝 OBTENÇÃO DO TEXTO DO STATUS DA VIAGEM
  /// Retorna texto legível para o status
  /// ✅ Funciona com fallback para status desconhecidos
  /// @param status Status da viagem
  String _getRideStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Concluída';
      case 'cancelled':
        return 'Cancelada';
      case 'in_progress':
        return 'Em Andamento';
      default:
        return 'Indefinido';
    }
  }
}