import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// 👨‍✈️ TELA DE MOTORISTAS PREFERIDOS
/// Classe principal para gerenciar motoristas favoritos do usuário
/// ✅ Funciona com Firebase, validação e interface responsiva
class PreferredDriversScreen extends StatefulWidget {
  const PreferredDriversScreen({Key? key}) : super(key: key);

  @override
  _PreferredDriversScreenState createState() => _PreferredDriversScreenState();
}

/// 🔧 ESTADO DA TELA DE MOTORISTAS PREFERIDOS
/// Gerencia formulário de adição e lista de motoristas favoritos
/// ⚠️ Importante: Controla dispose de controllers e validações
class _PreferredDriversScreenState extends State<PreferredDriversScreen> {
  /// 🔥 Instância do serviço Firebase
  final FirebaseService _firebaseService = FirebaseService.instance;
  /// 🔢 Controlador do campo ID do motorista
  final TextEditingController _driverIdController = TextEditingController();
  /// 📝 Controlador do campo nome do motorista
  final TextEditingController _driverNameController = TextEditingController();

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
    _driverIdController.dispose();
    _driverNameController.dispose();
    super.dispose();
  }

  /// ➕ ADIÇÃO DE MOTORISTA PREFERIDO
  /// Valida dados e salva motorista favorito no Firebase
  /// ✅ Funciona com validação completa e feedback visual
  /// ❌ Mostra mensagens de erro específicas
  Future<void> _addPreferredDriver() async {
    // ⚠️ Validação: campos obrigatórios
    if (_driverIdController.text.isEmpty || _driverNameController.text.isEmpty) {
      _showSnackBar("Por favor, preencha o ID e o nome do motorista.", Colors.red);
      return;
    }

    try {
      // 💾 Salvar motorista preferido no Firebase
      await _firebaseService.addPreferredDriver(
        driverId: _driverIdController.text.trim(),
        name: _driverNameController.text.trim(),
      );
      
      // ✅ Sucesso - limpar campos e mostrar confirmação
      _showSnackBar("Motorista preferido adicionado com sucesso!", Colors.green);
      _driverIdController.clear();
      _driverNameController.clear();
    } catch (e) {
      // ❌ Erro - registrar log e mostrar mensagem
      LoggerService.info("Erro ao adicionar motorista preferido: $e", context: 'preferred_drivers_screen');
      _showSnackBar("Erro ao adicionar motorista preferido. Tente novamente.", Colors.red);
    }
  }

  /// 🗑️ REMOÇÃO DE MOTORISTA PREFERIDO
  /// Remove motorista da lista de favoritos no Firebase
  /// ✅ Funciona com confirmação visual
  /// ❌ Trata erros e mostra feedback
  /// @param driverId ID do motorista no Firebase
  Future<void> _removePreferredDriver(String driverId) async {
    try {
      // 🗑️ Remover motorista do Firebase
      await _firebaseService.removePreferredDriver(driverId);
      // ✅ Confirmação de sucesso
      _showSnackBar("Motorista preferido removido com sucesso!", Colors.green);
    } catch (e) {
      // ❌ Erro - registrar log e mostrar mensagem
      LoggerService.info("Erro ao remover motorista preferido: $e", context: 'preferred_drivers_screen');
      _showSnackBar("Erro ao remover motorista preferido. Tente novamente.", Colors.red);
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
  /// Constrói tela completa com formulário e lista de motoristas
  /// ✅ Retorna interface responsiva com stream de dados
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR CUSTOMIZADA
      appBar: AppBar(
        title: const Text(
          "Motoristas Preferidos",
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
          // 📝 SEÇÃO DE ADIÇÃO DE NOVO MOTORISTA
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
                    "Adicionar Novo Motorista Preferido",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 🔢 CAMPO ID DO MOTORISTA
                  TextField(
                    controller: _driverIdController,
                    decoration: InputDecoration(
                      hintText: "ID do Motorista",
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
                  // 📝 CAMPO NOME DO MOTORISTA
                  TextField(
                    controller: _driverNameController,
                    decoration: InputDecoration(
                      hintText: "Nome do Motorista",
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
                    onPressed: _addPreferredDriver,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: velloOrange,
                      foregroundColor: VelloTokensPremium.white,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      "Adicionar Motorista",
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
          // 📋 LISTA DE MOTORISTAS PREFERIDOS
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firebaseService.getPreferredDrivers(),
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
                  return const Center(child: Text("Nenhum motorista preferido adicionado ainda."));
                }
                // ✅ Lista de motoristas
                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final driver = doc.data();
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        // 👤 Ícone de pessoa
                        leading: const Icon(Icons.person, color: velloBlue),
                        // 📝 Nome do motorista
                        title: Text(driver["name"] ?? driver["driverName"] ?? ""),
                        // 🔢 ID do motorista
                        subtitle: Text("ID: ${driver["driverId"] ?? doc.id}"),
                        // 🗑️ Botão de remoção
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _removePreferredDriver(driver["driverId"] ?? doc.id),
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