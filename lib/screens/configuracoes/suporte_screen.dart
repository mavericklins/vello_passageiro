import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/vello_tokens_premium.dart';

/// Tela de suporte ao cliente do aplicativo Vello Mobilidade
/// Permite aos usuários entrarem em contato via e-mail ou WhatsApp
/// Inclui formulário de contato completo com validação
class SuporteScreen extends StatefulWidget {
  const SuporteScreen({super.key});

  @override
  State<SuporteScreen> createState() => _SuporteScreenState();
}

/// Estado da tela de suporte com formulário de contato e validação
class _SuporteScreenState extends State<SuporteScreen> {
  /// Chave global para validação do formulário de contato
  final _formKey = GlobalKey<FormState>();
  
  /// Controller para o campo de nome do usuário
  final TextEditingController _nameController = TextEditingController();
  
  /// Controller para o campo de e-mail do usuário
  final TextEditingController _emailController = TextEditingController();
  
  /// Controller para o campo de assunto da mensagem
  final TextEditingController _subjectController = TextEditingController();
  
  /// Controller para o campo de mensagem principal
  final TextEditingController _messageController = TextEditingController();

  /// Cores da identidade visual Vello definidas como constantes
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// Envia e-mail de contato utilizando o cliente de e-mail do dispositivo
  /// Valida o formulário antes de enviar e constrói a URI mailto
  void _sendEmail() async {
    // Valida todos os campos do formulário
    if (_formKey.currentState!.validate()) {
      // Constrói a URI mailto com os dados do formulário
      final Uri emailLaunchUri = Uri(
        scheme: 'mailto',
        path: 'contato@vellomobilidade.com.br',
        query: encodeQueryParameters(<String, String>{
          'subject': _subjectController.text,
          'body': 'Nome: ${_nameController.text}\nEmail: ${_emailController.text}\n\n${_messageController.text}',
        }),
      );

      // Tenta abrir o cliente de e-mail
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        // Exibe mensagem de erro se não conseguir abrir o e-mail
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Não foi possível abrir o aplicativo de e-mail.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  /// Codifica parâmetros de query para URL de forma segura
  /// [params] - Mapa com os parâmetros a serem codificados
  /// Retorna string codificada ou null se vazio
  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  /// Abre o WhatsApp com número de contato predefinido
  /// Utiliza scheme específico do WhatsApp para abrir diretamente
  void _launchWhatsApp() async {
    final Uri whatsappLaunchUri = Uri.parse('whatsapp://send?phone=+5514960000471');
    
    // Tenta abrir o WhatsApp
    if (await canLaunchUrl(whatsappLaunchUri)) {
      await launchUrl(whatsappLaunchUri);
    } else {
      // Exibe mensagem de erro se não conseguir abrir o WhatsApp
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível abrir o WhatsApp.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  /// Constrói a interface da tela de suporte
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // Barra de aplicativo com título centralizado
      appBar: AppBar(
        title: const Text(
          'Suporte',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: velloBlue,
        foregroundColor: VelloTokensPremium.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabeçalho com ícone e mensagem de boas-vindas
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Container do ícone de suporte
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: velloOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.support_agent,
                      size: 32,
                      color: velloOrange,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Título principal da seção
                  const Text(
                    'Como podemos ajudar?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Subtítulo explicativo
                  Text(
                    'Nossa equipe está pronta para atendê-lo',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Formulário de contato por e-mail
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho da seção de e-mail
                  Row(
                    children: [
                      Icon(
                        Icons.email_outlined,
                        color: velloOrange,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Envie-nos um e-mail',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: velloBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Formulário com validação
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Campo de nome
                        _buildTextField(
                          controller: _nameController,
                          labelText: 'Seu Nome',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, digite seu nome';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16.0),
                        // Campo de e-mail
                        _buildTextField(
                          controller: _emailController,
                          labelText: 'Seu E-mail',
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, digite seu e-mail';
                            }
                            if (!value.contains('@')) {
                              return 'Por favor, digite um e-mail válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16.0),
                        // Campo de assunto
                        _buildTextField(
                          controller: _subjectController,
                          labelText: 'Assunto',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, digite o assunto';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16.0),
                        // Campo de mensagem (multilinhas)
                        _buildTextField(
                          controller: _messageController,
                          labelText: 'Descreva o motivo do contato',
                          maxLines: 5,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, digite sua mensagem';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24.0),
                        // Botão para enviar e-mail
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _sendEmail,
                            icon: const Icon(Icons.send, size: 20),
                            label: const Text('Enviar E-mail'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: velloOrange,
                              foregroundColor: VelloTokensPremium.white,
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Seção de contato via WhatsApp
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: velloCardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: VelloTokensPremium.black.withOpacity(0.04),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Cabeçalho da seção WhatsApp
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.chat,
                          color: Colors.green,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Atendimento via WhatsApp',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: velloBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Texto explicativo do WhatsApp
                  Text(
                    'Fale conosco diretamente pelo WhatsApp para um atendimento mais rápido',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  // Botão para abrir WhatsApp
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _launchWhatsApp,
                      icon: const Icon(Icons.chat, size: 20),
                      label: const Text('Falar no WhatsApp'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: VelloTokensPremium.white,
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Constrói um campo de texto customizado com validação
  /// [controller] - Controller para controlar o texto
  /// [labelText] - Texto do rótulo do campo
  /// [keyboardType] - Tipo de teclado a ser exibido
  /// [maxLines] - Número máximo de linhas (padrão: 1)
  /// [validator] - Função de validação do campo
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType? keyboardType,
    int maxLines = 1,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        // Borda padrão do campo
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        // Borda quando o campo está focado
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: velloOrange, width: 2),
        ),
        // Borda quando o campo está habilitado
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: validator,
    );
  }
}