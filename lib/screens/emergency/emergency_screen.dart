import 'package:flutter/material.dart';
import '../../services/emergency_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// 🚨 Tela Principal de Emergência do Aplicativo Vello Mobilidade
/// 
/// Esta tela fornece acesso rápido a recursos de emergência durante viagens
/// ✅ FUNCIONALIDADES:
/// - Botão de emergência com ativação por toque longo
/// - Lista de números de emergência (190, 192, 193, 191)
/// - Gerenciamento de contatos de emergência pessoais
/// - Histórico de alertas de emergência
/// - Interface que muda de cor quando emergência é ativada
/// 
/// 🚨 DEBUG: Use esta tela para testar sistema de emergência
/// 📱 CONSOLE: Procure por mensagens com [DEBUG] para acompanhar ativações
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({Key? key}) : super(key: key);

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

/// 🎯 Estado da tela de emergência com controle de ativação
/// 
/// 📋 RESPONSABILIDADES:
/// - Controlar estado de emergência ativada/normal
/// - Gerenciar interface adaptativa baseada no estado
/// - Executar ações de emergência e notificações
/// - Integrar com serviços de emergência e contatos
/// 
/// 🐛 DEBUG TIP: Monitore mudanças de estado e ações de emergência
class _EmergencyScreenState extends State<EmergencyScreen> {
  /// 🚨 Estado indicando se a emergência foi ativada
  bool _emergencyTriggered = false;

  /// 🎨 Cores da identidade visual Vello definidas como constantes estáticas
  /// 🔵 Azul principal da marca
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Laranja secundário da marca
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  /// 🎨 Constrói a interface da tela de emergência
  /// 
  /// 📱 ESTRUTURA DA UI:
  /// - Interface adaptativa baseada no estado de emergência
  /// - AppBar que muda de cor quando emergência ativada
  /// - Corpo principal condicionado pelo estado
  /// 
  /// 🎯 DEBUG: Use esta build para verificar mudanças visuais de estado
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo interface de emergência - Estado: ${_emergencyTriggered ? "ATIVADA" : "NORMAL"}'); // Debug log
    
