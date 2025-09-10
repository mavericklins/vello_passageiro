import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../services/geoapify_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// 🏠 TELA DE ENDEREÇOS FAVORITOS
/// Classe principal para gerenciar endereços favoritos do usuário
/// ✅ Funciona com Firebase, geocodificação e validação de dados
class FavoriteAddressesScreen extends StatefulWidget {
  const FavoriteAddressesScreen({Key? key}) : super(key: key);

  @override
  _FavoriteAddressesScreenState createState() => _FavoriteAddressesScreenState();
}

/// 🔧 ESTADO DA TELA DE ENDEREÇOS FAVORITOS
/// Gerencia formulário, dados do Firebase e geocodificação
/// ⚠️ Importante: Controla dispose de controllers e validações
class _FavoriteAddressesScreenState extends State<FavoriteAddressesScreen> {
  /// 🔥 Instância do serviço Firebase
  final FirebaseService _firebaseService = FirebaseService.instance;
  /// 🗺️ Serviço de geocodificação Geoapify
  final GeoapifyService _geoapifyService = GeoapifyService();
  /// 📝 Controlador do campo nome/label
  final TextEditingController _nameController = TextEditingController();
  /// 📍 Controlador do campo endereço
  final TextEditingController _addressController = TextEditingController();

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🔵 Cor azul alternativa do tema
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlueAlt;
  /// 🟠 Cor primária laranja
  static const Color velloOrange = VelloTokensPremium.brandPrimary;
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.gray100;
  /// ⚪ Cor de fundo dos cards
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera controladores de texto
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  /// ➕ ADIÇÃO DE ENDEREÇO FAVORITO
  /// Valida dados, obtém coordenadas e salva no Firebase
  /// ✅ Funciona com validação completa e feedback visual
  /// ❌ Mostra mensagens de erro específicas
  Future<void> _addFavoriteAddress() async {
    // ⚠️ Validação: campos obrigatórios
    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
      _showSnackBar("Por favor, preencha o nome e o endereço.", Colors.red);
      return;
    }

    // 🗺️ Obter coordenadas do endereço via geocodificação
    final addressCoords = await _geoapifyService.getCoordinates(_addressController.text);

    // ⚠️ Validação: coordenadas encontradas
    if (addressCoords == null) {
      _showSnackBar("Não foi possível encontrar as coordenadas para o endereço informado.", Colors.red);
      return;
    }

    try {
      // 💾 Salvar endereço favorito no Firebase
      await _firebaseService.addFavoriteAddress(
        label: _nameController.text.trim(),
        address: _addressController.text.trim(),
        lat: addressCoords["lat"]!,
        lng: addressCoords["lon"]!,
      );
      
      // ✅ Sucesso - limpar campos e mostrar confirmação
      _showSnackBar("Endereço favorito adicionado com sucesso!", Colors.green);
      _nameController.clear();
      _addressController.clear();
    } catch (e) {
      // ❌ Erro - registrar log e mostrar mensagem
      LoggerService.info("Erro ao adicionar endereço favorito: $e", context: 'favorite_addresses_screen');
      _showSnackBar("Erro ao adicionar endereço favorito. Tente novamente.", Colors.red);
    }
  }

  /// 🗑️ EXCLUSÃO DE ENDEREÇO FAVORITO
  /// Remove endereço do Firebase por ID
  /// ✅ Funciona com confirmação visual
  /// ❌ Trata erros e mostra feedback
  /// @param addressId ID do endereço no Firebase
  Future<void> _deleteFavoriteAddress(String addressId) async {
    try {
      // 🗑️ Remover endereço do Firebase
      await _firebaseService.deleteFavoriteAddress(addressId);
      // ✅ Confirmação de sucesso
      _showSnackBar("Endereço favorito removido com sucesso!", Colors.green);
    } catch (e) {
      // ❌ Erro - registrar log e mostrar mensagem
      LoggerService.info("Erro ao remover endereço favorito: $e", context: 'favorite_addresses_screen');
      _showSnackBar("Erro ao remover endereço favorito. Tente novamente.", Colors.red);
    }
  }

  /// 📢 EXIBIÇÃO DE MENSAGEM SNACKBAR
  /// Mostra mensagem flutuante com cor personalizada
  /// ✅ Funciona com design consistente
  /// @param message Texto da mensagem
  /// @param color Cor de fundo da mensagem
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa com formulário e lista de endereços
  /// ✅ Retorna interface responsiva com stream de dados
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR CUSTOMIZADA
      appBar: AppBar(
        title: const Text(
          "Endereços Favoritos",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: velloBlue,
          ),
        ),
        backgroundColor: velloCardBackground,
        foregroundColor: velloBlue,
        elevation: 0,
        // ⬅️ Botão voltar customizado
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: VelloTokensPremium.gray200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: velloBlue,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // 📝 SEÇÃO DE ADIÇÃO DE NOVO ENDEREÇO
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏷️ Título da seção
                  const Text(
                    "Adicionar Novo Endereço Favorito",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 📝 CAMPO NOME/LABEL
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: "Nome (ex: Casa, Trabalho)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: velloOrange, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      filled: true,
                      fillColor: velloLightGray,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 📍 CAMPO ENDEREÇO
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      hintText: "Endereço completo",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: velloOrange, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      filled: true,
                      fillColor: velloLightGray,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // ✅ BOTÃO ADICIONAR
                  ElevatedButton(
                    onPressed: _addFavoriteAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: velloOrange,
                      foregroundColor: VelloTokensPremium.white,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      "Adicionar Endereço",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 📋 LISTA DE ENDEREÇOS FAVORITOS
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firebaseService.getFavoriteAddresses(),
              builder: (context, snapshot) {
                // ⏳ Estado de carregamento
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // ❌ Estado de erro
                if (snapshot.hasError) {
                  return Center(child: Text("Erro: ${snapshot.error}"));
                }
                // 📭 Estado vazio
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Nenhum endereço favorito adicionado ainda."));
                }
                // ✅ Lista de endereços
                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final address = doc.data();
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        // 📍 Ícone de localização
                        leading: const Icon(Icons.location_on, color: velloBlue),
                        // 📝 Nome/Label do endereço
                        title: Text(address["label"] ?? address["name"] ?? ""),
                        // 📍 Endereço completo
                        subtitle: Text(address["address"] ?? ""),
                        // 🗑️ Botão de exclusão
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _deleteFavoriteAddress(doc.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}