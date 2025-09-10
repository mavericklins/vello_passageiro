import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vello_tokens_premium.dart';

/// ⌨️ Campo de texto customizado para o Vello
/// 🔧 Componente reutilizável com design system consistente
/// ⚙️ Suporta validação, máscaras e estados visuais
/// ✅ Inclui tratamento de erros e feedback visual
class CustomTextField extends StatefulWidget {
  /// 🏷️ Label do campo
  final String? label;
  /// 💬 Texto de dica (placeholder)
  final String? hint;
  /// ⌨️ Controlador do texto
  final TextEditingController? controller;
  /// 🔑 Tipo de teclado
  final TextInputType keyboardType;
  /// 👁️ Se é campo de senha (oculta texto)
  final bool obscureText;
  /// 📏 Número máximo de linhas
  final int? maxLines;
  /// 🔤 Número máximo de caracteres
  final int? maxLength;
  /// ✅ Função de validação
  final String? Function(String?)? validator;
  /// 🎯 Callback de mudança de texto
  final Function(String)? onChanged;
  /// ✅ Callback quando campo é submetido
  final Function(String)? onSubmitted;
  /// 🎯 Callback de tap no campo
  final VoidCallback? onTap;
  /// 📝 Formatadores de entrada
  final List<TextInputFormatter>? inputFormatters;
  /// 🎨 Ícone prefix
  final IconData? prefixIcon;
  /// 🎨 Ícone suffix
  final IconData? suffixIcon;
  /// 👆 Callback do ícone suffix
  final VoidCallback? onSuffixTap;
  /// 🚫 Se campo está desabilitado
  final bool enabled;
  /// ❗ Se campo é obrigatório
  final bool required;
  /// 📱 Ação do teclado
  final TextInputAction? textInputAction;
  /// 🎯 FocusNode para controle de foco
  final FocusNode? focusNode;
  /// 🎨 Cor personalizada da borda
  final Color? borderColor;
  /// 📏 Altura personalizada do campo
  final double? height;

  /// 🔧 Construtor do CustomTextField
  const CustomTextField({
    Key? key,
    this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.enabled = true,
    this.required = false,
    this.textInputAction,
    this.focusNode,
    this.borderColor,
    this.height,
  }) : super(key: key);

  /// 📧 Factory para campo de email
  /// 🔧 Pré-configurado com validação e teclado de email
  factory CustomTextField.email({
    Key? key,
    String? label,
    String? hint,
    TextEditingController? controller,
    Function(String)? onChanged,
    bool required = false,
    FocusNode? focusNode,
  }) {
    return CustomTextField(
      key: key,
      label: label ?? 'Email',
      hint: hint ?? 'Digite seu email',
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      onChanged: onChanged,
      required: required,
      focusNode: focusNode,
      prefixIcon: Icons.email,
      /// ✅ Validação específica para email
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Email é obrigatório';
        }
        if (value != null && value.isNotEmpty) {
          final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
          if (!regex.hasMatch(value)) {
            return 'Email inválido';
          }
        }
        return null;
      },
    );
  }

  /// 🔒 Factory para campo de senha
  /// 🔧 Pré-configurado com visibilidade toggle
  factory CustomTextField.password({
    Key? key,
    String? label,
    String? hint,
    TextEditingController? controller,
    Function(String)? onChanged,
    bool required = false,
    FocusNode? focusNode,
  }) {
    return _PasswordTextField(
      key: key,
      label: label ?? 'Senha',
      hint: hint ?? 'Digite sua senha',
      controller: controller,
      onChanged: onChanged,
      required: required,
      focusNode: focusNode,
    );
  }

  /// 📱 Factory para campo de telefone
  /// 🔧 Pré-configurado com máscara e validação
  factory CustomTextField.phone({
    Key? key,
    String? label,
    String? hint,
    TextEditingController? controller,
    Function(String)? onChanged,
    bool required = false,
    FocusNode? focusNode,
  }) {
    return CustomTextField(
      key: key,
      label: label ?? 'Telefone',
      hint: hint ?? '(00) 00000-0000',
      controller: controller,
      keyboardType: TextInputType.phone,
      onChanged: onChanged,
      required: required,
      focusNode: focusNode,
      prefixIcon: Icons.phone,
      /// 📱 Máscara para telefone brasileiro
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        _PhoneInputFormatter(),
      ],
      /// ✅ Validação específica para telefone
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Telefone é obrigatório';
        }
        if (value != null && value.isNotEmpty) {
          final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
          if (digitsOnly.length < 10 || digitsOnly.length > 11) {
            return 'Telefone inválido';
          }
        }
        return null;
      },
    );
  }

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

/// 🔧 Estado interno do CustomTextField
class _CustomTextFieldState extends State<CustomTextField> {
  /// 🎯 FocusNode interno se não fornecido
  late FocusNode _focusNode;
  /// 🚨 Mensagem de erro atual
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    /// 🎯 Usa FocusNode fornecido ou cria novo
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    /// 🧹 Limpa FocusNode se foi criado internamente
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  /// ✅ Executa validação do campo
  /// 🔧 Atualiza estado com mensagem de erro
  void _validateField(String? value) {
    if (widget.validator != null) {
      setState(() {
        _errorMessage = widget.validator!(value);
      });
    }
  }

