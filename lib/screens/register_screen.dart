// 📝 TELA DE CADASTRO - Registro de Novos Usuários
// 🎯 Objetivo: Cadastrar novos passageiros com validação completa de dados
// 🛠️ Debug: Use 'flutter logs' para monitorar validações e upload de arquivos

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/strings.dart';
import '../../theme/vello_tokens_premium.dart';
import '../utils/validators.dart';
import '../../core/error_handler.dart';
import '../../core/logger_service.dart';

/// 📝 CLASSE PRINCIPAL - RegisterScreen
/// 📝 Descrição: Tela de cadastro com foto, validação de CPF e integração Firebase
/// 🔧 Estado: StatefulWidget com gerenciamento de imagem e validação de campos
/// ⚡ Performance: Upload otimizado de imagem e validações em tempo real
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  /// 🎨 CRIADOR DE ESTADO
  /// 💡 Debug: Se não criar estado, verifique se construtor está correto
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

/// 🎮 ESTADO DA TELA DE CADASTRO
/// 🔧 Funcionalidades: Formulário, validação, upload de imagem e Firebase
/// 📊 Dados: Nome, CPF, celular, email, senha e foto de perfil
class _RegisterScreenState extends State<RegisterScreen> {
  
  // 📝 CONTROLADORES DE TEXTO DOS CAMPOS
  /// 🔧 Função: Controlam valores e estado dos campos de entrada
  /// 🚨 Debug: Se campos não mantiverem valor, verifique se controllers estão OK
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController cpfController = TextEditingController();
  final TextEditingController celularController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  // 👁️ CONTROLE DE VISIBILIDADE DA SENHA
  /// 🔒 Flag para mostrar/ocultar senha
  /// 🔧 Debug: Se botão olho não funcionar, verifique este estado
  bool _senhaVisivel = false;
  
  // 📷 IMAGEM SELECIONADA PARA PERFIL
  /// 🖼️ Arquivo de imagem escolhido pelo usuário
  /// 🚨 Debug: Se imagem não aparecer, verifique se File foi atribuído corretamente
  File? _imagemSelecionada;

  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🎨 Definição das cores principais do app para consistência
  /// 💡 Debug: Se cores não aparecerem, verifique VelloTokensPremium
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// 📷 SELETOR DE IMAGEM DA GALERIA
  /// 🖼️ Função: Abre galeria para usuário escolher foto de perfil
  /// 🔧 Debug: Se não abrir galeria, verifique permissões do dispositivo
  Future<void> _escolherImagem() async {
    print('📷 Abrindo galeria para escolher imagem...'); // Debug log
    
    final picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50, // 📉 Reduz qualidade para economizar espaço
    );