    return Scaffold(
      backgroundColor: _emergencyTriggered ? Colors.red[50] : velloLightGray,
      // 📱 Barra de aplicativo adaptativa
      appBar: AppBar(
        title: const Text(
          '🚨 Emergência',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _emergencyTriggered ? Colors.red : VelloTokensPremium.white,
        elevation: 0,
        foregroundColor: _emergencyTriggered ? VelloTokensPremium.white : velloBlue,
        // ⬅️ Botão voltar adaptativo
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _emergencyTriggered
                  ? VelloTokensPremium.white.withOpacity(0.2)
                  : velloOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.arrow_back,
              color: _emergencyTriggered ? VelloTokensPremium.white : velloOrange,
              size: 20,
            ),
          ),
          onPressed: () {
            print('⬅️ [DEBUG] Botão voltar pressionado no estado: ${_emergencyTriggered ? "EMERGÊNCIA" : "NORMAL"}'); // Debug log
            Navigator.pop(context);
          },
        ),
        // ⚙️ Botão configurações adaptativo
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _emergencyTriggered
                    ? VelloTokensPremium.white.withOpacity(0.2)
                    : velloBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.settings,
                color: _emergencyTriggered ? VelloTokensPremium.white : velloBlue,
                size: 20,
              ),
            ),
            onPressed: () {
              print('⚙️ [DEBUG] Botão configurações pressionado'); // Debug log
              _showEmergencySettings();
            },
            tooltip: '⚙️ Configurações',
          ),
        ],
      ),
      body: _emergencyTriggered ? _buildEmergencyActiveView() : _buildNormalView(),
    );
  }

  /// 🏠 Constrói a visualização normal (emergência não ativada)
  /// 
  /// 📱 COMPONENTES:
  /// - Botão de emergência principal
  /// - Lista de números de emergência oficiais
  /// - Seção de contatos de emergência pessoais
  /// - Histórico de alertas anteriores
  /// 
  /// 🎯 DEBUG: Monitore renderização de todos os componentes principais
  Widget _buildNormalView() {
    print('🏠 [DEBUG] Construindo visualização normal'); // Debug log
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🚨 Botão de emergência principal
          _buildEmergencyButton(),

          const SizedBox(height: 24),

          // 📞 Números de emergência oficiais
          _buildEmergencyNumbers(),

          const SizedBox(height: 24),

          // 👥 Contatos de emergência pessoais
          _buildEmergencyContacts(),

          const SizedBox(height: 24),

          // 📋 Histórico de alertas
          _buildAlertHistory(),
        ],
      ),
    );
  }

  /// 🚨 Constrói a visualização quando emergência está ativada
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Interface centralizada com cores de alerta
  /// - Ícone grande de aviso pulsante
  /// - Mensagens claras sobre o estado da emergência
  /// - Botões de ação rápida (ligar 190, cancelar)
  /// 
  /// 🚨 DEBUG: Monitore se a interface de emergência está visível e funcional
  Widget _buildEmergencyActiveView() {
    print('🚨 [DEBUG] Construindo visualização de emergência ativada'); // Debug log
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ⚠️ Ícone de aviso grande com animação
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.warning,
                size: 80,
                color: VelloTokensPremium.white,
              ),
            ),

            const SizedBox(height: 32),

            // 🚨 Título de emergência ativada
            const Text(
              '🚨 EMERGÊNCIA ATIVADA',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 16),

            // 📝 Mensagem informativa
            const Text(
              '✅ Seus contatos de emergência foram notificados.\n🚑 Ajuda está a caminho.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 32),

            // 🎛️ Botões de ação rápida
            Row(
              children: [
                // 📞 Botão ligar 190
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print('📞 [DEBUG] Botão ligar 190 pressionado'); // Debug log
                      _callPolice();
                    },
                    icon: const Icon(Icons.phone, color: VelloTokensPremium.white),
                    label: const Text(
                      '📞 Ligar 190',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: VelloTokensPremium.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // ❌ Botão cancelar emergência
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print('❌ [DEBUG] Botão cancelar emergência pressionado'); // Debug log
                      _cancelEmergency();
                    },
                    icon: const Icon(Icons.cancel, color: VelloTokensPremium.white),
                    label: const Text(
                      '❌ Cancelar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: VelloTokensPremium.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🚨 Constrói o botão de emergência principal
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Design chamativo com sombras vermelhas
  /// - Instruções claras de uso (pressionar e segurar)
  /// - GestureDetector para toque longo
  /// - Ícone de aviso proeminente
  /// 
  /// 👆 DEBUG: Monitore detecção de toque longo e ativação
  Widget _buildEmergencyButton() {
    print('🚨 [DEBUG] Construindo botão de emergência principal'); // Debug log
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 🏷️ Título da seção
            const Text(
              '🚨 Botão de Emergência',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),

            const SizedBox(height: 16),

            // 📝 Instruções de uso
            const Text(
              '👆 Pressione e segure por 3 segundos para ativar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 24),

            // 🚨 Botão de emergência interativo
            GestureDetector(
              onLongPress: () {
                print('👆 [DEBUG] Long press detectado - ativando emergência'); // Debug log
                _triggerEmergency();
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.warning,
                    size: 50,
                    color: VelloTokensPremium.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🏷️ Label do botão
            const Text(
              '🚨 EMERGÊNCIA',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📞 Constrói seção de números de emergência oficiais
  /// 
  /// 📋 NÚMEROS INCLUÍDOS:
  /// - 190 (Polícia)
  /// - 192 (SAMU)
  /// - 193 (Bombeiros)
  /// - 191 (Polícia Rodoviária)
  /// 
  /// 🎨 DEBUG: Monitore renderização da lista e cores dos cards
  Widget _buildEmergencyNumbers() {
    print('📞 [DEBUG] Construindo seção de números de emergência'); // Debug log
    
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                // 📞 Ícone da seção
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.phone,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // 📝 Título da seção
                const Text(
                  '📞 Números de Emergência',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 📋 Lista de números de emergência
            ...EmergencyService.defaultEmergencyNumbers.entries.map(
              (entry) {
                print('📞 [DEBUG] Renderizando número: ${entry.key} - ${entry.value}'); // Debug log
                return _buildEmergencyNumberCard(entry.key, entry.value);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 📞 Constrói card individual para número de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Ícone personalizado baseado no tipo de serviço
  /// - Cores temáticas para cada serviço
  /// - Ação de toque para fazer ligação
  /// - Layout responsivo com ListTile
  /// 
  /// 🎯 DEBUG: Monitore atribuição de cores e ícones corretos
  Widget _buildEmergencyNumberCard(String name, String number) {
    print('📞 [DEBUG] Construindo card para: $name ($number)'); // Debug log
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: velloLightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        // 🎯 Avatar com cor personalizada
        leading: CircleAvatar(
          backgroundColor: _getNumberColor(name).withOpacity(0.1),
          child: Icon(
            _getNumberIcon(name),
            color: _getNumberColor(name),
            size: 20,
          ),
        ),
        // 📝 Nome do serviço
        title: Text(
          name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: velloBlue,
          ),
        ),
        // 📞 Número formatado
        trailing: Text(
          number,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _getNumberColor(name),
          ),
        ),
        onTap: () {
          print('📞 [DEBUG] Ligando para $name ($number)'); // Debug log
          EmergencyService.makeEmergencyCall(number);
        },
      ),
    );
  }

  /// 🎨 Retorna cor personalizada baseada no nome do serviço
  /// 
  /// 🎯 CORES POR SERVIÇO:
  /// - Polícia: Azul
  /// - SAMU: Vermelho
  /// - Bombeiros: Laranja
  /// - Polícia Rodoviária: Verde
  /// 
  /// 🎨 DEBUG: Monitore atribuição correta de cores
  Color _getNumberColor(String name) {
    print('🎨 [DEBUG] Obtendo cor para serviço: $name'); // Debug log
    
    switch (name) {
      case 'Polícia':
        return Colors.blue;
      case 'SAMU':
        return Colors.red;
      case 'Bombeiros':  
        return Colors.orange;
      case 'Polícia Rodoviária':
        return Colors.green;
      default:
        return velloBlue;
    }
  }

  /// 🎯 Retorna ícone personalizado baseado no nome do serviço
  /// 
  /// 📍 ÍCONES POR SERVIÇO:
  /// - Polícia: local_police
  /// - SAMU: local_hospital
  /// - Bombeiros: local_fire_department
  /// - Polícia Rodoviária: traffic
  /// 
  /// 🎨 DEBUG: Monitore atribuição correta de ícones
  IconData _getNumberIcon(String name) {
    print('🎯 [DEBUG] Obtendo ícone para serviço: $name'); // Debug log
    
    switch (name) {
      case 'Polícia':
        return Icons.local_police;
      case 'SAMU':
        return Icons.local_hospital;
      case 'Bombeiros':
        return Icons.local_fire_department;
      case 'Polícia Rodoviária':
        return Icons.traffic;
      default:
        return Icons.phone;
    }
  }

  /// 👥 Constrói seção de contatos de emergência pessoais
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - StreamBuilder para dados em tempo real
  /// - Estado vazio com call-to-action
  /// - Lista de contatos com menu de opções
  /// - Indicador de contato principal
  /// 
  /// 📊 DEBUG: Monitore carregamento de contatos e renderização
  Widget _buildEmergencyContacts() {
    print('👥 [DEBUG] Construindo seção de contatos de emergência'); // Debug log
    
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                // 👥 Ícone da seção
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: velloOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.contact_phone,
                    color: velloOrange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // 📝 Título da seção
                const Expanded(
                  child: Text(
                    '👥 Contatos de Emergência',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                  ),
                ),
                // ➕ Botão adicionar contato
                IconButton(
                  onPressed: () {
                    print('➕ [DEBUG] Botão adicionar contato pressionado'); // Debug log
                    _addEmergencyContact();
                  },
                  icon: const Icon(Icons.add, color: velloOrange),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 📊 StreamBuilder para contatos em tempo real
            StreamBuilder<List<EmergencyContact>>(
              stream: EmergencyService.getEmergencyContacts(),
              builder: (context, snapshot) {
                // 🔄 Estado de carregamento
                if (snapshot.connectionState == ConnectionState.waiting) {
                  print('⏳ [DEBUG] Carregando contatos...'); // Debug log
                  return const Center(
                    child: CircularProgressIndicator(color: velloOrange),
                  );
                }

                final contacts = snapshot.data ?? [];
                print('📋 [DEBUG] Contatos carregados: ${contacts.length}'); // Debug log

                // 📭 Estado vazio
                if (contacts.isEmpty) {
                  print('📭 [DEBUG] Nenhum contato encontrado'); // Debug log
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: velloLightGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        // 👥 Ícone de estado vazio
                        Icon(
                          Icons.person_add_alt,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        // 📝 Título do estado vazio
                        Text(
                          '📭 Nenhum contato cadastrado',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // ➕ Botão adicionar contato
                        TextButton(
                          onPressed: () {
                            print('➕ [DEBUG] Botão adicionar (estado vazio) pressionado'); // Debug log
                            _addEmergencyContact();
                          },
                          child: const Text('➕ Adicionar contato'),
                        ),
                      ],
                    ),
                  );
                }

                // 📋 Lista de contatos
                return Column(
                  children: contacts.map((contact) {
                    print('👤 [DEBUG] Renderizando contato: ${contact.name}'); // Debug log
                    return _buildContactCard(contact);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 👤 Constrói card individual para contato de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Indicador visual para contato principal
  /// - Informações completas (nome, telefone, relação)
  /// - Menu popup com opções de ação
  /// - Design responsivo com cores temáticas
  /// 
  /// 👥 DEBUG: Monitore renderização e identificação de contatos principais
  Widget _buildContactCard(EmergencyContact contact) {
    print('👤 [DEBUG] Construindo card para contato: ${contact.name} (Principal: ${contact.isPrimary})'); // Debug log
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: velloLightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        // 🎯 Avatar com indicador principal
        leading: CircleAvatar(
          backgroundColor: contact.isPrimary ? velloOrange.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
          child: Icon(
            contact.isPrimary ? Icons.star : Icons.person,
            color: contact.isPrimary ? velloOrange : Colors.grey,
            size: 20,
          ),
        ),
        // 📝 Nome do contato
        title: Text(
          contact.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: velloBlue,
          ),
        ),
        // 📋 Informações detalhadas
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📞 Telefone formatado
            Text(
              contact.formattedPhone,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 2),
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
        // ⚙️ Menu de opções
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Colors.grey[600], size: 20),
          onSelected: (value) {
            print('⚙️ [DEBUG] Ação selecionada: $value para ${contact.name}'); // Debug log
            switch (value) {
              case 'call':
                print('📞 [DEBUG] Ligando para: ${contact.phone}'); // Debug log
                EmergencyService.makeEmergencyCall(contact.phone);
                break;
              case 'whatsapp':
                print('💬 [DEBUG] Abrindo WhatsApp para: ${contact.name}'); // Debug log
                // 🚧 Implementar compartilhamento via WhatsApp
                break;
              case 'edit':
                print('✏️ [DEBUG] Editando contato: ${contact.name}'); // Debug log
                _editEmergencyContact(contact);
                break;
              case 'delete':
                print('🗑️ [DEBUG] Excluindo contato: ${contact.name}'); // Debug log
                _deleteEmergencyContact(contact);
                break;
            }
          },
          itemBuilder: (context) => [
            // 📞 Opção ligar
            const PopupMenuItem<String>(
              value: 'call',
              child: Row(
                children: [
                  Icon(Icons.phone, size: 16),
                  SizedBox(width: 8),
                  Text('📞 Ligar'),
                ],
              ),
            ),
            // 💬 Opção WhatsApp
            const PopupMenuItem<String>(
              value: 'whatsapp',
              child: Row(
                children: [
                  Icon(Icons.chat, size: 16),
                  SizedBox(width: 8),
                  Text('💬 WhatsApp'),
                ],
              ),
            ),
            // ✏️ Opção editar
            const PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16),
                  SizedBox(width: 8),
                  Text('✏️ Editar'),
                ],
              ),
            ),
            // 🗑️ Opção excluir
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Text('🗑️ Excluir', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📋 Constrói seção de histórico de alertas de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - StreamBuilder para dados em tempo real
  /// - Lista dos últimos 5 alertas
  /// - Cards com informações de tipo, status e data
  /// - Estados visuais diferenciados por status
  /// 
  /// 📊 DEBUG: Monitore carregamento do histórico e formatação de datas
  Widget _buildAlertHistory() {
    print('📋 [DEBUG] Construindo seção de histórico de alertas'); // Debug log
    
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                // 📋 Ícone da seção
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Colors.grey,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // 📝 Título da seção
                const Text(
                  '📋 Histórico de Alertas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 📊 StreamBuilder para alertas em tempo real
            StreamBuilder<List<EmergencyAlert>>(
              stream: EmergencyService.getUserAlerts(),
              builder: (context, snapshot) {
                // 🔄 Estado de carregamento
                if (snapshot.connectionState == ConnectionState.waiting) {
                  print('⏳ [DEBUG] Carregando histórico de alertas...'); // Debug log
                  return const Center(
                    child: CircularProgressIndicator(color: velloOrange),
                  );
                }

                final alerts = snapshot.data ?? [];
                print('📋 [DEBUG] Alertas carregados: ${alerts.length}'); // Debug log

                // 📭 Estado vazio
                if (alerts.isEmpty) {
                  print('📭 [DEBUG] Nenhum alerta no histórico'); // Debug log
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: velloLightGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '📭 Nenhum alerta registrado',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  );
                }

                // 📋 Lista dos últimos 5 alertas
                return Column(
                  children: alerts.take(5).map((alert) {
                    print('🚨 [DEBUG] Renderizando alerta: ${_getAlertTypeLabel(alert.type)} - ${_getAlertStatusLabel(alert.status)}'); // Debug log
                    return _buildAlertCard(alert);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 🚨 Constrói card individual para alerta de emergência
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Ícone e cor baseados no tipo de alerta
  /// - Badge de status colorido
  /// - Data formatada de forma amigável
  /// - Layout compacto e informativo
  /// 
  /// ⚠️ DEBUG: Monitore mapeamento correto de tipos e status
  Widget _buildAlertCard(EmergencyAlert alert) {
    print('🚨 [DEBUG] Construindo card para alerta: ${_getAlertTypeLabel(alert.type)} (${_getAlertStatusLabel(alert.status)})'); // Debug log
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: velloLightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // 🎯 Ícone do tipo de alerta
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _getAlertStatusColor(alert.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _getAlertIcon(alert.type),
              color: _getAlertStatusColor(alert.status),
              size: 16,
            ),
          ),

          const SizedBox(width: 12),

          // 📝 Informações do alerta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏷️ Tipo do alerta
                Text(
                  _getAlertTypeLabel(alert.type),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: velloBlue,
                  ),
                ),
                const SizedBox(height: 2),
                // 📅 Data formatada
                Text(
                  _formatDate(alert.triggeredAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // 🏷️ Badge de status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getAlertStatusColor(alert.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getAlertStatusLabel(alert.status),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _getAlertStatusColor(alert.status),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🎨 Retorna cor baseada no status do alerta
  /// 
  /// 🎯 CORES POR STATUS:
  /// - Ativo: Vermelho
  /// - Resolvido: Verde
  /// - Cancelado: Cinza
  /// 
  /// 🎨 DEBUG: Monitore mapeamento correto de cores
  Color _getAlertStatusColor(EmergencyStatus status) {
    switch (status) {
      case EmergencyStatus.active:
        return Colors.red;
      case EmergencyStatus.resolved:
        return Colors.green;
      case EmergencyStatus.cancelled:
        return Colors.grey;
    }
  }

  /// 🎯 Retorna ícone baseado no tipo de alerta
  /// 
  /// 📍 ÍCONES POR TIPO:
  /// - Geral: warning
  /// - Médico: local_hospital
  /// - Segurança: security
  /// - Acidente: car_crash
  /// - Assédio: report
  /// 
  /// 🎨 DEBUG: Monitore atribuição correta de ícones
  IconData _getAlertIcon(EmergencyType type) {
    switch (type) {
      case EmergencyType.general:
        return Icons.warning;
      case EmergencyType.medical:
        return Icons.local_hospital;
      case EmergencyType.safety:
        return Icons.security;
      case EmergencyType.accident:
        return Icons.car_crash;
      case EmergencyType.harassment:
        return Icons.report;
    }
  }

  /// 🏷️ Retorna label amigável para tipo de alerta
  /// 
  /// 📝 LABELS POR TIPO:
  /// - General: Emergência Geral
  /// - Medical: Emergência Médica
  /// - Safety: Segurança
  /// - Accident: Acidente
  /// - Harassment: Assédio
  /// 
  /// 📝 DEBUG: Monitore tradução correta dos tipos
  String _getAlertTypeLabel(EmergencyType type) {
    switch (type) {
      case EmergencyType.general:
        return 'Emergência Geral';
      case EmergencyType.medical:
        return 'Emergência Médica';
      case EmergencyType.safety:
        return 'Segurança';
      case EmergencyType.accident:
        return 'Acidente';
      case EmergencyType.harassment:
        return 'Assédio';
    }
  }

  /// 🏷️ Retorna label amigável para status de alerta
  /// 
  /// 📝 LABELS POR STATUS:
  /// - Active: Ativo
  /// - Resolved: Resolvido
  /// - Cancelled: Cancelado
  /// 
  /// 📝 DEBUG: Monitore tradução correta dos status
  String _getAlertStatusLabel(EmergencyStatus status) {
    switch (status) {
      case EmergencyStatus.active:
        return 'Ativo';
      case EmergencyStatus.resolved:
        return 'Resolvido';
      case EmergencyStatus.cancelled:
        return 'Cancelado';
    }
  }

  /// 📅 Formata data de forma amigável (ex: "2 horas atrás")
  /// 
  /// 🕒 FORMATOS:
  /// - Menos de 1 minuto: "Agora"
  /// - Minutos: "X minuto(s) atrás"
  /// - Horas: "X hora(s) atrás"
  /// - Dias: "X dia(s) atrás"
  /// 
  /// 📅 DEBUG: Monitore cálculos de diferença de tempo
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    print('📅 [DEBUG] Formatando data: $date (diferença: ${difference.inMinutes} minutos)'); // Debug log

    if (difference.inDays > 0) {
      return '${difference.inDays} dia${difference.inDays > 1 ? 's' : ''} atrás';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hora${difference.inHours > 1 ? 's' : ''} atrás';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''} atrás';
    } else {
      return 'Agora';
    }
  }

  /// 🚨 Ativa alerta de emergência
  /// 
  /// 🔄 PROCESSO:
  /// 1. Muda estado visual para emergência ativada
  /// 2. Chama serviço para disparar alerta
  /// 3. Exibe feedback de confirmação
  /// 4. Trata erros e reverte estado se necessário
  /// 
  /// 🚨 DEBUG: Monitore mudança de estado e resposta do serviço
  Future<void> _triggerEmergency() async {
    print('🚨 [DEBUG] Ativando alerta de emergência...'); // Debug log
    
    setState(() {
      _emergencyTriggered = true;
    });
    print('✅ [DEBUG] Estado visual alterado para emergência ativada'); // Debug log

    try {
      await EmergencyService.triggerEmergencyAlert(
        type: EmergencyType.general,
        notes: 'Alerta de emergência ativado pelo usuário',
      );
      print('✅ [DEBUG] Alerta enviado com sucesso'); // Debug log

      // 📢 Simular notificação
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🚨 Alerta de emergência ativado! Contatos notificados.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      print('❌ [DEBUG] Erro ao ativar emergência: $e'); // Debug log
      LoggerService.info('Erro ao ativar emergência: $e', context: 'EmergencyScreen');
      
      // 🔄 Reverte estado em caso de erro
      setState(() {
        _emergencyTriggered = false;
      });
      print('🔄 [DEBUG] Estado revertido devido ao erro'); // Debug log
    }
  }

  /// ❌ Cancela alerta de emergência ativo
  /// 
  /// 🔄 PROCESSO:
  /// 1. Reverte estado visual para normal
  /// 2. Exibe feedback de cancelamento
  /// 
  /// ❌ DEBUG: Monitore cancelamento e mudança de estado
  Future<void> _cancelEmergency() async {
    print('❌ [DEBUG] Cancelando alerta de emergência...'); // Debug log
    
    setState(() {
      _emergencyTriggered = false;
    });
    print('✅ [DEBUG] Estado visual revertido para normal'); // Debug log

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ Alerta de emergência cancelado.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// 📞 Realiza ligação para polícia (190)
  /// 
  /// 🚨 DEBUG: Monitore chamada para serviço de emergência
  Future<void> _callPolice() async {
    print('📞 [DEBUG] Ligando para polícia (190)...'); // Debug log
    await EmergencyService.makeEmergencyCall('190');
  }

  /// ⚙️ Exibe diálogo de configurações de emergência
  /// 
  /// 🚧 PLACEHOLDER: Funcionalidade em desenvolvimento
  /// 
  /// 🔧 DEBUG: Monitore abertura do diálogo de configurações
  void _showEmergencySettings() {
    print('⚙️ [DEBUG] Abrindo configurações de emergência...'); // Debug log
    
    // 🚧 Implementar tela de configurações de emergência
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚙️ Configurações de Emergência'),
        content: const Text('🚧 Configurações em desenvolvimento...'),
        actions: [
          TextButton(
            onPressed: () {
              print('✅ [DEBUG] Fechando configurações'); // Debug log
              Navigator.pop(context);
            },
            child: const Text('✅ OK'),
          ),
        ],
      ),
    );
  }

  /// ➕ Abre diálogo para adicionar contato de emergência
  /// 
  /// 🔗 DEBUG: Monitore navegação para dialog de adição
  void _addEmergencyContact() {
    print('➕ [DEBUG] Abrindo diálogo de adicionar contato...'); // Debug log
    
    // 🚧 Implementar dialog para adicionar contato
    showDialog(
      context: context,
      builder: (context) => _AddEmergencyContactDialog(),
    );
  }

  /// ✏️ Abre diálogo para editar contato de emergência
  /// 
  /// 🔗 DEBUG: Monitore navegação para dialog de edição
  void _editEmergencyContact(EmergencyContact contact) {
    print('✏️ [DEBUG] Abrindo diálogo de edição para: ${contact.name}'); // Debug log
    
    // 🚧 Implementar dialog para editar contato
    showDialog(
      context: context,
      builder: (context) => _EditEmergencyContactDialog(contact: contact),
    );
  }

  /// 🗑️ Exibe confirmação para excluir contato de emergência
  /// 
  /// ⚠️ DEBUG: Monitore confirmação de exclusão para evitar perdas acidentais
  void _deleteEmergencyContact(EmergencyContact contact) {
    print('🗑️ [DEBUG] Solicitando confirmação de exclusão para: ${contact.name}'); // Debug log
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🗑️ Excluir Contato'),
        content: Text('⚠️ Tem certeza que deseja excluir ${contact.name}?'),
        actions: [
          // ❌ Botão cancelar
          TextButton(
            onPressed: () {
              print('❌ [DEBUG] Cancelando exclusão'); // Debug log
              Navigator.pop(context);
            },
            child: const Text('❌ Cancelar'),
          ),
          // 🗑️ Botão confirmar exclusão
          ElevatedButton(
            onPressed: () async {
              print('🗑️ [DEBUG] Confirmando exclusão de: ${contact.name}'); // Debug log
              Navigator.pop(context);
              
              final success = await EmergencyService.removeEmergencyContact(contact.id);
              if (success && mounted) {
                print('✅ [DEBUG] Contato excluído com sucesso'); // Debug log
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🗑️ Contato excluído com sucesso!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                print('❌ [DEBUG] Falha ao excluir contato'); // Debug log
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('🗑️ Excluir', style: TextStyle(color: VelloTokensPremium.white)),
          ),
        ],
      ),
    );
  }
}

/// ➕ Diálogo para adicionar contato de emergência
/// 
/// 📝 CARACTERÍSTICAS:
/// - Formulário completo com validação
/// - Controllers para todos os campos
/// - Checkbox para contato principal
/// - Estado de loading durante salvamento
/// 
/// 🔧 DEBUG: Monitore preenchimento de campos e validações
class _AddEmergencyContactDialog extends StatefulWidget {
  @override
  State<_AddEmergencyContactDialog> createState() => _AddEmergencyContactDialogState();
}

/// 🎯 Estado do diálogo de adição com controles de formulário
class _AddEmergencyContactDialogState extends State<_AddEmergencyContactDialog> {
  /// 📝 Controllers para os campos do formulário
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _relationshipController = TextEditingController();
  
  /// ⭐ Estado do checkbox de contato principal
  bool _isPrimary = false;
  
  /// 🔄 Estado de loading durante salvamento
  bool _isLoading = false;

  /// 🧹 Limpa recursos do diálogo
  @override
  void dispose() {
    print('🧹 [DEBUG] Limpando recursos do diálogo de adição'); // Debug log
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  /// 💾 Salva novo contato de emergência
  /// 
  /// 🔄 PROCESSO:
  /// 1. Valida campos obrigatórios
  /// 2. Ativa estado de loading
  /// 3. Chama serviço para salvar
  /// 4. Exibe feedback e fecha diálogo
  /// 
  /// 💾 DEBUG: Monitore validação, salvamento e tratamento de erros
  Future<void> _saveContact() async {
    print('💾 [DEBUG] Salvando novo contato...'); // Debug log
    
    // ✅ Valida campos obrigatórios
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _relationshipController.text.trim().isEmpty) {
      print('❌ [DEBUG] Campos obrigatórios não preenchidos'); // Debug log
      return;
    }

    setState(() {
      _isLoading = true;
    });
    print('🔄 [DEBUG] Estado de loading ativado'); // Debug log

    try {
      final success = await EmergencyService.addEmergencyContact(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        relationship: _relationshipController.text.trim(),
        isPrimary: _isPrimary,
      );
      print('💾 [DEBUG] Resultado do salvamento: $success'); // Debug log

      if (success && mounted) {
        print('✅ [DEBUG] Contato salvo com sucesso'); // Debug log
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Contato adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ [DEBUG] Erro ao salvar contato: $e'); // Debug log
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao adicionar contato: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('🔄 [DEBUG] Estado de loading desativado'); // Debug log
      }
    }
  }

  /// 🎨 Constrói interface do diálogo de adição
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo diálogo de adicionar contato'); // Debug log
    
    return AlertDialog(
      title: const Text('➕ Adicionar Contato de Emergência'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 👤 Campo nome
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '👤 Nome',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              print('👤 [DEBUG] Nome alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // 📞 Campo telefone
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: '📞 Telefone',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (value) {
              print('📞 [DEBUG] Telefone alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // 👥 Campo relacionamento
          TextField(
            controller: _relationshipController,
            decoration: const InputDecoration(
              labelText: '👥 Parentesco/Relação',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              print('👥 [DEBUG] Relacionamento alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // ⭐ Checkbox contato principal
          CheckboxListTile(
            title: const Text('⭐ Contato principal'),
            subtitle: const Text('Será o primeiro a ser notificado'),
            value: _isPrimary,
            onChanged: (value) {
              setState(() {
                _isPrimary = value ?? false;
              });
              print('⭐ [DEBUG] Contato principal alterado: $_isPrimary'); // Debug log
            },
          ),
        ],
      ),
      actions: [
        // ❌ Botão cancelar
        TextButton(
          onPressed: () {
            print('❌ [DEBUG] Cancelando adição de contato'); // Debug log
            Navigator.pop(context);
          },
          child: const Text('❌ Cancelar'),
        ),
        // ➕ Botão adicionar
        ElevatedButton(
          onPressed: _isLoading ? null : _saveContact,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('➕ Adicionar'),
        ),
      ],
    );
  }
}

/// ✏️ Diálogo para editar contato de emergência
/// 
/// 📝 CARACTERÍSTICAS:
/// - Formulário pré-preenchido com dados existentes
/// - Mesma estrutura do diálogo de adição
/// - Funcionalidade de atualização
/// 
/// 🔧 DEBUG: Monitore preenchimento inicial e atualizações
class _EditEmergencyContactDialog extends StatefulWidget {
  /// 👤 Contato a ser editado
  final EmergencyContact contact;

  const _EditEmergencyContactDialog({required this.contact});

  @override
  State<_EditEmergencyContactDialog> createState() => _EditEmergencyContactDialogState();
}

/// 🎯 Estado do diálogo de edição com dados pré-preenchidos
class _EditEmergencyContactDialogState extends State<_EditEmergencyContactDialog> {
  /// 📝 Controllers para os campos do formulário
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _relationshipController;
  
  /// ⭐ Estado do checkbox de contato principal
  late bool _isPrimary;
  
  /// 🔄 Estado de loading durante atualização
  bool _isLoading = false;

  /// 🚀 Inicializa controllers com dados do contato existente
  @override
  void initState() {
    super.initState();
    print('🚀 [DEBUG] Inicializando diálogo de edição para: ${widget.contact.name}'); // Debug log
    
    _nameController = TextEditingController(text: widget.contact.name);
    _phoneController = TextEditingController(text: widget.contact.phone);
    _relationshipController = TextEditingController(text: widget.contact.relationship);
    _isPrimary = widget.contact.isPrimary;
    
    print('✅ [DEBUG] Campos pré-preenchidos com dados existentes'); // Debug log
  }

  /// 🧹 Limpa recursos do diálogo
  @override
  void dispose() {
    print('🧹 [DEBUG] Limpando recursos do diálogo de edição'); // Debug log
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  /// 💾 Atualiza contato de emergência existente
  /// 
  /// 🔄 PROCESSO:
  /// 1. Valida campos obrigatórios
  /// 2. Ativa estado de loading
  /// 3. Chama serviço para atualizar
  /// 4. Exibe feedback e fecha diálogo
  /// 
  /// 💾 DEBUG: Monitore validação, atualização e tratamento de erros
  Future<void> _updateContact() async {
    print('💾 [DEBUG] Atualizando contato: ${widget.contact.name}'); // Debug log
    
    // ✅ Valida campos obrigatórios
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _relationshipController.text.trim().isEmpty) {
      print('❌ [DEBUG] Campos obrigatórios não preenchidos'); // Debug log
      return;
    }

    setState(() {
      _isLoading = true;
    });
    print('🔄 [DEBUG] Estado de loading ativado'); // Debug log

    try {
      final success = await EmergencyService.updateEmergencyContact(
        contactId: widget.contact.id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        relationship: _relationshipController.text.trim(),
        isPrimary: _isPrimary,
      );
      print('💾 [DEBUG] Resultado da atualização: $success'); // Debug log

      if (success && mounted) {
        print('✅ [DEBUG] Contato atualizado com sucesso'); // Debug log
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Contato atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ [DEBUG] Erro ao atualizar contato: $e'); // Debug log
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao atualizar contato: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('🔄 [DEBUG] Estado de loading desativado'); // Debug log
      }
    }
  }

  /// 🎨 Constrói interface do diálogo de edição
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo diálogo de editar contato: ${widget.contact.name}'); // Debug log
    
    return AlertDialog(
      title: const Text('✏️ Editar Contato de Emergência'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 👤 Campo nome
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '👤 Nome',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              print('👤 [DEBUG] Nome alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // 📞 Campo telefone
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: '📞 Telefone',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (value) {
              print('📞 [DEBUG] Telefone alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // 👥 Campo relacionamento
          TextField(
            controller: _relationshipController,
            decoration: const InputDecoration(
              labelText: '👥 Parentesco/Relação',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              print('👥 [DEBUG] Relacionamento alterado: $value'); // Debug log
            },
          ),

          const SizedBox(height: 16),

          // ⭐ Checkbox contato principal
          CheckboxListTile(
            title: const Text('⭐ Contato principal'),
            subtitle: const Text('Será o primeiro a ser notificado'),
            value: _isPrimary,
            onChanged: (value) {
              setState(() {
                _isPrimary = value ?? false;
              });
              print('⭐ [DEBUG] Contato principal alterado: $_isPrimary'); // Debug log
            },
          ),
        ],
      ),
      actions: [
        // ❌ Botão cancelar
        TextButton(
          onPressed: () {
            print('❌ [DEBUG] Cancelando edição de contato'); // Debug log
            Navigator.pop(context);
          },
          child: const Text('❌ Cancelar'),
        ),
        // 💾 Botão salvar
        ElevatedButton(
          onPressed: _isLoading ? null : _updateContact,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('💾 Salvar'),
        ),
      ],
    );
  }
}