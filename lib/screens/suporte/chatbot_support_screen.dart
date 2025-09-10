import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/assistente_voz_service.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🤖 TELA DE SUPORTE COM CHATBOT
/// Classe principal do chat inteligente com assistente virtual
/// ✅ Funciona com chat de texto, modo voz e respostas inteligentes
class ChatbotSupportScreen extends StatefulWidget {
  @override
  _ChatbotSupportScreenState createState() => _ChatbotSupportScreenState();
}

/// 🔧 ESTADO DA TELA DE CHATBOT
/// Gerencia conversas, modo voz e interações do usuário
/// ⚠️ Importante: Controla dispose de resources e animações
class _ChatbotSupportScreenState extends State<ChatbotSupportScreen> {
  /// 📝 Controlador do campo de mensagem
  final TextEditingController _messageController = TextEditingController();
  /// 📜 Controlador do scroll da conversa
  final ScrollController _scrollController = ScrollController();
  /// 🎤 Serviço de assistente de voz
  final AssistenteVozService _voiceService = AssistenteVozService();
  
  /// 💬 Lista de mensagens do chat
  List<ChatMessage> _messages = [];
  /// ⏳ Estado de digitação do bot
  bool _isTyping = false;
  /// 🎤 Estado do modo voz (ativo/inativo)
  bool _voiceMode = false;

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🔵 Cor azul principal do tema
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Cor laranja de destaque
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;

  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Configura chat inicial e inicializa serviço de voz
  /// ✅ Executa automaticamente ao abrir a tela
  @override
  void initState() {
    super.initState();
    _initializeChat();
    _voiceService.inicializar();
  }

  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera controladores e recursos
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 🤖 INICIALIZAÇÃO DO CHAT
  /// Configura mensagem de boas-vindas e sugestões iniciais
  /// ✅ Cria experiência acolhedora para o usuário
  void _initializeChat() {
    // 👋 Mensagem de boas-vindas
    _messages.add(
      ChatMessage(
        text: 'Olá! 👋 Sou o assistente virtual do Vello. Como posso ajudar você hoje?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
    
    // 💡 Adicionar sugestões de perguntas frequentes com delay
    Future.delayed(Duration(milliseconds: 500), () {
      _addBotMessage('Aqui estão algumas coisas que posso te ajudar:\n\n'
          '🚗 Problemas com corridas\n'
          '💳 Questões de pagamento\n'
          '📱 Dúvidas sobre o app\n'
          '🛡️ Recursos de segurança\n'
          '📞 Contato com motorista\n\n'
          'Digite sua dúvida ou escolha um dos tópicos acima!');
    });
  }

  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói chat completo com mensagens, input e controles
  /// ✅ Retorna interface de chat responsiva e interativa
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR COM INFORMAÇÕES DO ASSISTENTE
      appBar: AppBar(
        title: Row(
          children: [
            // 🤖 Avatar do assistente
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: velloOrange,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.smart_toy,
                color: VelloTokensPremium.white,
                size: 18,
              ),
            ),
            SizedBox(width: 12),
            // 📝 Informações do assistente
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assistente Vello',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
                Text(
                  'Online agora',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: VelloTokensPremium.white,
        elevation: 2,
        // ⬅️ Botão voltar customizado
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: velloOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.arrow_back,
              color: velloOrange,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        // 🎛️ Ações da app bar
        actions: [
          // 🎤 Botão modo voz
          IconButton(
            icon: Icon(
              _voiceMode ? Icons.mic : Icons.mic_none,
              color: _voiceMode ? velloOrange : velloBlue,
            ),
            onPressed: _toggleVoiceMode,
          ),
          // ⚙️ Botão mais opções
          IconButton(
            icon: Icon(Icons.more_vert, color: velloBlue),
            onPressed: _showOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          // 💬 ÁREA DE MENSAGENS
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                // ⏳ Indicador de digitação do bot
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                // 💬 Mensagem normal
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          // ⌨️ ÁREA DE INPUT
          _buildInputArea(),
        ],
      ),
    );
  }

  /// 💬 CONSTRUÇÃO DO BALÃO DE MENSAGEM
  /// Cria balão individual para cada mensagem (usuário ou bot)
  /// ✅ Retorna widget com design diferenciado por tipo
  /// @param message Dados da mensagem a ser exibida
  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🤖 Avatar do bot (se for mensagem do bot)
          if (!message.isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: velloOrange,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.smart_toy,
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
            SizedBox(width: 8),
          ],
          // 💬 Balão da mensagem
          Flexible(
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message.isUser ? velloBlue : VelloTokensPremium.white,
                borderRadius: BorderRadius.circular(16).copyWith(
                  topLeft: message.isUser ? Radius.circular(16) : Radius.circular(4),
                  topRight: message.isUser ? Radius.circular(4) : Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📝 Texto da mensagem
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14,
                      color: message.isUser ? VelloTokensPremium.white : velloBlue,
                    ),
                  ),
                  SizedBox(height: 4),
                  // 🕐 Timestamp da mensagem
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: message.isUser 
                          ? VelloTokensPremium.white.withOpacity(0.7) 
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 👤 Avatar do usuário (se for mensagem do usuário)
          if (message.isUser) ...[
            SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: velloBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.person,
                color: VelloTokensPremium.white,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// ⏳ CONSTRUÇÃO DO INDICADOR DE DIGITAÇÃO
  /// Cria animação de pontos indicando que o bot está digitando
  /// ✅ Retorna widget animado com 3 pontos pulsantes
  Widget _buildTypingIndicator() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // 🤖 Avatar do bot
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: velloOrange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.smart_toy,
              color: VelloTokensPremium.white,
              size: 16,
            ),
          ),
          SizedBox(width: 8),
          // ⏳ Balão com animação de pontos
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: VelloTokensPremium.white,
              borderRadius: BorderRadius.circular(16).copyWith(
                topLeft: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: VelloTokensPremium.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                SizedBox(width: 4),
                _buildDot(1),
                SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ⚫ CONSTRUÇÃO DE PONTO ANIMADO
  /// Cria ponto individual para animação de digitação
  /// ✅ Retorna widget com animação de opacidade
  /// @param index Índice do ponto (para delay da animação)
  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Opacity(
          opacity: (value + index * 0.3) % 1.0,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      },
    );
  }

