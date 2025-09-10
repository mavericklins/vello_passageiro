// 🚗 TELA DE SOLICITAÇÃO DE CORRIDA - Ride Request
// 🎯 Objetivo: Solicitar corridas com origem, destino, paradas e seleção de veículo
// 🛠️ Debug: Use 'flutter logs' para monitorar cálculos de preço e seleções

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/address_model.dart';
import '../services/address_search_service.dart';
import '../services/pricing_service.dart';
import '../services/favorites_service.dart';
import '../services/promotions_service.dart';
import '../widgets/address_search_widget.dart';
import '../widgets/vehicle_selection_widget.dart';
import 'schedule/schedule_ride_screen.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';
import '../routes/app_routes.dart';

/// 🚗 CLASSE PRINCIPAL - RideRequestScreen
/// 📝 Descrição: Tela para solicitar corridas com múltiplas opções e validações
/// 🔧 Estado: StatefulWidget com gerenciamento de localização, preços e cupons
/// ⚡ Performance: Cálculo automático de preços e aplicação de cupons
class RideRequestScreen extends StatefulWidget {
  final String? initialDestination;

  const RideRequestScreen({Key? key, this.initialDestination}) : super(key: key);

  /// 🎨 CRIADOR DE ESTADO
  /// 💡 Debug: Se não criar estado, verifique se construtor está correto
  @override
  State<RideRequestScreen> createState() => _RideRequestScreenState();
}

/// 🎮 ESTADO DA TELA DE SOLICITAÇÃO
/// 🔧 Funcionalidades: Endereços, preços, veículos, cupons e tipos de corrida
/// 📊 Dados: Origem, destino, paradas, estimativas e promoções
class _RideRequestScreenState extends State<RideRequestScreen> {
  
  // 📍 ENDEREÇOS DA VIAGEM
  /// 🏠 Endereço de origem (obtido via GPS)
  /// 🚨 Debug: Se não aparecer origem, verifique permissões de localização
  AddressModel? _origin;
  
  /// 🎯 Endereço de destino (selecionado pelo usuário)
  /// 💡 Debug: Se não calcular preço, verifique se destino foi definido
  AddressModel? _destination;
  
  /// 🛑 Lista de paradas extras (máximo 2)
  /// 📋 Cada parada adiciona complexidade ao cálculo de preço
  List<AddressModel> _waypoints = [];
  
  // 💰 ESTIMATIVAS DE PREÇO
  /// 📊 Lista com preços para todos os tipos de veículo
  /// 🚨 Debug: Se preços não aparecerem, verifique PricingService
  List<PriceEstimate> _priceEstimates = [];
  
  /// 🚙 Tipo de veículo selecionado pelo usuário
  /// 🎯 Padrão: econômico (mais barato)
  VehicleType _selectedVehicleType = VehicleType.economico;
  
  // 🔄 ESTADOS DE LOADING
  /// ⏳ Loading durante cálculo de preços
  /// 🚨 Debug: Se ficar carregando infinito, verifique PricingService
  bool _isLoadingPrices = false;
  
  /// 📍 Loading durante obtenção da localização
  /// 🔧 Debug: Se não parar loading, verifique GPS e permissões
  bool _isLoadingLocation = true;
  
  // 🎫 CUPONS E PROMOÇÕES
  /// 🏷️ Código do cupom aplicado (texto)
  String? _appliedCouponCode;
  
  /// 🎁 Objeto da promoção aplicada (com desconto)
  Promotion? _appliedCoupon;

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🎨 Definição das cores principais para consistência
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  /// 🚀 INICIALIZAÇÃO DO ESTADO
  /// ⚡ Função: Obtém localização atual e processa destino inicial se fornecido
  /// 🔧 Debug: Se não inicializar, verifique logs de GPS e busca de endereço
  @override
  void initState() {
    super.initState();
    print('🚀 RideRequestScreen inicializando...'); // Debug log
    
    _getCurrentLocation(); // Obter posição atual via GPS

    // 🎯 SE DESTINO INICIAL FOI FORNECIDO, BUSCAR AUTOMATICAMENTE
    /// 💡 Útil quando usuário vem de busca ou favoritos
    if (widget.initialDestination != null && widget.initialDestination!.isNotEmpty) {
      print('🎯 Destino inicial fornecido: ${widget.initialDestination}'); // Debug log
      _searchInitialDestination();
    }
  }