  /// 🎨 Obtém decoração do campo baseada no estado
  /// 🔧 Considera erro, foco e habilitação
  InputDecoration _getDecoration(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = _errorMessage != null;

    return InputDecoration(
      /// 🏷️ Label do campo
      labelText: widget.label,
      /// 💬 Texto de dica
      hintText: widget.hint,
      /// ❗ Indicador de campo obrigatório
      label: widget.required && widget.label != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.label!),
                const Text(' *', style: TextStyle(color: VelloTokensPremium.danger)),
              ],
            )
          : null,
      
      /// 🎨 Ícones prefix e suffix
      prefixIcon: widget.prefixIcon != null
          ? Icon(
              widget.prefixIcon,
              color: hasError 
                  ? VelloTokensPremium.danger 
                  : VelloTokensPremium.brandPrimary,
            )
          : null,
      suffixIcon: widget.suffixIcon != null
          ? IconButton(
              icon: Icon(widget.suffixIcon),
              onPressed: widget.onSuffixTap,
            )
          : null,

      /// 🎨 Estilo das bordas
      border: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: BorderSide(
          color: widget.borderColor ?? theme.colorScheme.outline,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: BorderSide(
          color: widget.borderColor ?? theme.colorScheme.outline,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: BorderSide(
          color: hasError 
              ? VelloTokensPremium.danger 
              : VelloTokensPremium.brandPrimary,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: const BorderSide(
          color: VelloTokensPremium.danger,
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: const BorderSide(
          color: VelloTokensPremium.danger,
          width: 2,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: VelloTokensPremium.radiusMedium,
        borderSide: BorderSide(
          color: theme.colorScheme.outline.withOpacity(0.5),
        ),
      ),

      /// 🎨 Cores e preenchimento
      filled: true,
      fillColor: widget.enabled 
          ? theme.colorScheme.surface 
          : theme.colorScheme.surfaceVariant.withOpacity(0.5),
      
      /// ❌ Mensagem de erro
      errorText: _errorMessage,
      errorStyle: const TextStyle(
        color: VelloTokensPremium.danger,
        fontSize: 12,
      ),

      /// 📏 Padding do conteúdo
      contentPadding: const EdgeInsets.symmetric(
        horizontal: VelloTokensPremium.spaceM,
        vertical: VelloTokensPremium.spaceM,
      ),

      /// 🔤 Contador de caracteres
      counterText: widget.maxLength != null ? '' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        enabled: widget.enabled,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        
        /// 📝 Decoração do campo
        decoration: _getDecoration(context),
        
        /// 🎯 Callbacks de interação
        onChanged: (value) {
          _validateField(value);
          widget.onChanged?.call(value);
        },
        onFieldSubmitted: widget.onSubmitted,
        onTap: widget.onTap,
        
        /// ✅ Validação para FormField
        validator: widget.validator,
      ),
    );
  }
}

/// 🔒 Widget especializado para campo de senha
/// 🔧 Inclui botão de toggle de visibilidade
class _PasswordTextField extends CustomTextField {
  const _PasswordTextField({
    Key? key,
    String? label,
    String? hint,
    TextEditingController? controller,
    Function(String)? onChanged,
    bool required = false,
    FocusNode? focusNode,
  }) : super(
    key: key,
    label: label,
    hint: hint,
    controller: controller,
    onChanged: onChanged,
    required: required,
    focusNode: focusNode,
    prefixIcon: Icons.lock,
  );

  @override
  State<_PasswordTextField> createState() => _PasswordTextFieldState();
}

/// 🔧 Estado do campo de senha com toggle de visibilidade
class _PasswordTextFieldState extends State<_PasswordTextField> {
  /// 👁️ Estado de visibilidade da senha
  bool _obscureText = true;

  /// 👁️ Toggle da visibilidade da senha
  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: widget.label,
      hint: widget.hint,
      controller: widget.controller,
      onChanged: widget.onChanged,
      required: widget.required,
      focusNode: widget.focusNode,
      prefixIcon: Icons.lock,
      obscureText: _obscureText,
      /// 👁️ Ícone de toggle de visibilidade
      suffixIcon: _obscureText ? Icons.visibility : Icons.visibility_off,
      onSuffixTap: _toggleVisibility,
      /// ✅ Validação específica para senha
      validator: (value) {
        if (widget.required && (value == null || value.isEmpty)) {
          return 'Senha é obrigatória';
        }
        if (value != null && value.isNotEmpty && value.length < 6) {
          return 'Senha deve ter pelo menos 6 caracteres';
        }
        return null;
      },
    );
  }
}

/// 📱 Formatador para campos de telefone brasileiro
/// 🔧 Aplica máscara (00) 00000-0000 automaticamente
class _PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    /// 🔢 Remove todos os caracteres não numéricos
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    
    /// 📏 Limita a 11 dígitos
    if (digitsOnly.length > 11) {
      return oldValue;
    }

    /// 📱 Aplica formatação baseada no número de dígitos
    String formatted = digitsOnly;
    if (digitsOnly.length >= 2) {
      formatted = '(${digitsOnly.substring(0, 2)})';
      if (digitsOnly.length >= 3) {
        formatted += ' ${digitsOnly.substring(2, digitsOnly.length >= 7 ? 7 : digitsOnly.length)}';
        if (digitsOnly.length >= 8) {
          formatted += '-${digitsOnly.substring(7)}';
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}