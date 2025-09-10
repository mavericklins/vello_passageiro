import 'dart:io';
import 'package:dart_openai/dart_openai.dart';

class AIAssistantService {
  static bool _initialized = false;

  /// Initialize the OpenAI service with API key
  static void initialize() {
    if (!_initialized) {
      final apiKey = Platform.environment['OPENAI_API_KEY'];
      if (apiKey != null && apiKey.isNotEmpty) {
        OpenAI.apiKey = apiKey;
        _initialized = true;
      } else {
        throw Exception('OPENAI_API_KEY não encontrada nas variáveis de ambiente');
      }
    }
  }

  /// Send a message to the AI assistant and get a response
  static Future<String> sendMessage(String message, {List<Map<String, String>>? conversationHistory}) async {
    if (!_initialized) {
      initialize();
    }

    try {
      // Build conversation messages
      List<OpenAIChatCompletionChoiceMessageModel> messages = [];
      
      // Add system message for context
      messages.add(OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(
            "Você é um assistente inteligente para o aplicativo Vello, um app de transporte por aplicativo premium. "
            "Ajude os usuários com questões sobre viagens, pagamentos, segurança, configurações do app e dúvidas gerais. "
            "Seja prestativo, educado e forneça respostas claras e úteis em português."
          )
        ],
        role: OpenAIChatMessageRole.system,
      ));

      // Add conversation history if available
      if (conversationHistory != null) {
        for (var historyMessage in conversationHistory) {
          final role = historyMessage['role'] == 'user' 
              ? OpenAIChatMessageRole.user 
              : OpenAIChatMessageRole.assistant;
          
          messages.add(OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(
                historyMessage['content'] ?? ''
              )
            ],
            role: role,
          ));
        }
      }

      // Add current user message
      messages.add(OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(message)
        ],
        role: OpenAIChatMessageRole.user,
      ));

      // Create chat completion
      OpenAIChatCompletionModel chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: messages,
        maxTokens: 500,
        temperature: 0.7,
      );

      return chatCompletion.choices.first.message.content?.first.text ?? 
             'Desculpe, não consegui processar sua mensagem. Tente novamente.';
    } catch (e) {
      print('Erro no AI Assistant: $e');
      return 'Desculpe, ocorreu um erro ao processar sua mensagem. Verifique sua conexão e tente novamente.';
    }
  }

  /// Get a streaming response for real-time chat
  static Stream<String> sendMessageStream(String message, {List<Map<String, String>>? conversationHistory}) async* {
    if (!_initialized) {
      initialize();
    }

    try {
      // Build conversation messages (same as above)
      List<OpenAIChatCompletionChoiceMessageModel> messages = [];
      
      messages.add(OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(
            "Você é um assistente inteligente para o aplicativo Vello, um app de transporte por aplicativo premium. "
            "Ajude os usuários com questões sobre viagens, pagamentos, segurança, configurações do app e dúvidas gerais. "
            "Seja prestativo, educado e forneça respostas claras e úteis em português."
          )
        ],
        role: OpenAIChatMessageRole.system,
      ));

      if (conversationHistory != null) {
        for (var historyMessage in conversationHistory) {
          final role = historyMessage['role'] == 'user' 
              ? OpenAIChatMessageRole.user 
              : OpenAIChatMessageRole.assistant;
          
          messages.add(OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(
                historyMessage['content'] ?? ''
              )
            ],
            role: role,
          ));
        }
      }

      messages.add(OpenAIChatCompletionChoiceMessageModel(
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(message)
        ],
        role: OpenAIChatMessageRole.user,
      ));

      // Create streaming chat completion
      Stream<OpenAIStreamChatCompletionModel> chatStream = OpenAI.instance.chat.createStream(
        model: "gpt-3.5-turbo",
        messages: messages,
        maxTokens: 500,
        temperature: 0.7,
      );

      await for (var streamResponse in chatStream) {
        final content = streamResponse.choices.first.delta.content?.first?.text;
        if (content != null && content.isNotEmpty) {
          yield content;
        }
      }
    } catch (e) {
      print('Erro no AI Assistant Stream: $e');
      yield 'Desculpe, ocorreu um erro ao processar sua mensagem. Verifique sua conexão e tente novamente.';
    }
  }
}