  /// ⌨️ CONSTRUÇÃO DA ÁREA DE INPUT
  /// Cria campo de entrada com botões de envio e voz
  /// ✅ Retorna widget responsivo com modos texto/voz
  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // 📝 CAMPO DE TEXTO
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: velloLightGray,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: _voiceMode ? 'Modo voz ativado...' : 'Digite sua mensagem...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabled: !_voiceMode,
                  ),
                  maxLines: null,
                  onSubmitted: (text) => _sendMessage(text),
                ),
              ),
            ),
            SizedBox(width: 12),
            // 🎛️ BOTÕES DE AÇÃO (VOZ OU ENVIO)
            if (_voiceMode) ...[
              // 🎤 BOTÃO DE VOZ (PRESSIONAR E SEGURAR)
              GestureDetector(
                onTapDown: (_) => _startListening(),
                onTapUp: (_) => _stopListening(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _voiceService.speechListening ? Colors.red : velloOrange,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    _voiceService.speechListening ? Icons.mic : Icons.mic_none,
                    color: VelloTokensPremium.white,
                  ),
                ),
              ),
            ] else ...[
              // 📤 BOTÃO DE ENVIO
              GestureDetector(
                onTap: () => _sendMessage(_messageController.text),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: velloBlue,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.send,
                    color: VelloTokensPremium.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 📤 ENVIO DE MENSAGEM
  /// Processa mensagem do usuário e dispara resposta do bot
  /// ✅ Funciona com validação e scroll automático
  /// @param text Texto da mensagem a ser enviada
  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      // ➕ Adicionar mensagem do usuário
      _messages.add(
        ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _messageController.clear();
      _isTyping = true;
    });

    _scrollToBottom();
    _processBotResponse(text);
  }

  /// 🤖 PROCESSAMENTO DA RESPOSTA DO BOT
  /// Simula processamento e gera resposta inteligente
  /// ✅ Funciona com delay realístico
  /// @param userMessage Mensagem do usuário para processar
  void _processBotResponse(String userMessage) {
    // ⏳ Simular processamento com delay
    Future.delayed(Duration(seconds: 2), () {
      final response = _generateBotResponse(userMessage);
      _addBotMessage(response);
    });
  }

  /// 🧠 GERAÇÃO DE RESPOSTA INTELIGENTE
  /// Analisa mensagem e retorna resposta contextual
  /// ✅ Funciona com múltiplos tópicos e fallback
  /// @param userMessage Mensagem do usuário para analisar
  String _generateBotResponse(String userMessage) {
    final message = userMessage.toLowerCase();

    // 🚗 TÓPICO: CORRIDAS/VIAGENS
    if (message.contains('corrida') || message.contains('viagem')) {
      return 'Entendo que você tem uma dúvida sobre corridas! 🚗\n\n'
          'Posso te ajudar com:\n'
          '• Cancelar ou modificar corrida\n'
          '• Problemas com motorista\n'
          '• Rota ou destino incorreto\n'
          '• Tempo de espera\n\n'
          'Me conte mais detalhes sobre o problema que você está enfrentando.';
    }

    // 💳 TÓPICO: PAGAMENTO
    if (message.contains('pagamento') || message.contains('cobrança') || message.contains('dinheiro')) {
      return 'Questões de pagamento são importantes! 💳\n\n'
          'Posso te auxiliar com:\n'
          '• Problemas na cobrança\n'
          '• Métodos de pagamento\n'
          '• Reembolsos\n'
          '• Cupons e promoções\n\n'
          'Você poderia me explicar qual é o problema específico?';
    }

    // 👨‍✈️ TÓPICO: MOTORISTA
    if (message.contains('motorista') || message.contains('contato')) {
      return 'Precisa falar com o motorista? 👨‍🚗\n\n'
          'Você pode:\n'
          '• Ligar diretamente pelo app\n'
          '• Enviar mensagem via chat\n'
          '• Compartilhar localização\n\n'
          'Se for uma emergência, use o botão SOS no app!';
    }

    // 🛡️ TÓPICO: SEGURANÇA
    if (message.contains('segurança') || message.contains('sos') || message.contains('emergência')) {
      return 'Sua segurança é nossa prioridade! 🛡️\n\n'
          'Recursos de segurança disponíveis:\n'
          '• Botão SOS para emergências\n'
          '• Compartilhamento de viagem\n'
          '• Contatos de emergência\n'
          '• Monitoramento em tempo real\n\n'
          'Para configurar, vá em Menu > Segurança no app.';
    }

    // 📱 TÓPICO: PROBLEMAS TÉCNICOS
    if (message.contains('app') || message.contains('aplicativo') || message.contains('problema')) {
      return 'Problemas técnicos podem ser frustrantes! 📱\n\n'
          'Tente estas soluções:\n'
          '• Feche e abra o app novamente\n'
          '• Verifique sua conexão com a internet\n'
          '• Atualize o app na loja\n'
          '• Reinicie seu celular\n\n'
          'Se o problema persistir, posso te conectar com suporte técnico.';
    }

    // 😊 TÓPICO: AGRADECIMENTO
    if (message.contains('obrigado') || message.contains('valeu') || message.contains('thanks')) {
      return 'Fico feliz em ter ajudado! 😊\n\n'
          'Lembre-se: estou sempre aqui quando precisar.\n'
          'Tenha uma ótima viagem! 🚗✨';
    }

    // 🤔 RESPOSTA PADRÃO
    return 'Entendi sua mensagem! 🤔\n\n'
        'Para te ajudar melhor, você poderia me dizer mais especificamente:\n\n'
        '• Qual é o problema que você está enfrentando?\n'
        '• Quando isso aconteceu?\n'
        '• Já tentou alguma solução?\n\n'
        'Quanto mais detalhes, melhor posso te auxiliar! 😊';
  }

  /// 🤖 ADIÇÃO DE MENSAGEM DO BOT
  /// Adiciona resposta do bot à conversa e reproduz áudio se necessário
  /// ✅ Funciona com texto-para-fala no modo voz
  /// @param text Texto da resposta a ser adicionada
  void _addBotMessage(String text) {
    setState(() {
      _isTyping = false;
      _messages.add(
        ChatMessage(
          text: text,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    });

    _scrollToBottom();

    // 🔊 Falar a resposta se modo voz estiver ativo
    if (_voiceMode) {
      _voiceService.falar(text);
    }
  }

  /// 📜 SCROLL AUTOMÁTICO PARA BOTTOM
  /// Move automaticamente para última mensagem
  /// ✅ Funciona com animação suave
  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// 🕐 FORMATAÇÃO DE TIMESTAMP
  /// Converte DateTime para formato HH:MM
  /// ✅ Retorna string formatada consistentemente
  /// @param timestamp Data/hora a ser formatada
  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  /// 🎤 ALTERNÂNCIA DO MODO VOZ
  /// Ativa/desativa modo de voz no chat
  /// ✅ Funciona com feedback sonoro
  void _toggleVoiceMode() {
    setState(() {
      _voiceMode = !_voiceMode;
    });

    if (_voiceMode) {
      _voiceService.falar('Modo voz ativado. Pressione e segure o botão do microfone para falar.');
    }
  }

  /// 🎤 INÍCIO DA ESCUTA DE VOZ
  /// Inicia captura de áudio para reconhecimento
  /// ✅ Funciona com AssistenteVozService
  void _startListening() async {
    await _voiceService.iniciarEscuta();
  }

  /// 🛑 PARADA DA ESCUTA DE VOZ
  /// Para captura e processa texto reconhecido
  /// ✅ Envia mensagem automaticamente se texto foi reconhecido
  void _stopListening() async {
    await _voiceService.pararEscuta();
    
    // 📤 Se algo foi reconhecido, enviar como mensagem
    if (_voiceService.lastWords.isNotEmpty) {
      _sendMessage(_voiceService.lastWords);
    }
  }

  /// ⚙️ EXIBIÇÃO DO MENU DE OPÇÕES
  /// Mostra bottom sheet com opções adicionais do chat
  /// ✅ Funciona com múltiplas funcionalidades
  void _showOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 📜 HISTÓRICO DE CONVERSAS
            ListTile(
              leading: Icon(Icons.history, color: velloBlue),
              title: Text('Histórico de Conversas'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implementar histórico
              },
            ),
            // ⭐ AVALIAR ATENDIMENTO
            ListTile(
              leading: Icon(Icons.feedback, color: velloBlue),
              title: Text('Avaliar Atendimento'),
              onTap: () {
                Navigator.pop(context);
                _showRatingDialog();
              },
            ),
            // 👨‍💼 FALAR COM HUMANO
            ListTile(
              leading: Icon(Icons.person, color: velloBlue),
              title: Text('Falar com Humano'),
              onTap: () {
                Navigator.pop(context);
                _connectToHuman();
              },
            ),
            // 🗑️ LIMPAR CONVERSA
            ListTile(
              leading: Icon(Icons.clear, color: Colors.red),
              title: Text('Limpar Conversa'),
              onTap: () {
                Navigator.pop(context);
                _clearChat();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ⭐ EXIBIÇÃO DO DIÁLOGO DE AVALIAÇÃO
  /// Modal para o usuário avaliar o atendimento
  /// ✅ Funciona com 5 estrelas clicáveis
  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Avalie nosso atendimento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Como foi sua experiência com o assistente?'),
            SizedBox(height: 16),
            // ⭐ ROW COM 5 ESTRELAS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _submitRating(index + 1);
                  },
                  icon: Icon(
                    Icons.star,
                    color: velloOrange,
                    size: 32,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// 📊 ENVIO DE AVALIAÇÃO
  /// Processa avaliação do usuário
  /// ✅ Responde com agradecimento
  /// @param rating Nota de 1 a 5 estrelas
  void _submitRating(int rating) {
    _addBotMessage('Obrigado pela sua avaliação! ⭐\n\nSua opinião é muito importante para melhorarmos nosso atendimento. 😊');
  }

  /// 👨‍💼 CONEXÃO COM ATENDENTE HUMANO
  /// Simula transferência para atendente real
  /// ✅ Informa tempo de espera estimado
  void _connectToHuman() {
    _addBotMessage('Conectando você com um atendente humano... 👨‍💼\n\n'
        'Aguarde um momento que em breve alguém da nossa equipe entrará em contato.\n\n'
        'Tempo estimado de espera: 2-5 minutos');
  }

  /// 🗑️ LIMPEZA DA CONVERSA
  /// Remove todas as mensagens e reinicia chat
  /// ✅ Volta ao estado inicial com boas-vindas
  void _clearChat() {
    setState(() {
      _messages.clear();
      _initializeChat();
    });
  }
}

/// 💬 CLASSE DE MENSAGEM DO CHAT
/// Modelo de dados para cada mensagem da conversa
/// ✅ Armazena texto, tipo de usuário e timestamp
class ChatMessage {
  /// 📝 Texto da mensagem
  final String text;
  /// 👤 Se é mensagem do usuário (true) ou bot (false)
  final bool isUser;
  /// 🕐 Timestamp da mensagem
  final DateTime timestamp;

  /// 🔧 CONSTRUTOR DA MENSAGEM
  /// @param text Conteúdo da mensagem
  /// @param isUser Tipo de remetente
  /// @param timestamp Horário da mensagem
  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}