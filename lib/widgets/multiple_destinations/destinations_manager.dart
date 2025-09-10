import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/multiple_destinations.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🗺️ Widget para gerenciar múltiplos destinos
/// 🔧 Interface completa para criar rotas com paradas
/// ⚙️ Integra com APIs de geocoding e roteamento
/// ✅ Funcionalidades de adicionar, remover e reordenar destinos
class DestinationsManager extends StatefulWidget {
  /// 🏠 Destino de origem obrigatório
  final Destination origin;
  /// 📍 Lista inicial de destinos (opcional)
  final List<Destination> initialDestinations;
  /// 🔄 Callback quando lista de destinos muda
  final Function(List<Destination>) onDestinationsChanged;
  /// 🧮 Callback quando rota é calculada
  final Function(MultipleDestinationsRoute) onRouteCalculated;

  /// 🔧 Construtor do DestinationsManager
  const DestinationsManager({
    Key? key,
    required this.origin,
    required this.initialDestinations,
    required this.onDestinationsChanged,
    required this.onRouteCalculated,
  }) : super(key: key);

  @override
  _DestinationsManagerState createState() => _DestinationsManagerState();
}

/// 🔧 Estado interno do gerenciador de destinos
class _DestinationsManagerState extends State<DestinationsManager> {
  /// 📍 Lista de destinos atual
  List<Destination> _destinations = [];
  /// ⌨️ Controllers dos campos de texto
  final List<TextEditingController> _controllers = [];
  /// 🎯 FocusNodes dos campos
  final List<FocusNode> _focusNodes = [];
  /// 💡 Sugestões de endereços por campo
  final List<List<String>> _suggestions = [];
  /// 🧮 Estado de cálculo de rota
  bool _isCalculatingRoute = false;

  /// 🎨 Cores da identidade Vello
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color primaryColor = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  @override
  void initState() {
    super.initState();
    /// 📋 Inicializa lista de destinos
    _initializeDestinations();
  }

  @override
  void dispose() {
    /// 🧹 Limpeza de recursos
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  /// 📋 Inicializa destinos com origem + lista inicial
  /// 🔧 Garante estrutura mínima válida
  void _initializeDestinations() {
    _destinations = [widget.origin, ...widget.initialDestinations];
    
    /// 📍 Garante ao menos origem + 1 destino
    if (_destinations.length < 2) {
      _destinations.add(Destination(
        id: 'dest_${DateTime.now().millisecondsSinceEpoch}',
        address: '',
        lat: 0,
        lng: 0,
        order: 1,
        type: DestinationType.destination,
      ));
    }

    /// 🔄 Atualiza controllers
    _updateControllers();
  }

  /// 🔄 Atualiza controllers e focus nodes
  /// 🧹 Recria componentes para nova lista
  void _updateControllers() {
    /// 🗑️ Limpa controllers existentes
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    
    _controllers.clear();
    _focusNodes.clear();
    _suggestions.clear();

    /// 🆕 Cria controllers para destinos (exceto origem)
    for (int i = 1; i < _destinations.length; i++) {
      final controller = TextEditingController(text: _destinations[i].address);
      final focusNode = FocusNode();
      
      /// 🔗 Liga listeners para busca e foco
      controller.addListener(() => _onAddressChanged(i, controller.text));
      focusNode.addListener(() => _onFocusChanged(i, focusNode.hasFocus));
      
      _controllers.add(controller);
      _focusNodes.add(focusNode);
      _suggestions.add([]);
    }
  }

  /// 📝 Processa mudança de texto no campo
  /// 🔍 Inicia busca se texto >= 3 caracteres
  void _onAddressChanged(int index, String address) {
    if (address.length >= 3) {
      _searchAddressSuggestions(index, address);
    } else {
      setState(() {
        _suggestions[index - 1].clear();
      });
    }
  }

  /// 👁️ Processa mudança de foco
  /// 🔧 Limpa sugestões quando perde foco
  void _onFocusChanged(int index, bool hasFocus) {
    if (!hasFocus) {
      setState(() {
        _suggestions[index - 1].clear();
      });
    }
  }

  /// 🔍 Busca sugestões de endereços via API
  /// 🌐 Usa Geoapify para geocoding
  Future<void> _searchAddressSuggestions(int index, String query) async {
    try {
      final url = Uri.parse(
        'https://api.geoapify.com/v1/geocode/autocomplete?text=${Uri.encodeComponent(query)}&limit=5&apiKey=203ba4a0a4304d349299a8aa22e1dcae'
      );
      
      final response = await http.get(url).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final suggestions = <String>[];
        
        /// 📋 Extrai endereços formatados
        if (data['features'] != null) {
          for (var feature in data['features']) {
            final address = feature['properties']['formatted'];
            if (address != null && address.isNotEmpty) {
              suggestions.add(address);
            }
          }
        }
        
        setState(() {
          _suggestions[index - 1] = suggestions;
        });
      }
    } catch (e) {
      /// ❌ Log de erro na busca
      LoggerService.info('🐛 Erro ao buscar sugestões: $e', context: context ?? 'UNKNOWN');
    }
  }

