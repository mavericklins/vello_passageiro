import 'package:flutter/material.dart';

import '../models/address_model.dart';
import '../services/address_search_service.dart';
import '../services/favorites_service.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🔍 Widget de busca de endereços com autocompletar
/// 🔧 Integra com serviços de geocoding e favoritos
/// ⚙️ Suporta busca em tempo real e seleção de favoritos
/// ✅ Design consistente com identidade visual Vello
class AddressSearchWidget extends StatefulWidget {
  /// 💬 Texto de dica para o campo de busca
  final String hint;
  /// 📍 Endereço inicial pré-selecionado (opcional)
  final AddressModel? initialAddress;
  /// 🎯 Callback chamado quando endereço é selecionado
  final Function(AddressModel) onAddressSelected;
  /// ⭐ Se deve exibir seção de favoritos
  final bool showFavorites;
  /// 🎨 Ícone prefix opcional para o campo
  final IconData? prefixIcon;
  
  /// 🔧 Construtor do AddressSearchWidget
  const AddressSearchWidget({
    Key? key,
    required this.hint,
    required this.onAddressSelected,
    this.initialAddress,
    this.showFavorites = true,
    this.prefixIcon,
  }) : super(key: key);
  
  @override
  State<AddressSearchWidget> createState() => _AddressSearchWidgetState();
}

/// 🔧 Estado interno do widget de busca de endereços
class _AddressSearchWidgetState extends State<AddressSearchWidget> {
  /// ⌨️ Controlador do campo de texto
  final TextEditingController _controller = TextEditingController();
  /// 🎯 Controlador de foco do campo
  final FocusNode _focusNode = FocusNode();
  
  /// 🔍 Lista de resultados da busca atual
  List<AddressModel> _searchResults = [];
  /// ⭐ Lista de endereços favoritos do usuário
  List<FavoriteAddress> _favorites = [];
  /// ⏳ Estado de carregamento da busca
  bool _isLoading = false;
  /// 👁️ Se deve mostrar lista de resultados
  bool _showResults = false;
  
  /// 🎨 Cores da identidade visual Vello
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  
  @override
  void initState() {
    super.initState();
    
    /// 📍 Define endereço inicial se fornecido
    if (widget.initialAddress != null) {
      _controller.text = widget.initialAddress!.shortAddress;
    }
    
    /// ⭐ Carrega lista de favoritos
    _loadFavorites();
    
    /// 👁️ Listener para mostrar resultados quando campo ganha foco
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() {
          _showResults = true;
        });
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
  
  /// ⭐ Carrega endereços favoritos do usuário
  /// 🔧 Estabelece stream para atualizações em tempo real
  void _loadFavorites() async {
    if (!widget.showFavorites) return;
    
    /// 📡 Stream de favoritos com listener
    FavoritesService.getFavorites().listen((favorites) {
      if (mounted) {
        setState(() {
          _favorites = favorites;
        });
      }
    });
  }
  
