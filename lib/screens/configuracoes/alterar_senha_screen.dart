import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🔐 Tela de Alteração de Senha do Aplicativo Vello Mobilidade
/// 
/// Esta tela permite que o usuário altere sua senha de acesso usando Firebase Authentication
/// ✅ FUNCIONALIDADES:
/// - Validação da senha atual
/// - Definição de nova senha com confirmação 
/// - Integração com Firebase Auth para reautenticação
/// - Feedback visual com SnackBars
/// 
/// 🚨 DEBUG: Use esta tela para testar alterações de senha
/// 📱 CONSOLE: Procure por mensagens de "FirebaseAuthException" para debug
class AlterarSenhaScreen extends StatefulWidget {
  const AlterarSenhaScreen({super.key});

  @override
  State<AlterarSenhaScreen> createState() => _AlterarSenhaScreenState();
}

/// 🎯 Estado da tela de alteração de senha com controle de formulário
/// 
/// 📋 RESPONSABILIDADES:
/// - Gerenciar controllers dos campos de texto
/// - Validar dados inseridos pelo usuário
/// - Executar processo de alteração de senha via Firebase
/// - Exibir feedback para o usuário
/// 
/// 🐛 DEBUG TIP: Monitore o console para erros de autenticação Firebase
class _AlterarSenhaScreenState extends State<AlterarSenhaScreen> {
  /// 🔑 Chave global para validação do formulário de alteração de senha
  final _formKey = GlobalKey<FormState>();
  
  /// 📝 Controller para o campo de senha antiga - monitore no debug
  final TextEditingController _oldPasswordController = TextEditingController();
  
  /// 🆕 Controller para o campo de nova senha
  final TextEditingController _newPasswordController = TextEditingController();
  
