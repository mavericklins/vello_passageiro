import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../theme/vello_tokens_premium.dart';
import '../models/address_model.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import '../core/logger_service.dart';

/// 📍 Campo de localização com GPS e busca de endereços
/// 🔧 Widget especializado para captura de localização
/// ⚙️ Integra GPS, geocoding e busca manual
/// ✅ Design consistente com identidade Vello
class LocationField extends StatefulWidget {
  /// 🏷️ Label do campo
  final String label;
  /// 💬 Texto de dica (placeholder)
  final String hint;
  /// 📍 Endereço inicial (opcional)
  final AddressModel? initialAddress;
  /// 🎯 Callback quando localização é selecionada
  final Function(AddressModel) onLocationSelected;
  /// 🎨 Ícone personalizado (opcional)
  final IconData? icon;
  /// 📱 Se deve mostrar botão de GPS
  final bool showGpsButton;
  /// 🔍 Se permite busca manual
  final bool allowManualSearch;
  /// 🚫 Se campo está desabilitado
  final bool enabled;

  /// 🔧 Construtor do LocationField
  const LocationField({
    Key? key,
    required this.label,
    required this.hint,
    required this.onLocationSelected,
    this.initialAddress,
    this.icon,
    this.showGpsButton = true,
    this.allowManualSearch = true,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<LocationField> createState() => _LocationFieldState();
}

/// 🔧 Estado interno do campo de localização
class _LocationFieldState extends State<LocationField> {
  /// ⌨️ Controlador do campo de texto
  final TextEditingController _controller = TextEditingController();
  /// 🎯 Controlador de foco
  final FocusNode _focusNode = FocusNode();
  
  /// 📍 Endereço atualmente selecionado
  AddressModel? _selectedAddress;
  /// ⏳ Estado de carregamento do GPS
  bool _isLoadingGps = false;
  /// 🔍 Estado de carregamento da busca
  bool _isSearching = false;
  /// 📋 Lista de sugestões de endereços
  List<AddressModel> _suggestions = [];
  /// 👁️ Se deve mostrar sugestões
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();

    /// 📍 Define endereço inicial se fornecido
    if (widget.initialAddress != null) {
      _selectedAddress = widget.initialAddress;
      _controller.text = widget.initialAddress!.shortAddress;
    }

    /// 👁️ Listener para controle de sugestões
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        setState(() => _showSuggestions = false);
      }
    });
  }

  @override
  void dispose() {
    /// 🧹 Limpeza de recursos
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// 📡 Captura localização atual via GPS
  /// 🔧 Solicita permissões e obtém coordenadas
  Future<void> _getCurrentLocation() async {
    if (!widget.enabled) return;

    setState(() => _isLoadingGps = true);

    try {
      /// 🔐 Verifica e solicita permissões de localização
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          /// ❌ Permissão negada
          _showPermissionDialog();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        /// ❌ Permissão negada permanentemente
        _showPermissionDialog(permanent: true);
        return;
      }

      /// 📡 Obtém posição atual com alta precisão
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      /// 🔄 Converte coordenadas para endereço
      final address = await GeocodingService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (address != null) {
        /// ✅ Sucesso - atualiza campo e chama callback
        setState(() {
          _selectedAddress = address;
          _controller.text = address.shortAddress;
          _showSuggestions = false;
        });
        
        widget.onLocationSelected(address);
        
        /// 📝 Log de sucesso
        LoggerService.info('📍 Localização GPS capturada com sucesso', context: 'LocationField');
      } else {
        /// ❌ Erro na conversão de coordenadas
        _showErrorSnackBar('Não foi possível obter o endereço da sua localização');
      }
    } catch (e) {
      /// ❌ Erro geral na captura
      LoggerService.error('🐛 Erro ao capturar localização GPS: $e', context: 'LocationField');
      _showErrorSnackBar('Erro ao obter sua localização. Verifique se o GPS está ativo.');
    } finally {
      setState(() => _isLoadingGps = false);
    }
  }

  /// 🔍 Busca endereços baseado no texto digitado
  /// ⚙️ Executa busca após 3+ caracteres
  Future<void> _searchAddresses(String query) async {
    if (!widget.allowManualSearch || query.length < 3) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _showSuggestions = true;
    });

    try {
      /// 🔍 Chama serviço de busca de endereços
      final results = await GeocodingService.searchAddresses(query);
      
      if (mounted) {
        setState(() {
          _suggestions = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      /// ❌ Erro na busca
      LoggerService.error('🐛 Erro na busca de endereços: $e', context: 'LocationField');
      
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isSearching = false;
        });
      }
    }
  }

  /// ✅ Seleciona endereço da lista de sugestões
  /// 🔧 Atualiza campo e chama callback
  void _selectAddress(AddressModel address) {
    setState(() {
      _selectedAddress = address;
      _controller.text = address.shortAddress;
      _showSuggestions = false;
    });
    
    _focusNode.unfocus();
    widget.onLocationSelected(address);
  }

  /// 🗑️ Limpa campo de localização
  /// 🔧 Reset completo do estado
  void _clearField() {
    setState(() {
      _selectedAddress = null;
      _controller.clear();
      _suggestions = [];
      _showSuggestions = false;
    });
  }

  /// 🚨 Exibe snackbar de erro
  /// 🎨 Feedback visual para erros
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

  /// 🔐 Exibe diálogo de permissão de localização
  /// 📱 Orienta sobre configurações de permissão
  void _showPermissionDialog({bool permanent = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.location_off, color: VelloTokensPremium.warning),
            const SizedBox(width: 8),
            const Text('Permissão de Localização'),
          ],
        ),
        content: Text(
          permanent
              ? 'A permissão de localização foi negada permanentemente. Para usar o GPS, vá em Configurações > Apps > Vello > Permissões e ative a localização.'
              : 'Precisamos da sua permissão para acessar a localização e encontrar seu endereço atual.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
          if (permanent)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Geolocator.openAppSettings();
              },
              child: const Text('Configurações'),
            ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: VelloTokensPremium.radiusMedium,
        ),
      ),
    );
  }

  /// 📋 Constrói lista de sugestões
  /// 🎨 Lista estilizada com resultados da busca
  Widget _buildSuggestionsList() {
    if (!_showSuggestions) return const SizedBox.shrink();

    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: VelloTokensPremium.radiusMedium,
        boxShadow: VelloTokensPremium.elevationMedium,
      ),
      child: _isSearching
          ? /// ⏳ Indicador de carregamento
            const Padding(
              padding: EdgeInsets.all(VelloTokensPremium.spaceL),
              child: Center(
                child: CircularProgressIndicator(
                  color: VelloTokensPremium.brandPrimary,
                  strokeWidth: 2,
                ),
              ),
            )
          : _suggestions.isEmpty
              ? /// ❌ Mensagem de nenhum resultado
                const Padding(
                  padding: EdgeInsets.all(VelloTokensPremium.spaceL),
                  child: Center(
                    child: Text(
                      'Nenhum endereço encontrado',
                      style: TextStyle(color: VelloTokensPremium.textSecondary),
                    ),
                  ),
                )
              : /// 📋 Lista de sugestões
                ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final address = _suggestions[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.location_on,
                        color: VelloTokensPremium.brandPrimary,
                        size: 20,
                      ),
                      title: Text(
                        address.street.isNotEmpty ? address.street : address.neighborhood,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        address.displayName,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _selectAddress(address),
                      dense: true,
                    );
                  },
                ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 📱 Campo principal de localização
        Container(
          decoration: BoxDecoration(
            color: VelloTokensPremium.white,
            borderRadius: VelloTokensPremium.radiusMedium,
            boxShadow: VelloTokensPremium.elevationLow,
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            onChanged: widget.allowManualSearch ? _searchAddresses : null,
            decoration: InputDecoration(
              /// 🏷️ Label do campo
              labelText: widget.label,
              /// 💬 Texto de dica
              hintText: widget.hint,
              /// 🎨 Ícone prefix
              prefixIcon: widget.icon != null
                  ? Icon(
                      widget.icon,
                      color: VelloTokensPremium.brandPrimary,
                    )
                  : const Icon(
                      Icons.location_on,
                      color: VelloTokensPremium.brandPrimary,
                    ),
              /// 🎯 Botões suffix (GPS e limpar)
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// 🗑️ Botão limpar se campo preenchido
                  if (_controller.text.isNotEmpty && widget.enabled)
                    IconButton(
                      onPressed: _clearField,
                      icon: const Icon(Icons.clear),
                      color: VelloTokensPremium.textSecondary,
                      tooltip: 'Limpar',
                    ),
                  /// 📡 Botão GPS se habilitado
                  if (widget.showGpsButton && widget.enabled)
                    IconButton(
                      onPressed: _isLoadingGps ? null : _getCurrentLocation,
                      icon: _isLoadingGps
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.my_location),
                      color: VelloTokensPremium.brandPrimary,
                      tooltip: 'Usar minha localização',
                    ),
                ],
              ),
              /// 🎨 Estilo do campo
              border: OutlineInputBorder(
                borderRadius: VelloTokensPremium.radiusMedium,
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: widget.enabled 
                  ? VelloTokensPremium.white 
                  : VelloTokensPremium.gray100,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: VelloTokensPremium.spaceM,
                vertical: VelloTokensPremium.spaceM,
              ),
            ),
          ),
        ),

        /// 📋 Lista de sugestões
        _buildSuggestionsList(),
      ],
    );
  }
}