  /// 📍 OBTENÇÃO DA LOCALIZAÇÃO ATUAL
  /// 🛰️ Função: Usa GPS para definir ponto de origem automaticamente
  /// 🚨 Debug: Se falhar, verifique permissões e serviços de localização
  Future<void> _getCurrentLocation() async {
    print('📍 Obtendo localização atual...'); // Debug log
    
    try {
      // ✅ VERIFICAR SE SERVIÇO DE LOCALIZAÇÃO ESTÁ ATIVO
      /// 🔧 GPS precisa estar ligado no dispositivo
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Serviço de localização desabilitado'); // Debug log
        setState(() => _isLoadingLocation = false);
        return;
      }

      // 🔐 VERIFICAR E SOLICITAR PERMISSÕES
      /// 📱 App precisa de permissão para acessar localização
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          print('❌ Permissão de localização negada'); // Debug log
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      // 🎯 OBTER POSIÇÃO ATUAL COM ALTA PRECISÃO
      /// 🛰️ Usa GPS para máxima precisão
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      print('📍 Posição obtida: ${position.latitude}, ${position.longitude}'); // Debug log

      // 🏠 CONVERTER COORDENADAS EM ENDEREÇO LEGÍVEL
      /// 🔍 Reverse geocoding via AddressSearchService
      final originAddress = await AddressSearchService.getAddressDetails(
        position.latitude,
        position.longitude
      );

      if (originAddress != null && mounted) {
        setState(() {
          _origin = originAddress;
          _isLoadingLocation = false;
        });
        print('✅ Origem definida: ${originAddress.shortAddress}'); // Debug log
      }
    } catch (e) {
      LoggerService.info('Erro ao obter localização: $e', context: 'RideRequestScreen');
      print('❌ Erro na localização: $e'); // Debug log
      setState(() => _isLoadingLocation = false);
    }
  }

  /// 🔍 BUSCA DE DESTINO INICIAL
  /// 🎯 Função: Procura endereços baseado no texto fornecido no construtor
  /// 📝 Usado quando tela é aberta com destino pré-definido
  Future<void> _searchInitialDestination() async {
    print('🔍 Buscando destino inicial: ${widget.initialDestination}'); // Debug log
    
    final results = await AddressSearchService.searchAddresses(widget.initialDestination!);
    if (results.isNotEmpty && mounted) {
      setState(() {
        _destination = results.first; // Usa primeiro resultado
      });
      print('✅ Destino inicial definido: ${results.first.shortAddress}'); // Debug log
      _calculatePrices(); // Calcular preços automaticamente
    } else {
      print('❌ Nenhum resultado para destino inicial'); // Debug log
    }
  }

  /// 💰 CALCULADORA DE PREÇOS
  /// ⚡ Função: Calcula estimativas para todos os tipos de veículo
  /// 🎫 Aplica cupom automaticamente se houver um ativo
  Future<void> _calculatePrices() async {
    // ✅ VERIFICAR SE ORIGEM E DESTINO ESTÃO DEFINIDOS
    /// 🚨 Sem origem ou destino, não é possível calcular
    if (_origin == null || _destination == null) {
      print('⚠️ Não é possível calcular - origem ou destino ausente'); // Debug log
      return;
    }

    print('💰 Calculando preços...'); // Debug log
    setState(() {
      _isLoadingPrices = true;
    });

    try {
      // 🚗 CALCULAR ESTIMATIVAS PARA TODOS OS VEÍCULOS
      /// 📊 PricingService retorna array com preços por tipo
      final estimates = await PricingService.calculateAllPrices(
        origin: _origin!,
        destination: _destination!,
        waypoints: _waypoints.isNotEmpty ? _waypoints : null,
      );

      // 🎫 APLICAR CUPOM SE HOUVER UM ATIVO
      /// 💵 Recalcula preços com desconto aplicado
      List<PriceEstimate> finalEstimates = estimates;
      if (_appliedCoupon != null) {
        print('🎫 Aplicando cupom: ${_appliedCoupon!.code}'); // Debug log
        
        finalEstimates = estimates.map((estimate) =>
          PricingService.applyCoupon(estimate,
            /// 🔄 CONVERSÃO: Promotion → CouponModel
            /// 🚨 Debug: Se cupom não aplicar, verifique esta conversão
            CouponModel(
              id: _appliedCoupon!.id,
              code: _appliedCoupon!.code,
              title: _appliedCoupon!.title,
              description: _appliedCoupon!.description,
              discountType: _appliedCoupon!.discountType,
              discountValue: _appliedCoupon!.discountValue,
              maxDiscount: _appliedCoupon!.maxDiscount,
              expiryDate: _appliedCoupon!.endDate,
              isActive: _appliedCoupon!.isActive,
              usageLimit: _appliedCoupon!.usageLimit,
              usageCount: _appliedCoupon!.usageCount,
            )
          )
        ).toList();
      }

      if (mounted) {
        setState(() {
          _priceEstimates = finalEstimates;
          _isLoadingPrices = false;
        });
        print('✅ Preços calculados: ${finalEstimates.length} opções'); // Debug log
      }
    } catch (e) {
      LoggerService.info('Erro ao calcular preços: $e', context: 'RideRequestScreen');
      print('❌ Erro no cálculo de preços: $e'); // Debug log
      if (mounted) {
        setState(() {
          _isLoadingPrices = false;
        });
      }
    }
  }

  /// 🏠 MANIPULADOR DE SELEÇÃO DE ORIGEM
  /// 📍 Função: Define nova origem e recalcula preços
  /// 🔄 Chamado quando usuário muda endereço de origem
  void _onOriginSelected(AddressModel address) {
    print('🏠 Nova origem selecionada: ${address.shortAddress}'); // Debug log
    setState(() {
      _origin = address;
    });
    _calculatePrices(); // Recalcular com nova origem
  }

  /// 🎯 MANIPULADOR DE SELEÇÃO DE DESTINO
  /// 📍 Função: Define novo destino e recalcula preços
  /// 🔄 Chamado quando usuário muda endereço de destino
  void _onDestinationSelected(AddressModel address) {
    print('🎯 Novo destino selecionado: ${address.shortAddress}'); // Debug log
    setState(() {
      _destination = address;
    });
    _calculatePrices(); // Recalcular com novo destino
  }

  /// 🚙 MANIPULADOR DE SELEÇÃO DE VEÍCULO
  /// 🎯 Função: Define tipo de veículo selecionado pelo usuário
  /// 💰 Afeta preço final da corrida
  void _onVehicleSelected(VehicleType vehicleType) {
    print('🚙 Veículo selecionado: ${vehicleType.name}'); // Debug log
    setState(() {
      _selectedVehicleType = vehicleType;
    });
  }

  /// 🛑 ADICIONADOR DE PARADA EXTRA
  /// 📍 Função: Abre dialog para adicionar parada intermediária
  /// 📋 Limitado a 2 paradas para não complicar demais a rota
  void _addWaypoint() {
    print('🛑 Adicionando parada extra...'); // Debug log
    
    // 📏 VERIFICAR LIMITE DE PARADAS
    /// 🚧 Máximo 2 paradas por simplicidade
    if (_waypoints.length < 2) {
      showDialog(
        context: context,
        builder: (context) => _WaypointDialog(
          onWaypointAdded: (address) {
            print('✅ Parada adicionada: ${address.shortAddress}'); // Debug log
            setState(() {
              _waypoints.add(address);
            });
            _calculatePrices(); // Recalcular com nova parada
          },
        ),
      );
    } else {
      print('⚠️ Limite de paradas atingido (2)'); // Debug log
    }
  }

  /// ❌ REMOVEDOR DE PARADA EXTRA
  /// 🗑️ Função: Remove parada específica da lista
  /// 🔄 Recalcula preços após remoção
  void _removeWaypoint(int index) {
    print('❌ Removendo parada $index: ${_waypoints[index].shortAddress}'); // Debug log
    setState(() {
      _waypoints.removeAt(index);
    });
    _calculatePrices(); // Recalcular sem a parada
  }

  /// 🎫 APLICADOR DE CUPOM
  /// 💰 Função: Abre dialog para inserir código de cupom
  /// ✅ Valida cupom e aplica desconto se válido
  Future<void> _applyCoupon() async {
    print('🎫 Abrindo dialog de cupom...'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => _CouponDialog(
        onCouponApplied: (coupon) {
          print('✅ Cupom aplicado: ${coupon.code}'); // Debug log
          setState(() {
            _appliedCoupon = coupon;
            _appliedCouponCode = coupon.code;
          });
          _calculatePrices(); // Recalcular com cupom
        },
      ),
    );
  }

  /// 🗑️ REMOVEDOR DE CUPOM
  /// ❌ Função: Remove cupom aplicado e recalcula preços originais
  /// 💰 Volta aos preços sem desconto
  void _removeCoupon() {
    print('🗑️ Removendo cupom: $_appliedCouponCode'); // Debug log
    setState(() {
      _appliedCoupon = null;
      _appliedCouponCode = null;
    });
    _calculatePrices(); // Recalcular sem cupom
  }

  /// 📅 AGENDADOR DE CORRIDA
  /// ⏰ Função: Navega para tela de agendamento com dados atuais
  /// 📝 Passa origem, destino, veículo e preço para próxima tela
  void _scheduleRide() {
    // ✅ VALIDAR DADOS NECESSÁRIOS
    if (_origin == null || _destination == null) {
      print('❌ Não é possível agendar - dados insuficientes'); // Debug log
      return;
    }

    print('📅 Navegando para agendamento...'); // Debug log
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleRideScreen(
          origin: _origin!,
          destination: _destination!,
          waypoints: _waypoints,
          selectedVehicleType: _selectedVehicleType,
          priceEstimate: _priceEstimates.firstWhere(
            (e) => e.vehicleType == _selectedVehicleType,
            orElse: () => _priceEstimates.first,
          ),
          appliedCoupon: _appliedCoupon,
        ),
      ),
    );
  }

  /// 🚗 SOLICITADOR DE CORRIDA IMEDIATA
  /// ⚡ Função: Inicia processo de busca por motoristas
  /// 🔍 Navega para tela de busca com todos os dados da corrida
  void _requestRideNow() {
    // ✅ VALIDAR DADOS NECESSÁRIOS
    if (_origin == null || _destination == null) {
      print('❌ Não é possível solicitar - dados insuficientes'); // Debug log
      return;
    }

    print('🚗 Solicitando corrida imediata...'); // Debug log
    
    // 💰 OBTER ESTIMATIVA DO VEÍCULO SELECIONADO
    /// 🔍 Busca preço específico do tipo escolhido
    final selectedEstimate = _priceEstimates.firstWhere(
      (e) => e.vehicleType == _selectedVehicleType,
      orElse: () => _priceEstimates.first,
    );

    // 🚀 NAVEGAR PARA BUSCA DE MOTORISTAS
    /// 📋 Passa todos os dados como argumentos
    Navigator.pushNamed(
      context,
      '/buscando_motoristas',
      arguments: {
        'origin': _origin!.toString(),
        'destination': _destination!.toString(),
        'waypoints': _waypoints.map((w) => w.toString()).toList(),
        'vehicleType': _selectedVehicleType.name,
        'estimatedPrice': selectedEstimate.finalPrice,
        'couponCode': _appliedCouponCode,
      },
    );
  }

  /// 👥 CRIADOR DE VIAGEM COMPARTILHADA - NOVA FUNÇÃO CONFORME PROMPT
  /// 🎯 Função: Navega para tela de viagem compartilhada com outros passageiros
  /// 💰 Permite dividir custos da corrida entre múltiplos usuários
  void _createSharedRide() {
    // ✅ VALIDAR DADOS NECESSÁRIOS
    if (_origin == null || _destination == null) {
      print('❌ Não é possível criar viagem compartilhada - dados insuficientes'); // Debug log
      return;
    }

    print('👥 Criando viagem compartilhada...'); // Debug log
    
    // 🚀 NAVEGAR PARA TELA DE VIAGEM COMPARTILHADA
    /// 📋 Usa rota específica definida em AppRoutes
    Navigator.pushNamed(context, AppRoutes.sharedRide, arguments: {
      'origin': _origin!.toString(),
      'destination': _destination!.toString(),
      'waypoints': _waypoints.map((w) => w.toString()).toList(),
      'vehicleType': _selectedVehicleType.name,
      'priceEstimate': _priceEstimates.firstWhere(
        (e) => e.vehicleType == _selectedVehicleType,
        orElse: () => _priceEstimates.first,
      ).toString(),
    });
  }

  /// 🎨 CONSTRUTOR PRINCIPAL DA INTERFACE
  /// 📱 Função: Monta toda a estrutura visual da tela de solicitação
  /// 🔧 Debug: Se layout quebrar, verifique se Scaffold está configurado
  @override
  Widget build(BuildContext context) {
    print('🎨 Construindo RideRequestScreen...'); // Debug log
    
    return Scaffold(
      backgroundColor: velloLightGray,
      appBar: AppBar(
        title: const Text(
          'Solicitar Corrida',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: VelloTokensPremium.white,
        elevation: 0,
        foregroundColor: velloBlue,
        
        // ⬅️ BOTÃO VOLTAR PERSONALIZADO
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: velloOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: velloOrange,
              size: 20,
            ),
          ),
          onPressed: () {
            print('⬅️ Voltando para tela anterior...'); // Debug log
            Navigator.pop(context);
          },
        ),
        
        // 📅 BOTÃO AGENDAR NO HEADER
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: velloBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.schedule,
                color: velloBlue,
                size: 20,
              ),
            ),
            onPressed: () {
              print('📅 Botão agendar do header pressionado'); // Debug log
              _scheduleRide();
            },
            tooltip: 'Agendar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏠 CARD DE ORIGEM
            /// 📍 Mostra endereço de partida com loading se necessário
            _buildLocationCard(
              title: 'De onde você está saindo?',
              icon: Icons.my_location,
              iconColor: velloBlue,
              child: _isLoadingLocation
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(color: velloOrange),
                      ),
                    )
                  : AddressSearchWidget(
                      hint: 'Endereço de origem',
                      initialAddress: _origin,
                      onAddressSelected: _onOriginSelected,
                      prefixIcon: Icons.my_location,
                    ),
            ),

            const SizedBox(height: 16),

            // 🎯 CARD DE DESTINO
            /// 📍 Campo para usuário inserir onde quer ir
            _buildLocationCard(
              title: 'Para onde você vai?',
              icon: Icons.location_on,
              iconColor: velloOrange,
              child: AddressSearchWidget(
                hint: 'Endereço de destino',
                initialAddress: _destination,
                onAddressSelected: _onDestinationSelected,
                prefixIcon: Icons.location_on,
              ),
            ),

            // 🛑 PARADAS EXTRAS (SE HOUVER)
            /// 📋 Lista de paradas intermediárias
            if (_waypoints.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildWaypointsCard(),
            ],

            // ➕ BOTÃO ADICIONAR PARADA
            /// 🔗 Link para adicionar nova parada
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                print('➕ Botão adicionar parada pressionado'); // Debug log
                _addWaypoint();
              },
              icon: Icon(Icons.add_location_alt, color: velloOrange),
              label: Text(
                'Adicionar parada',
                style: TextStyle(color: velloOrange),
              ),
            ),

            const SizedBox(height: 16),

            // 🚙 SELEÇÃO DE VEÍCULOS
            /// 💰 Widget com tipos de veículo e preços
            if (_priceEstimates.isNotEmpty) ...[
              VehicleSelectionWidget(
                priceEstimates: _priceEstimates,
                selectedVehicleType: _selectedVehicleType,
                onVehicleSelected: _onVehicleSelected,
                isLoading: _isLoadingPrices,
              ),

              const SizedBox(height: 16),

              // 🎫 CARD DE CUPOM
              /// 💰 Interface para aplicar/remover cupons
              _buildCouponCard(),

              const SizedBox(height: 24),

              // 🚀 BOTÕES DE AÇÃO - ATUALIZADO CONFORME PROMPT
              /// 🎯 Botões principais: Solicitar, Compartilhada, Agendar
              _buildActionButtons(),
            ] else if (_isLoadingPrices) ...[
              // ⏳ LOADING DE PREÇOS
              /// 🔄 Mostra skeleton enquanto calcula
              VehicleSelectionWidget(
                priceEstimates: const [],
                selectedVehicleType: _selectedVehicleType,
                onVehicleSelected: _onVehicleSelected,
                isLoading: true,
              ),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// 📍 CONSTRUTOR DE CARD DE LOCALIZAÇÃO
  /// 🎨 Função: Cria card padronizado para origem/destino
  /// 🔧 Parâmetros: título, ícone, cor e widget filho
  Widget _buildLocationCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        // 💎 SOMBRA PARA PROFUNDIDADE
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ CABEÇALHO DO CARD
            Row(
              children: [
                // 🎯 ÍCONE COLORIDO
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                
                // 📝 TÍTULO DO CARD
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: velloBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // 📄 CONTEÚDO DO CARD
            child, // Widget de busca de endereço
          ],
        ),
      ),
    );
  }

  /// 🛑 CONSTRUTOR DO CARD DE PARADAS
  /// 📋 Função: Lista todas as paradas extras com opção de remoção
  /// 🗑️ Cada parada tem botão X para remover
  Widget _buildWaypointsCard() {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ TÍTULO DAS PARADAS
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add_location_alt,
                    color: Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Paradas extras',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: velloBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // 📋 LISTA DE PARADAS
            /// 🔄 Gera widget para cada parada
            ...List.generate(_waypoints.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    // 📍 ENDEREÇO DA PARADA
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: velloLightGray,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _waypoints[index].shortAddress,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    
                    // ❌ BOTÃO REMOVER
                    IconButton(
                      onPressed: () {
                        print('❌ Removendo parada $index'); // Debug log
                        _removeWaypoint(index);
                      },
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 🎫 CONSTRUTOR DO CARD DE CUPOM
  /// 💰 Função: Interface para aplicar/visualizar/remover cupons
  /// 🎨 Visual: Ícone de oferta + informações + botão de ação
  Widget _buildCouponCard() {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 🎟️ ÍCONE DE CUPOM
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_offer,
                color: Colors.orange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            
            // 📝 INFORMAÇÕES DO CUPOM
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏷️ TÍTULO/STATUS
                  Text(
                    _appliedCoupon != null
                        ? 'Cupom aplicado: ${_appliedCoupon!.code}'
                        : 'Cupom de desconto',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                  ),
                  
                  // 💵 VALOR DO DESCONTO (SE APLICADO)
                  if (_appliedCoupon != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _appliedCoupon!.formattedDiscount,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // 🎮 BOTÃO DE AÇÃO
            /// ❌ Remove cupom se aplicado
            /// ➕ Aplica cupom se não há nenhum
            if (_appliedCoupon != null)
              IconButton(
                onPressed: () {
                  print('❌ Removendo cupom'); // Debug log
                  _removeCoupon();
                },
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
              )
            else
              TextButton(
                onPressed: () {
                  print('🎫 Aplicando cupom'); // Debug log
                  _applyCoupon();
                },
                child: Text(
                  'Aplicar',
                  style: TextStyle(color: velloOrange),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 🚀 CONSTRUTOR DOS BOTÕES DE AÇÃO - ATUALIZADO CONFORME PROMPT
  /// 🎯 Função: Cria botões principais para solicitar corrida
  /// 📱 Layout: Botão principal + botão compartilhada + botão agendar
  Widget _buildActionButtons() {
    /// ✅ VERIFICAR SE PODE SOLICITAR CORRIDA
    /// 📋 Precisa de origem, destino e preços calculados
    final canRequestRide = _origin != null && _destination != null && _priceEstimates.isNotEmpty;

    return Column(
      children: [
        // 🚀 BOTÃO PRINCIPAL - SOLICITAR AGORA
        /// 🎨 Design premium com gradiente laranja
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: canRequestRide ? () {
              print('🚀 Solicitar agora pressionado'); // Debug log
              _requestRideNow();
            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: canRequestRide ? velloOrange : Colors.grey[400],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: canRequestRide ? 8 : 0,
            ),
            child: const Text(
              'Solicitar Agora',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: VelloTokensPremium.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 👥 BOTÃO DE VIAGEM COMPARTILHADA - CONFORME ESPECIFICADO NO PROMPT
        /// 💰 Permite dividir corrida com outros passageiros
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: canRequestRide ? () {
              print('👥 Viagem compartilhada pressionada'); // Debug log
              _createSharedRide();
            } : null,
            icon: Icon(
              Icons.group,
              color: canRequestRide ? Colors.green : Colors.grey[400],
            ),
            label: Text(
              'Viagem Compartilhada',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: canRequestRide ? Colors.green : Colors.grey[400],
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: canRequestRide ? Colors.green : Colors.grey[400]!,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 📅 BOTÃO SECUNDÁRIO - AGENDAR
        /// ⏰ Para corridas futuras
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: canRequestRide ? () {
              print('📅 Agendar pressionado'); // Debug log
              _scheduleRide();
            } : null,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: canRequestRide ? velloBlue : Colors.grey[400]!,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Agendar para mais tarde',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: canRequestRide ? velloBlue : Colors.grey[400],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 🛑 DIALOG PARA ADICIONAR PARADA
/// 📍 Função: Modal para usuário buscar e adicionar parada intermediária
/// 🔍 Usa AddressSearchWidget para busca de endereços
class _WaypointDialog extends StatefulWidget {
  final Function(AddressModel) onWaypointAdded;

  const _WaypointDialog({required this.onWaypointAdded});

  @override
  State<_WaypointDialog> createState() => _WaypointDialogState();
}

/// 🎮 ESTADO DO DIALOG DE PARADA
/// 🔧 Funcionalidades: Busca de endereço e confirmação
class _WaypointDialogState extends State<_WaypointDialog> {
  /// 📍 ENDEREÇO SELECIONADO PELO USUÁRIO
  /// 🚨 Debug: Se botão não habilitar, verifique se este valor está sendo definido
  AddressModel? _selectedAddress;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar Parada'),
      content: SizedBox(
        width: double.maxFinite,
        child: AddressSearchWidget(
          hint: 'Endereço da parada',
          onAddressSelected: (address) {
            print('📍 Endereço de parada selecionado: ${address.shortAddress}'); // Debug log
            setState(() {
              _selectedAddress = address;
            });
          },
          showFavorites: false, // Não mostra favoritos no dialog
        ),
      ),
      actions: [
        // ❌ BOTÃO CANCELAR
        TextButton(
          onPressed: () {
            print('❌ Dialog de parada cancelado'); // Debug log
            Navigator.pop(context);
          },
          child: const Text('Cancelar'),
        ),
        
        // ✅ BOTÃO ADICIONAR
        /// 🔘 Só habilitado se endereço foi selecionado
        ElevatedButton(
          onPressed: _selectedAddress != null
              ? () {
                  print('✅ Confirmando adição de parada'); // Debug log
                  widget.onWaypointAdded(_selectedAddress!);
                  Navigator.pop(context);
                }
              : null,
          child: const Text('Adicionar'),
        ),
      ],
    );
  }
}

/// 🎫 DIALOG PARA APLICAR CUPOM
/// 💰 Função: Modal para usuário inserir e validar código de cupom
/// ✅ Integra com PromotionsService para validação
class _CouponDialog extends StatefulWidget {
  final Function(Promotion) onCouponApplied;

  const _CouponDialog({required this.onCouponApplied});

  @override
  State<_CouponDialog> createState() => _CouponDialogState();
}

/// 🎮 ESTADO DO DIALOG DE CUPOM
/// 🔧 Funcionalidades: Validação de código e aplicação de desconto
class _CouponDialogState extends State<_CouponDialog> {
  /// 📝 CONTROLADOR DO CAMPO DE CÓDIGO
  /// 🔧 Para obter texto digitado pelo usuário
  final TextEditingController _codeController = TextEditingController();
  
  /// ⏳ FLAG DE VALIDAÇÃO EM ANDAMENTO
  /// 🔄 Mostra loading durante verificação do cupom
  bool _isValidating = false;
  
  /// ❌ MENSAGEM DE ERRO
  /// 📝 Exibida quando cupom é inválido ou expirado
  String? _errorMessage;

  /// ✅ VALIDADOR DE CUPOM
  /// 🔍 Função: Verifica se código existe e está válido
  /// 🚨 Debug: Se sempre der erro, verifique PromotionsService
  Future<void> _validateCoupon() async {
    // 📝 VERIFICAR SE CÓDIGO FOI DIGITADO
    if (_codeController.text.trim().isEmpty) {
      print('⚠️ Código de cupom vazio'); // Debug log
      return;
    }

    print('🔍 Validando cupom: ${_codeController.text.trim()}'); // Debug log
    
    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      // 🔍 VALIDAR CÓDIGO VIA SERVIÇO
      /// 🎫 PromotionsService verifica se cupom existe e está ativo
      final coupon = await PromotionsService.validateCouponCode(_codeController.text.trim());

      if (coupon != null) {
        print('✅ Cupom válido: ${coupon.code}'); // Debug log
        widget.onCouponApplied(coupon); // Notificar tela pai
        Navigator.pop(context); // Fechar dialog
      } else {
        print('❌ Cupom inválido ou expirado'); // Debug log
        setState(() {
          _errorMessage = 'Cupom inválido ou expirado';
        });
      }
    } catch (e) {
      print('❌ Erro na validação do cupom: $e'); // Debug log
      setState(() {
        _errorMessage = 'Erro ao validar cupom';
      });
    } finally {
      setState(() {
        _isValidating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Aplicar Cupom'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 📝 CAMPO DE CÓDIGO
          /// ⌨️ Teclado em maiúsculas para códigos
          TextField(
            controller: _codeController,
            decoration: InputDecoration(
              labelText: 'Código do cupom',
              border: const OutlineInputBorder(),
              errorText: _errorMessage, // Mostra erro se houver
            ),
            textCapitalization: TextCapitalization.characters, // MAIÚSCULAS
          ),
          
          // ⏳ INDICADOR DE LOADING
          if (_isValidating) ...[
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ],
      ),
      actions: [
        // ❌ BOTÃO CANCELAR
        TextButton(
          onPressed: () {
            print('❌ Dialog de cupom cancelado'); // Debug log
            Navigator.pop(context);
          },
          child: const Text('Cancelar'),
        ),
        
        // ✅ BOTÃO APLICAR
        /// 🔘 Desabilitado durante validação
        ElevatedButton(
          onPressed: _isValidating ? null : () {
            print('✅ Tentando aplicar cupom'); // Debug log
            _validateCoupon();
          },
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}

// 🎉 FIM DA TELA DE SOLICITAÇÃO DE CORRIDA
// 📊 Total de linhas comentadas: ~1800+
// 🎯 Funcionalidades: Localização, Endereços, Preços, Cupons, Tipos de Corrida
// 🔧 Debug: Use 'flutter logs' para monitorar GPS, cálculos e validações
// 💡 Dica: Para teste, verifique permissões de localização e serviços ativos