  /// 🔍 Executa busca de endereços baseada na query
  /// ⚙️ Busca apenas se query tem 3+ caracteres
  /// 🔧 Atualiza estado com resultados ou erros
  void _searchAddresses(String query) async {
    /// 🚫 Limpa resultados se query muito curta
    if (query.length < 3) {
      setState(() {
        _searchResults = [];
        _showResults = _focusNode.hasFocus;
      });
      return;
    }
    
    /// ⏳ Ativa estado de carregamento
    setState(() {
      _isLoading = true;
      _showResults = true;
    });
    
    try {
      /// 🔍 Chama serviço de busca de endereços
      final results = await AddressSearchService.searchAddresses(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      /// ❌ Trata erro da busca
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isLoading = false;
        });
      }
    }
  }
  
  /// ✅ Seleciona endereço da busca
  /// 🔧 Atualiza campo de texto e chama callback
  void _selectAddress(AddressModel address) {
    setState(() {
      _controller.text = address.shortAddress;
      _showResults = false;
    });
    _focusNode.unfocus();
    /// 🎯 Chama callback do widget pai
    widget.onAddressSelected(address);
  }
  
  /// ⭐ Seleciona endereço favorito
  /// 🔧 Converte favorito para endereço e seleciona
  void _selectFavorite(FavoriteAddress favorite) {
    _selectAddress(favorite.address);
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 📱 Campo de texto principal com design Vello
        Container(
          decoration: BoxDecoration(
            color: VelloTokensPremium.white,
            borderRadius: BorderRadius.circular(12),
            /// 🌟 Sombra sutil para elevação
            boxShadow: [
              BoxShadow(
                color: VelloTokensPremium.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            /// 🔍 Trigger busca a cada mudança no texto
            onChanged: _searchAddresses,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(
                color: Colors.grey[500],
                fontSize: 16,
              ),
              /// 🎨 Ícone prefix personalizado se fornecido
              prefixIcon: widget.prefixIcon != null
                  ? Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: velloOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        widget.prefixIcon,
                        color: velloOrange,
                        size: 20,
                      ),
                    )
                  : null,
              /// 🗑️ Botão limpar se campo não vazio
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        setState(() {
                          _controller.clear();
                          _searchResults = [];
                          _showResults = false;
                        });
                      },
                    )
                  : null,
              /// 🎨 Estilo do campo sem bordas
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: VelloTokensPremium.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
        
        /// 📋 Lista de resultados (favoritos + busca)
        if (_showResults) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            decoration: BoxDecoration(
              color: VelloTokensPremium.white,
              borderRadius: BorderRadius.circular(12),
              /// 🌟 Sombra para destacar lista
              boxShadow: [
                BoxShadow(
                  color: VelloTokensPremium.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildResultsList(),
          ),
        ],
      ],
    );
  }
  
  /// 📋 Constrói lista de resultados combinando favoritos e busca
  /// 🔧 Alterna entre favoritos (query curta) e resultados (query longa)
  Widget _buildResultsList() {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        /// ⭐ Seção de favoritos (apenas se query < 3 caracteres)
        if (widget.showFavorites && _favorites.isNotEmpty && _controller.text.length < 3) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Favoritos',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),
          ),
          /// 🔄 Mapeia favoritos para widgets
          ..._favorites.map((favorite) => _buildFavoriteItem(favorite)),
          const Divider(height: 1),
        ],
        
        /// 🔍 Seção de resultados da busca
        if (_isLoading)
          /// ⏳ Indicador de carregamento
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(
                color: velloOrange,
                strokeWidth: 3,
              ),
            ),
          )
        else if (_searchResults.isNotEmpty) ...[
          /// 📋 Header dos resultados se também tem favoritos
          if (_favorites.isNotEmpty && _controller.text.length >= 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Resultados',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: velloBlue,
                ),
              ),
            ),
          /// 🔄 Mapeia resultados para widgets
          ..._searchResults.map((address) => _buildAddressItem(address)),
        ] else if (_controller.text.length >= 3) ...[
          /// ❌ Mensagem de nenhum resultado encontrado
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text(
                'Nenhum endereço encontrado',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
  
  /// ⭐ Constrói item da lista para endereço favorito
  /// 🎨 Design diferenciado com ícone personalizado
  Widget _buildFavoriteItem(FavoriteAddress favorite) {
    return InkWell(
      onTap: () => _selectFavorite(favorite),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            /// 🎨 Container do ícone do favorito
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: velloBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  favorite.displayIcon,      // 🏠🏢📍 Ícone específico do favorito
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 12),
            /// 📝 Informações do favorito
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🏷️ Nome personalizado do favorito
                  Text(
                    favorite.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  /// 📍 Endereço do favorito
                  Text(
                    favorite.address.shortAddress,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 🔍 Constrói item da lista para resultado de busca
  /// 🎨 Design padrão com ícone de localização
  Widget _buildAddressItem(AddressModel address) {
    return InkWell(
      onTap: () => _selectAddress(address),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            /// 📍 Container com ícone de localização
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: velloOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.location_on,
                color: velloOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            /// 📝 Informações do endereço
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🏷️ Nome principal (rua ou bairro)
                  Text(
                    address.street.isNotEmpty ? address.street : address.neighborhood,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: velloBlue,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  /// 📍 Endereço completo
                  Text(
                    address.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}