  /// ✅ Seleciona sugestão de endereço
  /// 🔧 Atualiza campo e obtém coordenadas
  void _selectSuggestion(int index, String address) async {
    _controllers[index - 1].text = address;
    
    /// 🌐 Busca coordenadas do endereço
    final coordinates = await _getCoordinatesFromAddress(address);
    
    if (coordinates != null) {
      setState(() {
        _destinations[index] = _destinations[index].copyWith(
          address: address,
          lat: coordinates['lat'],
          lng: coordinates['lng'],
        );
        _suggestions[index - 1].clear();
      });
      
      /// 🔄 Notifica mudança e recalcula rota
      widget.onDestinationsChanged(_destinations);
      _calculateRoute();
    }
  }

  /// 🌐 Obtém coordenadas de um endereço
  /// 🔧 Geocoding reverso via API
  Future<Map<String, double>?> _getCoordinatesFromAddress(String address) async {
    try {
      final url = Uri.parse(
        'https://api.geoapify.com/v1/geocode/search?text=${Uri.encodeComponent(address)}&limit=1&apiKey=203ba4a0a4304d349299a8aa22e1dcae'
      );
      
      final response = await http.get(url).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['features'] != null && data['features'].isNotEmpty) {
          final coordinates = data['features'][0]['geometry']['coordinates'];
          return {
            'lat': coordinates[1].toDouble(),
            'lng': coordinates[0].toDouble(),
          };
        }
      }
    } catch (e) {
      /// ❌ Log de erro na geocodificação
      LoggerService.info('🐛 Erro ao obter coordenadas: $e', context: context ?? 'UNKNOWN');
    }
    return null;
  }

  /// ➕ Adiciona novo destino à rota
  /// 🔢 Limita a 5 paradas + origem (máx 6 pontos)
  void _addDestination() {
    if (_destinations.length >= 6) {
      _showMaxDestinationsDialog();
      return;
    }

    setState(() {
      final newDestination = Destination(
        id: 'dest_${DateTime.now().millisecondsSinceEpoch}',
        address: '',
        lat: 0,
        lng: 0,
        order: _destinations.length,
        type: _destinations.length == _destinations.length 
            ? DestinationType.destination 
            : DestinationType.stop,
      );
      
      /// 📍 Insere antes do último destino
      if (_destinations.length > 1) {
        _destinations.insert(_destinations.length - 1, newDestination);
        /// 🎯 Atualiza último como destino final
        _destinations.last = _destinations.last.copyWith(
          type: DestinationType.destination,
          order: _destinations.length - 1,
        );
        /// 📍 Atualiza novo como parada
        _destinations[_destinations.length - 2] = _destinations[_destinations.length - 2].copyWith(
          type: DestinationType.stop,
        );
      } else {
        _destinations.add(newDestination);
      }
      
      /// 🔄 Atualiza controllers
      _updateControllers();
    });
  }

  /// ➖ Remove destino da rota
  /// 🔧 Mantém mínimo de origem + 1 destino
  void _removeDestination(int index) {
    if (_destinations.length <= 2) return;
    
    setState(() {
      _destinations.removeAt(index);
      /// 🔢 Reordena índices
      for (int i = 0; i < _destinations.length; i++) {
        _destinations[i] = _destinations[i].copyWith(order: i);
      }
      /// 🎯 Garante que último seja destino final
      if (_destinations.length > 1) {
        _destinations.last = _destinations.last.copyWith(
          type: DestinationType.destination,
        );
      }
      
      /// 🔄 Atualiza controllers
      _updateControllers();
    });
    
    /// 📢 Notifica mudança e recalcula
    widget.onDestinationsChanged(_destinations);
    _calculateRoute();
  }

  /// 🧮 Calcula rota com múltiplos destinos
  /// 🔧 Valida destinos e processa cálculos
  Future<void> _calculateRoute() async {
    if (_destinations.length < 2) return;
    
    /// ✅ Filtra destinos com coordenadas válidas
    final validDestinations = _destinations.where((dest) => 
      dest.address.isNotEmpty && dest.lat != 0 && dest.lng != 0
    ).toList();
    
    if (validDestinations.length < 2) return;
    
    setState(() => _isCalculatingRoute = true);
    
    try {
      /// ⏳ Simula processamento (substituir por API real)
      await Future.delayed(Duration(seconds: 1));
      
      final route = await _calculateMultipleDestinationsRoute(validDestinations);
      widget.onRouteCalculated(route);
    } catch (e) {
      /// ❌ Log de erro no cálculo
      LoggerService.info('🐛 Erro ao calcular rota: $e', context: context ?? 'UNKNOWN');
    } finally {
      setState(() => _isCalculatingRoute = false);
    }
  }

  /// 🗺️ Processa cálculo de rota com múltiplos destinos
  /// 🧮 Calcula distâncias, tempos e preços
  Future<MultipleDestinationsRoute> _calculateMultipleDestinationsRoute(
    List<Destination> destinations
  ) async {
    /// 📊 Variáveis de acumulação
    double totalDistance = 0;
    int totalDurationMinutes = 0;
    final segments = <RouteSegment>[];
    
    /// 🔄 Processa cada segmento da rota
    for (int i = 0; i < destinations.length - 1; i++) {
      final from = destinations[i];
      final to = destinations[i + 1];
      
      /// 📏 Calcula distância usando fórmula de Haversine
      final distance = _calculateDistance(from.lat, from.lng, to.lat, to.lng);
      final duration = Duration(minutes: (distance / 500).round() + 5); // ~30km/h + parada
      final price = distance * 0.002 + 2.0; // R$ 2,00/km + taxa
      
      totalDistance += distance;
      totalDurationMinutes += duration.inMinutes;
      
      /// 🛣️ Cria segmento da rota
      segments.add(RouteSegment(
        fromDestinationId: from.id,
        toDestinationId: to.id,
        distance: distance,
        duration: duration,
        price: price,
      ));
    }
    
    /// 💰 Calcula preço total
    final totalPrice = totalDistance * 0.002 + 5.0;
    
    /// 🗺️ Retorna rota completa
    return MultipleDestinationsRoute(
      id: 'route_${DateTime.now().millisecondsSinceEpoch}',
      destinations: destinations,
      totalDistance: totalDistance,
      totalDuration: Duration(minutes: totalDurationMinutes),
      estimatedPrice: totalPrice,
      segments: segments,
      createdAt: DateTime.now(),
    );
  }

  /// 🌍 Calcula distância entre dois pontos (Haversine)
  /// 📏 Fórmula matemática para distância geodésica
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371000; // 🌍 Raio da Terra em metros
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);
    
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
        math.sin(dLng / 2) * math.sin(dLng / 2);
    
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  /// 📐 Converte graus para radianos
  /// 🔧 Helper para cálculos trigonométricos
  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// 🚫 Exibe diálogo de limite máximo
  /// 📱 Informa sobre restrição de 5 paradas
  void _showMaxDestinationsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: primaryColor),
            SizedBox(width: 8),
            Text('Limite Atingido'),
          ],
        ),
        content: Text('Você pode adicionar no máximo 5 paradas intermediárias.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 📋 Header da seção
        Row(
          children: [
            Icon(Icons.route, color: primaryColor, size: 20),
            SizedBox(width: 8),
            Text(
              'Destinos da Viagem',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: velloBlue,
              ),
            ),
            Spacer(),
            /// ⏳ Indicador de cálculo
            if (_isCalculatingRoute)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
          ],
        ),
        
        SizedBox(height: 16),
        
        /// 📍 Lista de destinos
        ...List.generate(_destinations.length, (index) {
          final destination = _destinations[index];
          final isOrigin = destination.type == DestinationType.origin;
          final controllerIndex = index - 1;
          
          return Container(
            margin: EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                /// 🎨 Ícone do tipo de destino
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isOrigin ? Colors.green : primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      destination.type.icon,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                
                SizedBox(width: 12),
                
                /// ⌨️ Campo de endereço
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: isOrigin 
                            ? TextEditingController(text: destination.address)
                            : _controllers[controllerIndex],
                        focusNode: isOrigin ? null : _focusNodes[controllerIndex],
                        enabled: !isOrigin, // 🔒 Origem não editável
                        decoration: InputDecoration(
                          labelText: destination.type.displayName,
                          hintText: isOrigin ? null : 'Digite o endereço...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        style: TextStyle(fontSize: 14),
                      ),
                      
                      /// 💡 Lista de sugestões
                      if (!isOrigin && 
                          controllerIndex < _suggestions.length && 
                          _suggestions[controllerIndex].isNotEmpty)
                        Container(
                          margin: EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: VelloTokensPremium.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: VelloTokensPremium.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: _suggestions[controllerIndex]
                                .take(3) // 🔢 Limita a 3 sugestões
                                .map((suggestion) => ListTile(
                                  dense: true,
                                  title: Text(
                                    suggestion,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  onTap: () => _selectSuggestion(index, suggestion),
                                ))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
                
                /// ➖ Botão remover (se aplicável)
                if (!isOrigin && _destinations.length > 2)
                  IconButton(
                    onPressed: () => _removeDestination(index),
                    icon: Icon(Icons.remove_circle, color: Colors.red),
                    constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
              ],
            ),
          );
        }),
        
        /// ➕ Botão adicionar parada
        if (_destinations.length < 6)
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: _addDestination,
              icon: Icon(Icons.add_location, color: primaryColor),
              label: Text(
                'Adicionar Parada',
                style: TextStyle(color: primaryColor),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: primaryColor),
                padding: EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 📐 Import necessário para cálculos matemáticos
import 'dart:math' as math;
/// 🎨 Imports dos tokens de design
import '../../theme/vello_tokens_premium.dart';
/// 📝 Imports para logging
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';