  /// ✅ Controller para confirmação da nova senha
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  /// 🎨 Cores da identidade visual Vello definidas como constantes estáticas
  /// 🔵 Azul principal da marca
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Laranja secundário da marca  
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  /// ⚪ Branco para cards
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// 🔄 Método principal para alteração de senha
  /// 
  /// 📌 FLUXO DE EXECUÇÃO:
  /// 1. 🔍 Valida formulário
  /// 2. 👤 Obtém usuário atual do Firebase
  /// 3. 🔐 Reautentica com senha antiga
  /// 4. 🆕 Atualiza para nova senha
  /// 5. 💬 Exibe feedback ao usuário
  /// 
  /// 🚨 DEBUG: Monitore logs do Firebase para erros de autenticação
  /// 📱 CONSOLE: Procure por "FirebaseAuthException" ou "wrong-password"
  void _changePassword() async {
    print('🔄 [DEBUG] Iniciando processo de alteração de senha...'); // Debug log
    
    if (_formKey.currentState!.validate()) {
      print('✅ [DEBUG] Formulário válido, prosseguindo...'); // Debug log
      
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        print('👤 [DEBUG] Usuário autenticado encontrado: ${user.email}'); // Debug log
        
        try {
          print('🔐 [DEBUG] Tentando reautenticar usuário...'); // Debug log
          
          // 🔒 Reautenticar o usuário com a senha antiga
          AuthCredential credential = EmailAuthProvider.credential(
            email: user.email!,
            password: _oldPasswordController.text,
          );
          await user.reauthenticateWithCredential(credential);
          
          print('✅ [DEBUG] Reautenticação bem-sucedida!'); // Debug log

          // 🆕 Atualizar a senha
          await user.updatePassword(_newPasswordController.text);
          
          print('🎉 [DEBUG] Senha alterada com sucesso!'); // Debug log

          // 💚 Exibir mensagem de sucesso
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("✅ Senha alterada com sucesso!"),
              backgroundColor: velloOrange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          
          // 🧹 Limpar campos após sucesso
          _oldPasswordController.clear();
          _newPasswordController.clear();
          _confirmNewPasswordController.clear();
          
        } on FirebaseAuthException catch (e) {
          print('❌ [DEBUG] Erro Firebase: ${e.code} - ${e.message}'); // Debug log
          
          String message;
          if (e.code == 'wrong-password') {
            message = '🚫 Senha antiga incorreta.';
            print('🔍 [DEBUG] Senha antiga está incorreta'); // Debug log
          } else if (e.code == 'requires-recent-login') {
            message = '⏰ Esta operação requer autenticação recente. Faça login novamente.';
            print('🔍 [DEBUG] Login recente necessário'); // Debug log
          } else {
            message = '❌ Erro ao alterar a senha: ${e.message}';
            print('🔍 [DEBUG] Erro genérico Firebase: ${e.message}'); // Debug log
          }
          
          // 🔴 Exibir mensagem de erro
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        } catch (e) {
          print('💥 [DEBUG] Erro inesperado: $e'); // Debug log
          
          // 🔴 Erro inesperado
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('💥 Ocorreu um erro inesperado: $e'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } else {
        print('❌ [DEBUG] Nenhum usuário logado encontrado'); // Debug log
        
        // 👻 Usuário não encontrado
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('👻 Nenhum usuário logado.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } else {
      print('❌ [DEBUG] Formulário inválido'); // Debug log
    }
  }

  /// 🎨 Constrói a interface da tela de alteração de senha
  /// 
  /// 📱 ESTRUTURA DA UI:
  /// - AppBar personalizada com título
  /// - Card principal com formulário
  /// - Campos de senha com validação
  /// - Botão de confirmação
  /// 
  /// 🎯 DEBUG: Use esta build para verificar a renderização da UI
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo interface da tela de alteração de senha'); // Debug log
    
    return Scaffold(
      backgroundColor: velloLightGray,
      // 📱 Barra de aplicativo personalizada
      appBar: AppBar(
        title: const Text(
          '🔐 Alterar Senha',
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
        child: Form(
          key: _formKey,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: velloCardBackground,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 🔒 Título da seção de segurança
                  const Text(
                    '🛡️ Mantenha sua conta segura',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: velloBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24.0),
                  
                  // 📝 Campo de senha antiga
                  _buildPasswordField(
                    controller: _oldPasswordController,
                    labelText: '🔑 Senha Antiga',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        print('❌ [DEBUG] Campo senha antiga vazio'); // Debug log
                        return '❌ Por favor, digite sua senha antiga';
                      }
                      print('✅ [DEBUG] Campo senha antiga preenchido'); // Debug log
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  
                  // 🆕 Campo de nova senha
                  _buildPasswordField(
                    controller: _newPasswordController,
                    labelText: '🆕 Nova Senha',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        print('❌ [DEBUG] Campo nova senha vazio'); // Debug log
                        return '❌ Por favor, digite sua nova senha';
                      }
                      if (value.length < 6) {
                        print('⚠️ [DEBUG] Nova senha muito curta: ${value.length} caracteres'); // Debug log
                        return '⚠️ A senha deve ter pelo menos 6 caracteres';
                      }
                      print('✅ [DEBUG] Nova senha válida: ${value.length} caracteres'); // Debug log
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  
                  // ✅ Campo de confirmação da nova senha
                  _buildPasswordField(
                    controller: _confirmNewPasswordController,
                    labelText: '✅ Confirmar Nova Senha',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        print('❌ [DEBUG] Campo confirmação vazio'); // Debug log
                        return '❌ Por favor, confirme sua nova senha';
                      }
                      if (value != _newPasswordController.text) {
                        print('⚠️ [DEBUG] Senhas não coincidem'); // Debug log
                        return '⚠️ As senhas não coincidem';
                      }
                      print('✅ [DEBUG] Confirmação de senha válida'); // Debug log
                      return null;
                    },
                  ),
                  const SizedBox(height: 24.0),
                  
                  // 🚀 Botão de confirmação da alteração
                  ElevatedButton(
                    onPressed: () {
                      print('🚀 [DEBUG] Botão alterar senha pressionado'); // Debug log
                      _changePassword();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: velloOrange,
                      foregroundColor: VelloTokensPremium.white,
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('🔄 Alterar Senha'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🛠️ Constrói um campo de senha customizado com validação
  /// 
  /// 📋 PARÂMETROS:
  /// - [controller]: Controller para controlar o texto do campo
  /// - [labelText]: Texto do rótulo do campo
  /// - [validator]: Função de validação personalizada
  /// 
  /// 🎨 CARACTERÍSTICAS:
  /// - Texto obscurecido para senhas
  /// - Bordas customizadas com cores da marca
  /// - Validação em tempo real
  /// 
  /// 🐛 DEBUG: Use para verificar se os campos estão sendo criados corretamente
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String labelText,
    required String? Function(String?) validator,
  }) {
    print('🛠️ [DEBUG] Construindo campo de senha: $labelText'); // Debug log
    
    return TextFormField(
      controller: controller,
      obscureText: true, // 🔒 Texto obscurecido para segurança
      decoration: InputDecoration(
        labelText: labelText,
        // 🎨 Borda padrão
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        // 🟠 Borda quando focado (cor laranja da marca)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: velloOrange, width: 2),
        ),
        // 🔘 Borda quando habilitado
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: validator,
      // 🔍 Debug callback para monitorar mudanças no campo
      onChanged: (value) {
        print('📝 [DEBUG] Campo $labelText alterado: ${value.length} caracteres'); // Debug log
      },
    );
  }
}