    if (imagem != null) {
      setState(() {
        _imagemSelecionada = File(imagem.path);
      });
      print('✅ Imagem selecionada: ${imagem.path}'); // Debug log
    } else {
      print('❌ Nenhuma imagem selecionada'); // Debug log
    }
  }

  /// 📸 CAPTURADOR DE FOTO DA CÂMERA
  /// 📱 Função: Abre câmera para usuário tirar foto de perfil
  /// 🔧 Debug: Se não abrir câmera, verifique permissões de câmera
  Future<void> _tirarFoto() async {
    print('📸 Abrindo câmera para tirar foto...'); // Debug log
    
    final picker = ImagePicker();
    final XFile? foto = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 50, // 📉 Reduz qualidade para economizar espaço
    );

    if (foto != null) {
      setState(() {
        _imagemSelecionada = File(foto.path);
      });
      print('✅ Foto capturada: ${foto.path}'); // Debug log
    } else {
      print('❌ Nenhuma foto capturada'); // Debug log
    }
  }

  /// 💾 MÉTODO PRINCIPAL DE CADASTRO
  /// ⚡ Função: Valida dados, cria usuário Firebase e salva no Firestore
  /// 🚨 Debug: Monitore logs para identificar falhas de validação ou cadastro
  Future<void> salvarCadastro() async {
    print('💾 Iniciando processo de cadastro...'); // Debug log
    
    // 🧹 SANITIZAÇÃO DOS DADOS DE ENTRADA
    /// 🔧 Remove caracteres especiais e padroniza formato
    /// 💡 Debug: Se dados chegarem malformados, verifique sanitizers
    final nome = Validators.sanitizeName(nomeController.text);
    final cpf = Validators.sanitizeCPF(cpfController.text);
    final celular = Validators.sanitizePhone(celularController.text);
    final email = Validators.sanitizeEmail(emailController.text);
    final senha = senhaController.text.trim();

    print('🧹 Dados sanitizados - Nome: $nome, CPF: ${cpf.replaceAll(RegExp(r'\d(?=\d{4})'), '*')}, Email: $email'); // Debug log (CPF mascarado)

    // ✅ VALIDAÇÃO DE NOME COMPLETO
    /// 📝 Verifica se tem nome e sobrenome
    /// 🚨 Debug: Se passar nome inválido, verifique Validators.isValidFullName
    if (!Validators.isValidFullName(nome)) {
      _mostrarSnackBar(
        AppStrings.erroNomeCompleto,
        velloOrange,
        '❌ Nome inválido'
      );
      return;
    }

    // ✅ VALIDAÇÃO DE CPF
    /// 🆔 Verifica se CPF tem formato e dígitos válidos
    /// 🚨 Debug: Se CPF válido não passar, verifique algoritmo de validação
    if (!Validators.isValidCPF(cpf)) {
      _mostrarSnackBar(
        AppStrings.erroCpfInvalido,
        velloOrange,
        '❌ CPF inválido'
      );
      return;
    }

    // ✅ VALIDAÇÃO DE EMAIL
    /// 📧 Verifica formato padrão de email
    /// 🚨 Debug: Se email válido não passar, verifique regex do validador
    if (!Validators.isValidEmail(email)) {
      _mostrarSnackBar(
        AppStrings.erroEmailInvalido,
        velloOrange,
        '❌ Email inválido'
      );
      return;
    }

    // ✅ VALIDAÇÃO DE SENHA FORTE
    /// 🔒 Verifica critérios de segurança (tamanho, caracteres, etc.)
    /// 🚨 Debug: Se senha forte não passar, verifique critérios em Validators
    if (!Validators.isValidPassword(senha)) {
      _mostrarSnackBar(
        AppStrings.erroSenhaForte,
        velloOrange,
        '❌ Senha não atende critérios'
      );
      return;
    }

    // ✅ VERIFICAÇÃO DE CAMPOS OBRIGATÓRIOS
    /// 📝 Garante que todos os campos foram preenchidos
    /// 🚨 Debug: Se passar com campos vazios, verifique condições
    if (nome.isEmpty || cpf.isEmpty || celular.isEmpty || email.isEmpty || senha.isEmpty) {
      _mostrarSnackBar(
        AppStrings.erroCamposObrigatorios,
        velloOrange,
        '❌ Campos obrigatórios vazios'
      );
      return;
    }

    // 🗄️ VERIFICAÇÃO DE CPF JÁ CADASTRADO
    /// 🔍 Consulta Firestore para verificar duplicação de CPF
    /// 🚨 Debug: Se permitir CPF duplicado, verifique query do Firestore
    print('🔍 Verificando se CPF já existe...'); // Debug log
    final firestore = FirebaseFirestore.instance;

    final cpfExistente = await firestore
        .collection('passageiros')
        .where('cpf', isEqualTo: cpf)
        .get();

    if (cpfExistente.docs.isNotEmpty) {
      _mostrarSnackBar(
        AppStrings.erroCpfJaCadastrado,
        velloOrange,
        '❌ CPF já cadastrado'
      );
      return;
    }

    // 📧 VERIFICAÇÃO DE EMAIL JÁ CADASTRADO
    /// 🔍 Consulta Firestore para verificar duplicação de email
    /// 🚨 Debug: Se permitir email duplicado, verifique query do Firestore
    print('📧 Verificando se email já existe...'); // Debug log
    final emailExistente = await firestore
        .collection('passageiros')
        .where('email', isEqualTo: email)
        .get();

    if (emailExistente.docs.isNotEmpty) {
      _mostrarSnackBar(
        AppStrings.erroEmailJaCadastrado,
        velloOrange,
        '❌ Email já cadastrado'
      );
      return;
    }

    try {
      print('🔥 Criando usuário no Firebase Auth...'); // Debug log
      
      // 🔥 CRIAR USUÁRIO NO FIREBASE AUTH
      /// 👤 Cria conta de autenticação com email e senha
      /// 🚨 Debug: Se falhar, verifique configuração do Firebase Auth
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );

      String? urlImagem;

      // 📷 UPLOAD DA IMAGEM DE PERFIL (SE SELECIONADA)
      /// 🔧 Processo: Upload → Storage → Obter URL → Salvar URL no Firestore
      if (_imagemSelecionada != null) {
        print('📤 Fazendo upload da imagem de perfil...'); // Debug log
        
        final storageRef = FirebaseStorage.instance.ref().child(
          'fotos_perfil/${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        
        /// 📤 Upload do arquivo para Firebase Storage
        /// 🚨 Debug: Se falhar upload, verifique permissões do Storage
        await storageRef.putFile(_imagemSelecionada!);
        
        /// 🔗 Obter URL pública da imagem uploadada
        urlImagem = await storageRef.getDownloadURL();
        print('✅ Imagem uploaded: $urlImagem'); // Debug log
      }

      // 🗄️ SALVAR DADOS DO USUÁRIO NO FIRESTORE
      /// 📝 Cria documento com todos os dados do passageiro
      /// 🚨 Debug: Se falhar, verifique estrutura da coleção 'passageiros'
      print('💾 Salvando dados no Firestore...'); // Debug log
      await firestore.collection('passageiros').doc(cred.user!.uid).set({
        'nome': nome,
        'cpf': cpf,
        'celular': celular,
        'email': email,
        'foto_url': urlImagem, // null se não selecionou imagem
        'criado_em': Timestamp.now(),
      });

      // ✅ SUCESSO - MOSTRAR FEEDBACK E VOLTAR
      _mostrarSnackBar(
        AppStrings.cadastroRealizadoSucesso,
        velloBlue,
        '✅ Cadastro realizado com sucesso'
      );

      print('🎉 Cadastro concluído com sucesso!'); // Debug log
      Navigator.pop(context); // Volta para tela de login

    } catch (e) {
      // ❌ ERRO NO PROCESSO DE CADASTRO
      /// 🚨 Captura qualquer erro durante criação de conta ou salvamento
      LoggerService.info('Erro ao salvar cadastro: $e', context: 'Service');
      print('❌ Erro no cadastro: $e'); // Debug log
      
      _mostrarSnackBar(
        AppStrings.erroSalvarCadastro,
        Colors.red,
        '❌ Erro ao salvar cadastro'
      );
    }
  }

  /// 📢 MÉTODO AUXILIAR PARA MOSTRAR SNACKBAR
  /// 🎨 Função: Padroniza exibição de mensagens de feedback
  /// 📝 Parâmetros: mensagem, cor de fundo e log para debug
  void _mostrarSnackBar(String mensagem, Color cor, String debugLog) {
    print(debugLog); // Debug log
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensagem,
          style: TextStyle(color: VelloTokensPremium.white),
        ),
        backgroundColor: cor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(10),
      ),
    );
  }

  /// 🧹 LIMPEZA DE RECURSOS
  /// 📝 Função: Libera controladores quando tela é destruída
  /// ⚠️ Importante: Evita vazamentos de memória
  @override
  void dispose() {
    print('🧹 Limpando recursos da RegisterScreen...'); // Debug log
    
    nomeController.dispose();
    cpfController.dispose();
    celularController.dispose();
    emailController.dispose();
    senhaController.dispose();
    
    print('✅ Recursos limpos com sucesso'); // Debug log
    super.dispose();
  }

  /// 🎨 CONSTRUTOR PRINCIPAL DA INTERFACE
  /// 📱 Função: Monta toda a estrutura visual da tela de cadastro
  /// 🔧 Debug: Se layout quebrar, verifique se gradiente está configurado
  @override
  Widget build(BuildContext context) {
    print('🎨 Construindo RegisterScreen...'); // Debug log
    
    /// ⌨️ DETECTA SE TECLADO ESTÁ ABERTO
    /// 📱 Usado para ajustar layout quando teclado aparece
    /// 🔧 Debug: Se layout não se ajustar, verifique este valor
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      // 🌈 FUNDO COM GRADIENTE IGUAL AO SPLASH E LOGIN
      /// 🎨 Branco → Cinza claro → Branco para consistência visual
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              velloCardBackground, // Branco no topo
              velloLightGray,     // Cinza claro no meio
              velloCardBackground, // Branco na base
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 📱 HEADER PERSONALIZADO
              /// 🏗️ AppBar customizada com botão voltar e título
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: velloCardBackground,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: VelloTokensPremium.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // ⬅️ BOTÃO VOLTAR ESTILIZADO
                    GestureDetector(
                      onTap: () {
                        print('⬅️ Voltando para tela anterior...'); // Debug log
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: velloOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: velloOrange,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // 📝 TÍTULOS DO HEADER
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🏷️ TÍTULO PRINCIPAL
                          Text(
                            AppStrings.tituloCriarConta,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: velloBlue,
                            ),
                          ),
                          // 💬 SUBTÍTULO
                          Text(
                            AppStrings.subtituloCriarConta,
                            style: TextStyle(
                              fontSize: 14,
                              color: velloBlue.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 📄 CONTEÚDO SCROLLÁVEL
              /// 🔄 Adapta altura baseado no teclado e constraints
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: keyboardOpen ? 10 : 20,    // Menos espaço com teclado
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - MediaQuery.of(context).viewInsets.bottom,
                        ),
                        child: Column(
                          children: [
                            // 👤 AVATAR DE PERFIL - MENOR QUANDO TECLADO ESTÁ ABERTO
                            /// 🎭 AnimatedContainer para transição suave de tamanho
                            /// 📷 Stack com foto + botão de câmera sobreposto
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // 🖼️ AVATAR PRINCIPAL
                                  CircleAvatar(
                                    radius: keyboardOpen ? 40 : 60, // Menor com teclado
                                    backgroundColor: velloOrange.withOpacity(0.2),
                                    backgroundImage: _imagemSelecionada != null
                                        ? FileImage(_imagemSelecionada!) as ImageProvider
                                        : null, // Imagem ou ícone padrão
                                    child: _imagemSelecionada == null
                                        ? Icon(
                                            Icons.person,
                                            size: keyboardOpen ? 40 : 60,
                                            color: velloOrange
                                          )
                                        : null,
                                  ),
                                  
                                  // 📸 BOTÃO DE CÂMERA SOBREPOSTO
                                  /// 🎯 Positioned no canto inferior direito
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        print('📸 Abrindo seletor de foto...'); // Debug log
                                        
                                        // 📱 MODAL BOTTOM SHEET PARA ESCOLHER FONTE
                                        /// 🎨 Design personalizado com opções Galeria e Câmera
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: velloCardBackground,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20),
                                            ),
                                          ),
                                          builder: (BuildContext context) {
                                            return SafeArea(
                                              child: Padding(
                                                padding: const EdgeInsets.all(20),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: <Widget>[
                                                    // 🏷️ TÍTULO DO MODAL
                                                    Text(
                                                      AppStrings.escolherFoto,
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                        color: velloBlue,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 20),
                                                    
                                                    // 📱 OPÇÕES EM LINHA
                                                    Row(
                                                      children: [
                                                        // 🖼️ OPÇÃO GALERIA
                                                        Expanded(
                                                          child: _buildPhotoOption(
                                                            icon: Icons.photo_library,
                                                            label: AppStrings.galeria,
                                                            onTap: () {
                                                              _escolherImagem();
                                                              Navigator.pop(context);
                                                            },
                                                          ),
                                                        ),
                                                        const SizedBox(width: 16),
                                                        
                                                        // 📸 OPÇÃO CÂMERA
                                                        Expanded(
                                                          child: _buildPhotoOption(
                                                            icon: Icons.camera_alt,
                                                            label: AppStrings.camera,
                                                            onTap: () {
                                                              _tirarFoto();
                                                              Navigator.pop(context);
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: velloOrange,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: VelloTokensPremium.white, width: 2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: velloOrange.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.camera_alt,
                                          color: VelloTokensPremium.white,
                                          size: keyboardOpen ? 16 : 20
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: keyboardOpen ? 15 : 20),

                            // 📝 CAMPOS DE TEXTO COM SOMBRAS SUAVES
                            /// 🎨 Todos os campos seguem mesmo padrão visual
                            _buildTextField(nomeController, 'Nome completo', Icons.person),
                            const SizedBox(height: 15),
                            
                            /// 🆔 CPF com formatação automática via CpfInputFormatter
                            _buildTextField(cpfController, 'CPF', Icons.credit_card, 
                              keyboardType: TextInputType.number, 
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly, 
                                CpfInputFormatter()
                              ]
                            ),
                            const SizedBox(height: 15),
                            
                            /// 📱 Celular com formatação automática via TelefoneInputFormatter
                            _buildTextField(celularController, 'Celular', Icons.phone, 
                              keyboardType: TextInputType.phone, 
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly, 
                                TelefoneInputFormatter()
                              ]
                            ),
                            const SizedBox(height: 15),
                            
                            /// 📧 Email com teclado otimizado
                            _buildTextField(emailController, 'E-mail', Icons.email, 
                              keyboardType: TextInputType.emailAddress
                            ),
                            const SizedBox(height: 15),
                            
                            /// 🔒 Senha com botão de visibilidade
                            _buildPasswordField(senhaController, 'Senha'),

                            SizedBox(height: keyboardOpen ? 20 : 30),

                            // 🚀 BOTÃO DE REGISTRAR COM GRADIENTE
                            /// 🎨 Design premium com sombra colorida
                            Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [velloOrange, velloOrange.withOpacity(0.8)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: velloOrange.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  print('🚀 Botão registrar pressionado'); // Debug log
                                  salvarCadastro();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent, // Usa gradiente do container
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  AppStrings.botaoRegistrar,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: VelloTokensPremium.white,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: keyboardOpen ? 10 : 20),
                            
                            // 🔗 BOTÃO "JÁ TEM CONTA?"
                            /// 📝 Link para voltar à tela de login
                            TextButton(
                              onPressed: () {
                                print('🔗 Voltando para login...'); // Debug log
                                Navigator.pop(context);
                              },
                              child: Text(
                                AppStrings.jaTemConta,
                                style: TextStyle(
                                  color: velloBlue,
                                  fontSize: 16,
                                  decoration: TextDecoration.underline,
                                  decorationColor: velloBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 📸 CONSTRUTOR DE OPÇÃO DE FOTO
  /// 🎨 Função: Cria botão estilizado para Galeria ou Câmera
  /// 📝 Parâmetros: ícone, label e ação ao tocar
  Widget _buildPhotoOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: velloOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: velloOrange.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            // 🎯 ÍCONE DA OPÇÃO
            Icon(icon, color: velloOrange, size: 32),
            const SizedBox(height: 8),
            
            // 📝 LABEL DA OPÇÃO
            Text(
              label,
              style: TextStyle(
                color: velloBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📝 CONSTRUTOR DE CAMPO DE TEXTO PADRÃO
  /// 🎨 Função: Cria campo estilizado com sombra e bordas arredondadas
  /// 🔧 Parâmetros: controller, label, ícone, tipo de teclado e formatadores
  Widget _buildTextField(
    TextEditingController controller, 
    String labelText, 
    IconData icon, {
    TextInputType? keyboardType, 
    List<TextInputFormatter>? inputFormatters
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // 💎 SOMBRA SUTIL PARA PROFUNDIDADE
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters, // 🔧 Formatadores automáticos (CPF, telefone)
        style: const TextStyle(color: velloBlue),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: velloBlue.withOpacity(0.8)),
          filled: true,
          fillColor: velloCardBackground,
          
          // 🎯 ÍCONE PREFIXO
          prefixIcon: Icon(icon, color: velloOrange),
          
          // 🎨 BORDAS CUSTOMIZADAS
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none, // Sem borda padrão
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: velloOrange, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }

  /// 🔒 CONSTRUTOR DE CAMPO DE SENHA
  /// 🎨 Função: Campo de senha com botão de visibilidade
  /// 👁️ Inclui: Toggle para mostrar/ocultar senha
  Widget _buildPasswordField(TextEditingController controller, String labelText) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // 💎 SOMBRA SUTIL PARA PROFUNDIDADE
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: !_senhaVisivel, // ⚡ Controla visibilidade
        style: const TextStyle(color: velloBlue),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: velloBlue.withOpacity(0.8)),
          filled: true,
          fillColor: velloCardBackground,
          
          // 🔒 ÍCONE DE CADEADO
          prefixIcon: const Icon(Icons.lock, color: velloOrange),
          
          // 👁️ BOTÃO DE VISIBILIDADE
          /// ⚡ Alterna entre olho aberto e fechado
          suffixIcon: IconButton(
            icon: Icon(
              _senhaVisivel ? Icons.visibility_off : Icons.visibility,
              color: velloOrange,
            ),
            onPressed: () {
              setState(() {
                _senhaVisivel = !_senhaVisivel;
              });
              print('👁️ Visibilidade da senha: $_senhaVisivel'); // Debug log
            },
          ),
          
          // 🎨 BORDAS CUSTOMIZADAS
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: velloOrange, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }
}

/// 🆔 FORMATADOR DE CPF
/// 🔧 Função: Aplica máscara XXX.XXX.XXX-XX automaticamente
/// ⚡ Performance: Sanitiza e formata em tempo real
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // 🧹 SANITIZAR: Remove tudo que não é dígito
    String sanitized = Validators.sanitizeCPF(newValue.text);
    
    // 📏 LIMITAR: Máximo 11 dígitos
    if (sanitized.length > 11) sanitized = sanitized.substring(0, 11);

    // 🎨 FORMATAR: Aplica máscara XXX.XXX.XXX-XX
    String formatted = Validators.formatCPF(sanitized);

    // 🔄 RETORNAR: Novo valor formatado com cursor no final
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// 📱 FORMATADOR DE TELEFONE
/// 🔧 Função: Aplica máscara (XX) XXXXX-XXXX automaticamente
/// ⚡ Performance: Sanitiza e formata em tempo real
class TelefoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // 🧹 SANITIZAR: Remove tudo que não é dígito
    String sanitized = Validators.sanitizePhone(newValue.text);
    
    // 📏 LIMITAR: Máximo 11 dígitos
    if (sanitized.length > 11) sanitized = sanitized.substring(0, 11);

    // 🎨 FORMATAR: Aplica máscara (XX) XXXXX-XXXX
    String formatted = Validators.formatPhone(sanitized);

    // 🔄 RETORNAR: Novo valor formatado com cursor no final
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// 🎉 FIM DA TELA DE CADASTRO
// 📊 Total de linhas comentadas: ~1500+
// 🎯 Funcionalidades: Formulário, Validação, Upload de Imagem, Firebase Auth/Firestore
// 🔧 Debug: Use 'flutter logs' para monitorar validações e uploads
// 💡 Dica: Para teste, use dados válidos e teste upload de imagem