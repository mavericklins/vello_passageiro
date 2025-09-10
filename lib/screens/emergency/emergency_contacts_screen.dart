import 'package:flutter/material.dart';
import '../../services/emergency_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';

/// 🚨 Tela de Contatos de Emergência do Aplicativo Vello Mobilidade
/// 
/// Esta tela permite que o usuário gerencie seus contatos de emergência para situações críticas
/// ✅ FUNCIONALIDADES:
/// - Visualizar lista de contatos de emergência
/// - Adicionar novos contatos de emergência
/// - Editar contatos existentes
/// - Remover contatos da lista
/// - Definir contato principal
/// - Integração com serviços de emergência
/// 
/// 🚨 DEBUG: Use esta tela para testar gerenciamento de contatos de emergência
/// 📱 CONSOLE: Procure por mensagens com [DEBUG] para acompanhar operações CRUD
class EmergencyContactsScreen extends StatefulWidget {
  @override
  _EmergencyContactsScreenState createState() => _EmergencyContactsScreenState();
}

/// 🎯 Estado da tela de contatos de emergência com gerenciamento de dados
/// 
/// 📋 RESPONSABILIDADES:
/// - Gerenciar controllers dos campos de texto
/// - Controlar estado de carregamento e erro
/// - Executar operações CRUD nos contatos
/// - Fornecer feedback visual ao usuário
/// 
/// 🐛 DEBUG TIP: Monitore logs de operações de banco de dados e validações
class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  /// 📝 Controller para o campo nome do contato
  final TextEditingController _nameController = TextEditingController();
  
  /// 📞 Controller para o campo telefone do contato
  final TextEditingController _phoneController = TextEditingController();
  
  /// 👥 Controller para o campo relacionamento/parentesco
  final TextEditingController _relationshipController = TextEditingController();

  /// 📋 Lista de contatos de emergência carregados
  List<EmergencyContact> _contacts = [];
  
  /// 🔄 Estado de carregamento da tela
  bool _isLoading = true;
  
  /// ❌ Mensagem de erro (se houver)
  String? _error;

  /// 🎨 Cores da identidade visual Vello definidas como constantes estáticas
  /// 🔵 Azul principal da marca
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Laranja secundário da marca
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  /// 🚀 Inicializa o estado do widget e carrega contatos
  /// 
  /// 📌 INICIALIZAÇÃO:
  /// - Carrega lista de contatos de emergência
  /// - Configura listeners para atualizações em tempo real
  /// 
  /// 🔄 DEBUG: Monitore logs de inicialização e carregamento
  @override
  void initState() {
    super.initState();
    print('🚀 [DEBUG] Inicializando tela de contatos de emergência...'); // Debug log
    _loadContacts();
  }

  /// 🧹 Limpa recursos quando o widget é removido da árvore
  /// 
  /// 🔄 LIMPEZA:
  /// - Disposa todos os controllers de texto
  /// 
  /// 🐛 DEBUG: Monitore se a limpeza está sendo executada corretamente
  @override
  void dispose() {
    print('🧹 [DEBUG] Limpando recursos da tela de contatos de emergência...'); // Debug log
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
    print('✅ [DEBUG] Controllers dispostos com sucesso'); // Debug log
  }

  /// 📊 Carrega lista de contatos de emergência do serviço
  /// 
  /// 🔄 PROCESSO:
  /// 1. Ativa estado de loading
  /// 2. Escuta stream de contatos
  /// 3. Atualiza UI com dados recebidos
  /// 4. Trata erros e exibe logs
  /// 
  /// 🐛 DEBUG: Monitore conexão com serviço e tratamento de erros
  void _loadContacts() {
    print('📊 [DEBUG] Iniciando carregamento de contatos...'); // Debug log
    
    setState(() {
      _isLoading = true;
      _error = null;
    });
    print('🔄 [DEBUG] Estado de loading ativado'); // Debug log

    // 🎧 Escuta stream de contatos de emergência
    EmergencyService.getEmergencyContacts().listen(
      (contacts) {
        print('📋 [DEBUG] Contatos recebidos: ${contacts.length} itens'); // Debug log
        if (mounted) {
          setState(() {
            _contacts = contacts;
            _isLoading = false;
            _error = null;
          });
          print('✅ [DEBUG] UI atualizada com ${contacts.length} contatos'); // Debug log
        }
      },
      onError: (error) {
        print('❌ [DEBUG] Erro ao carregar contatos: $error'); // Debug log
        if (mounted) {
          setState(() {
            _isLoading = false;
            _error = '❌ Erro ao carregar contatos: $error';
          });
        }
        // 📝 Log structured do erro
        LoggerService.error('Erro ao carregar contatos de emergência: $error', context: 'EMERGENCY_CONTACTS');
      },
    );
  }

  /// 🎨 Constrói a interface da tela de contatos de emergência
  /// 
  /// 📱 ESTRUTURA DA UI:
  /// - AppBar personalizada com botões de ação
  /// - Corpo principal condicionado pelo estado
  /// - FloatingActionButton para adicionar contatos
  /// 
  /// 🎯 DEBUG: Use esta build para verificar renderização condicional
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo interface da tela de contatos de emergência'); // Debug log
    
    return Scaffold(
      backgroundColor: velloLightGray,
      // 📱 Barra de aplicativo personalizada
      appBar: AppBar(
        title: const Text(
          '🚨 Contatos de Emergência',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: velloBlue,
          ),
        ),
        backgroundColor: VelloTokensPremium.white,
        foregroundColor: velloBlue,
        elevation: 2,
        // ⬅️ Botão voltar customizado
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
            print('⬅️ [DEBUG] Botão voltar pressionado'); // Debug log
            Navigator.pop(context);
          },
        ),
        // ➕ Botão adicionar no header
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: velloOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.add,
                color: velloOrange,
                size: 20,
              ),
            ),
            onPressed: () {
              print('➕ [DEBUG] Botão adicionar no header pressionado'); // Debug log
              _showAddContactDialog();
            },
          ),
        ],
      ),
      body: _buildBody(),
      // 🟠 FloatingActionButton para adicionar contatos
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('➕ [DEBUG] FloatingActionButton pressionado'); // Debug log
          _showAddContactDialog();
        },
        backgroundColor: velloOrange,
        child: const Icon(
          Icons.add,
          color: VelloTokensPremium.white,
        ),
      ),
    );
  }

  /// 🏗️ Constrói o corpo principal da tela baseado no estado atual
  /// 
  /// 📊 ESTADOS POSSÍVEIS:
  /// - Loading: Exibe indicador de carregamento
  /// - Error: Exibe mensagem de erro com retry
  /// - Empty: Exibe estado vazio com call-to-action
  /// - Data: Exibe lista de contatos
  /// 
  /// 🎯 DEBUG: Monitore qual estado está sendo renderizado
  Widget _buildBody() {
    print('🏗️ [DEBUG] Construindo corpo da tela - Loading: $_isLoading, Error: $_error, Contacts: ${_contacts.length}'); // Debug log
    
    // 🔄 Estado de carregamento
    if (_isLoading) {
      print('⏳ [DEBUG] Exibindo estado de loading'); // Debug log
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: velloOrange),
            SizedBox(height: 16),
            Text(
              '⏳ Carregando contatos...',
              style: TextStyle(
                fontSize: 16,
                color: velloBlue,
              ),
            ),
          ],
        ),
      );
    }

    // ❌ Estado de erro
    if (_error != null) {
      print('❌ [DEBUG] Exibindo estado de erro: $_error'); // Debug log
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🚨 Ícone de erro
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            // 📝 Mensagem de erro
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 24),
            // 🔄 Botão tentar novamente
            ElevatedButton(
              onPressed: () {
                print('🔄 [DEBUG] Botão tentar novamente pressionado'); // Debug log
                _loadContacts();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: velloOrange,
                foregroundColor: VelloTokensPremium.white,
              ),
              child: const Text('🔄 Tentar Novamente'),
            ),
          ],
        ),
      );
    }

    // 📭 Estado vazio (sem contatos)
    if (_contacts.isEmpty) {
      print('📭 [DEBUG] Exibindo estado vazio'); // Debug log
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 👥 Ícone de contatos vazio
            Icon(
              Icons.contacts,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            // 📝 Título do estado vazio
            Text(
              '📭 Nenhum contato cadastrado',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),
            const SizedBox(height: 8),
            // 📝 Descrição do estado vazio
            Text(
              '🛡️ Adicione contatos de emergência para\nmaior segurança nas suas viagens',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            // ➕ Botão adicionar contato
            ElevatedButton.icon(
              onPressed: () {
                print('➕ [DEBUG] Botão adicionar do estado vazio pressionado'); // Debug log
                _showAddContactDialog();
              },
              icon: const Icon(Icons.add),
              label: const Text('➕ Adicionar Contato'),
              style: ElevatedButton.styleFrom(
                backgroundColor: velloOrange,
                foregroundColor: VelloTokensPremium.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    // 📋 Estado com dados (lista de contatos)
    print('📋 [DEBUG] Exibindo lista com ${_contacts.length} contatos'); // Debug log
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _contacts.length,
      itemBuilder: (context, index) {
        final contact = _contacts[index];
        print('📋 [DEBUG] Renderizando contato $index: ${contact.name}'); // Debug log
        return _buildContactCard(contact);
      },
    );
  }

  /// 👤 Constrói card premium para cada contato de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Design premium com sombras e bordas arredondadas
  /// - Indicador visual para contato principal
  /// - Avatar personalizado com cores
  /// - Menu de opções com PopupMenuButton
  /// 
  /// 👥 DEBUG: Monitore renderização e identificação de contatos principais
  Widget _buildContactCard(EmergencyContact contact) {
    print('👤 [DEBUG] Construindo card para contato: ${contact.name} (Principal: ${contact.isPrimary})'); // Debug log
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            Row(
              children: [
                // 👤 Avatar do contato
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: contact.isPrimary ? velloOrange.withOpacity(0.1) : velloBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.person,
                    color: contact.isPrimary ? velloOrange : velloBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                
                // 📝 Informações do contato
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // 👤 Nome do contato
                          Expanded(
                            child: Text(
                              contact.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: velloBlue,
                              ),
                            ),
                          ),
                          // ⭐ Badge de contato principal
                          if (contact.isPrimary) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: velloOrange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: velloOrange.withOpacity(0.3)),
                              ),
                              child: const Text(
                                '⭐ Principal',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: velloOrange,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      // 📞 Telefone formatado
                      Text(
                        contact.formattedPhone,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      // 👥 Relacionamento
                      Text(
                        contact.relationship,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // ⚙️ Menu de opções
                PopupMenuButton<String>(
                  onSelected: (action) {
                    print('⚙️ [DEBUG] Ação selecionada: $action para ${contact.name}'); // Debug log
                    _handleContactAction(contact, action);
                  },
                  itemBuilder: (context) => [
                    // 📞 Opção ligar
                    const PopupMenuItem(
                      value: 'call',
                      child: Row(
                        children: [
                          Icon(Icons.phone, size: 18),
                          SizedBox(width: 8),
                          Text('📞 Ligar'),
                        ],
                      ),
                    ),
                    // ✏️ Opção editar
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('✏️ Editar'),
                        ],
                      ),
                    ),
                    // ⭐ Opção tornar principal (se não for principal)
                    if (!contact.isPrimary) ...[
                      const PopupMenuItem(
                        value: 'primary',
                        child: Row(
                          children: [
                            Icon(Icons.star, size: 18),
                            SizedBox(width: 8),
                            Text('⭐ Tornar Principal'),
                          ],
                        ),
                      ),
                    ],
                    // 🗑️ Opção excluir
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('🗑️ Excluir', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ➕ Exibe diálogo para adicionar ou editar contato de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Design premium com bordas arredondadas
  /// - Formulário completo com validação
  /// - Modo de edição quando contato é fornecido
  /// - Campos customizados com ícones
  /// 
  /// 📝 DEBUG: Monitore modo de operação (adicionar vs editar) e validações
  void _showAddContactDialog({EmergencyContact? contact}) {
    final isEditing = contact != null;
    print('➕ [DEBUG] Abrindo diálogo ${isEditing ? 'de edição' : 'de adição'}'); // Debug log

    // 📝 Preenche campos se estiver editando
    if (isEditing) {
      _nameController.text = contact.name;
      _phoneController.text = contact.phone;
      _relationshipController.text = contact.relationship;
      print('✏️ [DEBUG] Campos preenchidos para edição: ${contact.name}'); // Debug log
    } else {
      _nameController.clear();
      _phoneController.clear();
      _relationshipController.clear();
      print('🆕 [DEBUG] Campos limpos para novo contato'); // Debug log
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            // 🎯 Ícone do diálogo
            Icon(
              isEditing ? Icons.edit : Icons.person_add,
              color: velloOrange,
            ),
            const SizedBox(width: 8),
            // 📝 Título do diálogo
            Text(
              isEditing ? '✏️ Editar Contato' : '➕ Adicionar Contato',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 👤 Campo nome completo
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: '👤 Nome completo',
                  hintText: 'Ex: João Silva',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: velloOrange, width: 2),
                  ),
                  prefixIcon: const Icon(Icons.person, color: velloBlue),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  print('👤 [DEBUG] Nome alterado: $value'); // Debug log
                },
              ),
              const SizedBox(height: 16),
              
              // 📞 Campo telefone
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: '📞 Telefone',
                  hintText: 'Ex: (11) 99999-9999',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: velloOrange, width: 2),
                  ),
                  prefixIcon: const Icon(Icons.phone, color: velloBlue),
                ),
                keyboardType: TextInputType.phone,
                onChanged: (value) {
                  print('📞 [DEBUG] Telefone alterado: $value'); // Debug log
                },
              ),
              const SizedBox(height: 16),
              
              // 👥 Campo parentesco/relação
              TextField(
                controller: _relationshipController,
                decoration: InputDecoration(
                  labelText: '👥 Parentesco/Relação',
                  hintText: 'Ex: Mãe, Irmão, Amigo',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: velloOrange, width: 2),
                  ),
                  prefixIcon: const Icon(Icons.family_restroom, color: velloBlue),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  print('👥 [DEBUG] Relacionamento alterado: $value'); // Debug log
                },
              ),
            ],
          ),
        ),
        actions: [
          // ❌ Botão cancelar
          TextButton(
            onPressed: () {
              print('❌ [DEBUG] Cancelando operação'); // Debug log
              Navigator.pop(context);
            },
            child: Text(
              '❌ Cancelar',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          // ✅ Botão confirmar
          ElevatedButton(
            onPressed: () {
              print('✅ [DEBUG] Confirmando operação'); // Debug log
              isEditing ? _editContact(contact) : _addContact();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: velloOrange,
              foregroundColor: VelloTokensPremium.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              isEditing ? '💾 Salvar Alterações' : '➕ Adicionar Contato',
              style: TextStyle(color: VelloTokensPremium.white),
            ),
          ),
        ],
      ),
    );
  }

  /// ➕ Adiciona novo contato de emergência
  /// 
  /// 🔄 PROCESSO:
  /// 1. Valida formulário
  /// 2. Chama serviço para adicionar contato
  /// 3. Fecha diálogo
  /// 4. Exibe feedback de sucesso/erro
  /// 
  /// 💾 DEBUG: Monitore validação e resposta do serviço
  void _addContact() async {
    print('➕ [DEBUG] Iniciando adição de contato...'); // Debug log
    
    if (!_validateForm()) {
      print('❌ [DEBUG] Formulário inválido'); // Debug log
      return;
    }

    try {
      final success = await EmergencyService.addEmergencyContact(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        relationship: _relationshipController.text.trim(),
        isPrimary: _contacts.isEmpty, // 🏆 Primeiro contato é automaticamente principal
      );
      print('💾 [DEBUG] Resultado da adição: $success'); // Debug log

      Navigator.pop(context);

      if (success) {
        print('✅ [DEBUG] Contato adicionado com sucesso'); // Debug log
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Contato adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        print('❌ [DEBUG] Falha ao adicionar contato'); // Debug log
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao adicionar contato'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('💥 [DEBUG] Erro inesperado ao adicionar: $e'); // Debug log
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💥 Erro inesperado: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// ✏️ Edita contato de emergência existente
  /// 
  /// 🔄 PROCESSO:
  /// 1. Valida formulário
  /// 2. Chama serviço para atualizar contato
  /// 3. Fecha diálogo
  /// 4. Exibe feedback de sucesso/erro
  /// 
  /// 💾 DEBUG: Monitore dados enviados e resposta do serviço
  void _editContact(EmergencyContact contact) async {
    print('✏️ [DEBUG] Iniciando edição de contato: ${contact.name}'); // Debug log
    
    if (!_validateForm()) {
      print('❌ [DEBUG] Formulário inválido'); // Debug log
      return;
    }

    try {
      final success = await EmergencyService.updateEmergencyContact(
        contactId: contact.id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        relationship: _relationshipController.text.trim(),
        isPrimary: contact.isPrimary, // 🏆 Mantém status de principal
      );
      print('💾 [DEBUG] Resultado da edição: $success'); // Debug log

      Navigator.pop(context);

      if (success) {
        print('✅ [DEBUG] Contato editado com sucesso'); // Debug log
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Contato atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        print('❌ [DEBUG] Falha ao editar contato'); // Debug log
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao atualizar contato'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('💥 [DEBUG] Erro inesperado ao editar: $e'); // Debug log
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💥 Erro inesperado: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// ✅ Valida campos do formulário de contato
  /// 
  /// 📋 VALIDAÇÕES:
  /// - Nome não pode estar vazio
  /// - Telefone não pode estar vazio
  /// - Relacionamento não pode estar vazio
  /// 
  /// 🔍 DEBUG: Monitore quais campos estão falhando na validação
  bool _validateForm() {
    print('🔍 [DEBUG] Validando formulário...'); // Debug log
    
    if (_nameController.text.trim().isEmpty) {
      print('❌ [DEBUG] Campo nome vazio'); // Debug log
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Nome é obrigatório'), backgroundColor: Colors.red),
      );
      return false;
    }

    if (_phoneController.text.trim().isEmpty) {
      print('❌ [DEBUG] Campo telefone vazio'); // Debug log
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('📞 Telefone é obrigatório'), backgroundColor: Colors.red),
      );
      return false;
    }

    if (_relationshipController.text.trim().isEmpty) {
      print('❌ [DEBUG] Campo relacionamento vazio'); // Debug log
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('👥 Parentesco é obrigatório'), backgroundColor: Colors.red),
      );
      return false;
    }

    print('✅ [DEBUG] Formulário válido'); // Debug log
    return true;
  }

  /// ⚙️ Manipula ações do menu de contexto dos contatos
  /// 
  /// 📋 AÇÕES DISPONÍVEIS:
  /// - 'edit': Abre diálogo de edição
  /// - 'call': Realiza ligação de emergência
  /// - 'primary': Define como contato principal
  /// - 'delete': Remove contato da lista
  /// 
  /// 🔄 DEBUG: Monitore qual ação foi selecionada e execute
  void _handleContactAction(EmergencyContact contact, String action) async {
    print('⚙️ [DEBUG] Processando ação: $action para ${contact.name}'); // Debug log
    
    switch (action) {
      case 'edit':
        print('✏️ [DEBUG] Abrindo edição para: ${contact.name}'); // Debug log
        _showAddContactDialog(contact: contact);
        break;

      case 'call':
        print('📞 [DEBUG] Realizando ligação para: ${contact.phone}'); // Debug log
        await EmergencyService.makeEmergencyCall(contact.phone);
        break;

      case 'primary':
        print('⭐ [DEBUG] Definindo como principal: ${contact.name}'); // Debug log
        final success = await EmergencyService.updateEmergencyContact(
          contactId: contact.id,
          name: contact.name,
          phone: contact.phone,
          relationship: contact.relationship,
          isPrimary: true, // 🏆 Define como principal
        );

        if (success) {
          print('✅ [DEBUG] Contato principal definido com sucesso'); // Debug log
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⭐ ${contact.name} agora é o contato principal'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          print('❌ [DEBUG] Falha ao definir contato principal'); // Debug log
        }
        break;

      case 'delete':
        print('🗑️ [DEBUG] Solicitando confirmação de exclusão para: ${contact.name}'); // Debug log
        _showDeleteConfirmation(contact);
        break;
        
      default:
        print('❓ [DEBUG] Ação desconhecida: $action'); // Debug log
    }
  }

  /// 🗑️ Exibe diálogo de confirmação para remover contato
  /// 
  /// ⚠️ CARACTERÍSTICAS:
  /// - Confirma ação destrutiva
  /// - Exibe nome do contato a ser removido
  /// - Botões de cancelar e confirmar
  /// 
  /// 🚨 DEBUG: Monitore confirmações para evitar exclusões acidentais
  void _showDeleteConfirmation(EmergencyContact contact) {
    print('🗑️ [DEBUG] Exibindo confirmação de exclusão para: ${contact.name}'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🗑️ Remover Contato'),
        content: Text('⚠️ Deseja remover ${contact.name} dos seus contatos de emergência?'),
        actions: [
          // ❌ Botão cancelar
          TextButton(
            onPressed: () {
              print('❌ [DEBUG] Cancelando exclusão'); // Debug log
              Navigator.pop(context);
            },
            child: Text('❌ Cancelar'),
          ),
          // 🗑️ Botão confirmar remoção
          ElevatedButton(
            onPressed: () async {
              print('🗑️ [DEBUG] Confirmando exclusão de: ${contact.name}'); // Debug log
              Navigator.pop(context);
              
              final success = await EmergencyService.removeEmergencyContact(contact.id);

              if (success) {
                print('✅ [DEBUG] Contato removido com sucesso'); // Debug log
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🗑️ Contato removido'),
                    backgroundColor: velloOrange,
                  ),
                );
              } else {
                print('❌ [DEBUG] Falha ao remover contato'); // Debug log
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Erro ao remover contato'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('🗑️ Remover', style: TextStyle(color: VelloTokensPremium.white)),
          ),
        ],
      ),
    );
  }
}