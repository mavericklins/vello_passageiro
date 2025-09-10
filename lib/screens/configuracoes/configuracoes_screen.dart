import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';
import '../../routes/app_routes.dart';

/// Tela de configurações do aplicativo Vello Mobilidade
/// Permite ao usuário personalizar preferências, conta/segurança e acessar informações do app
/// Utiliza animações e design premium com efeitos de vidro
class ConfiguracoesScreen extends StatefulWidget {
  const ConfiguracoesScreen({super.key});

  @override
  State<ConfiguracoesScreen> createState() => _ConfiguracoesScreenState();
}

/// Estado da tela de configurações com animações e controles de preferências
/// Implementa TickerProviderStateMixin para suporte a animações
class _ConfiguracoesScreenState extends State<ConfiguracoesScreen>
    with TickerProviderStateMixin {
  
  /// Controller para controlar as animações de fade da interface
  late AnimationController _fadeController;
  
  /// Animação de transição suave para elementos da tela
  late Animation<double> _fadeAnimation;

  /// Estado das preferências do usuário - controla se notificações estão ativas
  bool notificacoesAtivas = true;
  
  /// Estado das preferências do usuário - controla se localização está ativa
  bool localizacaoAtiva = true;
  
  /// Estado das preferências do usuário - controla se modo escuro está ativo
  bool modoEscuro = false;
  
  /// Estado das preferências do usuário - controla se vibração está ativa
  bool vibracaoAtiva = true;

  /// Inicializa o estado do widget e configura as animações
  @override
  void initState() {
    super.initState();

    // Configura o controller de animação com duração média
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );

    // Cria a animação de fade de 0.0 a 1.0 com curva suave
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));

    // Inicia a animação de entrada
    _fadeController.forward();
  }

  /// Limpa recursos quando o widget é removido da árvore
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// Constrói a interface da tela de configurações
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // Barra de aplicativo premium com título e ícone
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        // Container com ícone de configurações e gradiente
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientSecondary,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandSecondary,
                          ),
                          child: const Icon(
                            Icons.settings,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // Título da tela
                        Text(
                          'Configurações',
                          style: VelloTokensPremium.headlineLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    centerTitle: false,
                    showShadow: true,
                  ),
                ),

                // Container principal com padding para todo o conteúdo
                SliverPadding(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Seção de Preferências Premium com switches
                      _buildSectionCard(
                        title: 'Preferências',
                        icon: Icons.tune,
                        gradient: VelloTokensPremium.gradientPrimary,
                        children: [
                          /// Switch para ativar/desativar notificações
                          _buildSwitchItem(
                            icon: Icons.notifications,
                            title: 'Notificações',
                            subtitle: 'Receber notificações do app',
                            value: notificacoesAtivas,
                            color: VelloTokensPremium.brandPrimaryWarning,
                            onChanged: (value) {
                              setState(() {
                                notificacoesAtivas = value;
                              });
                            },
                          ),
                          _buildDivider(),
                          /// Switch para ativar/desativar localização
                          _buildSwitchItem(
                            icon: Icons.location_on,
                            title: 'Localização',
                            subtitle: 'Permitir acesso à localização',
                            value: localizacaoAtiva,
                            color: VelloTokensPremium.brandPrimaryError,
                            onChanged: (value) {
                              setState(() {
                                localizacaoAtiva = value;
                              });
                            },
                          ),
                          _buildDivider(),
                          /// Switch para ativar/desativar modo escuro
                          _buildSwitchItem(
                            icon: Icons.dark_mode,
                            title: 'Modo Escuro',
                            subtitle: 'Tema escuro para economia de bateria',
                            value: modoEscuro,
                            color: VelloTokensPremium.slate700,
                            onChanged: (value) {
                              setState(() {
                                modoEscuro = value;
                              });
                            },
                          ),
                          _buildDivider(),
                          /// Switch para ativar/desativar vibração
                          _buildSwitchItem(
                            icon: Icons.vibration,
                            title: 'Vibração',
                            subtitle: 'Feedback tátil nas interações',
                            value: vibracaoAtiva,
                            color: VelloTokensPremium.brandPrimarySecondary,
                            onChanged: (value) {
                              setState(() {
                                vibracaoAtiva = value;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // Seção de Conta e Segurança Premium
                      _buildSectionCard(
                        title: 'Conta e Segurança',
                        icon: Icons.security,
                        gradient: VelloTokensPremium.gradientOcean,
                        children: [
                          /// Item de menu para alterar senha
                          _buildMenuItem(
                            icon: Icons.lock,
                            title: 'Alterar Senha',
                            subtitle: 'Modificar senha de acesso',
                            color: VelloTokensPremium.brandPrimaryError,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.alterarSenha);
                            },
                          ),
                          _buildDivider(),
                          /// Item de menu para telefone de segurança
                          _buildMenuItem(
                            icon: Icons.phone,
                            title: 'Telefone de Segurança',
                            subtitle: 'Contato de emergência',
                            color: VelloTokensPremium.brandPrimarySuccess,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.emergencyContacts);
                            },
                          ),
                          _buildDivider(),
                          /// Item de menu para configurações de privacidade
                          _buildMenuItem(
                            icon: Icons.privacy_tip,
                            title: 'Privacidade',
                            subtitle: 'Configurações de privacidade',
                            color: VelloTokensPremium.brandPrimarySecondary,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.privacidade);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // Seção de Informações Premium
                      _buildSectionCard(
                        title: 'Informações',
                        icon: Icons.info,
                        gradient: VelloTokensPremium.gradientSunset,
                        children: [
                          /// Item de menu para ajuda
                          _buildMenuItem(
                            icon: Icons.help,
                            title: 'Ajuda',
                            subtitle: 'FAQ e central de ajuda',
                            color: VelloTokensPremium.brandPrimaryAccent,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.suporte);
                            },
                          ),
                          _buildDivider(),
                          /// Item de menu para termos de uso
                          _buildMenuItem(
                            icon: Icons.description,
                            title: 'Termos de Uso',
                            subtitle: 'Termos e condições',
                            color: VelloTokensPremium.brandPrimaryWarning,
                            onTap: () {
                              _showTermsDialog(context);
                            },
                          ),
                          _buildDivider(),
                          /// Item de menu para política de privacidade
                          _buildMenuItem(
                            icon: Icons.policy,
                            title: 'Política de Privacidade',
                            subtitle: 'Como tratamos seus dados',
                            color: VelloTokensPremium.brandPrimarySuccess,
                            onTap: () {
                              _showPrivacyDialog(context);
                            },
                          ),
                          _buildDivider(),
                          /// Item de menu para informações sobre o app
                          _buildMenuItem(
                            icon: Icons.info_outline,
                            title: 'Sobre o App',
                            subtitle: 'Versão 1.0.0',
                            color: VelloTokensPremium.brandPrimaryPrimary,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.sobreApp);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: VelloTokensPremium.space6XL),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Constrói um card de seção premium com cabeçalho gradiente e lista de filhos
  /// [title] - Título da seção
  /// [icon] - Ícone da seção
  /// [gradient] - Gradiente para o cabeçalho
  /// [children] - Lista de widgets filhos para a seção
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required LinearGradient gradient,
    required List<Widget> children,
  }) {
    return GlassContainer(
      intensity: GlassIntensity.medium,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho da seção premium com gradiente
          Container(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            decoration: BoxDecoration(
              gradient: gradient.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                // Container do ícone com gradiente
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: VelloTokensPremium.radiusMD,
                    boxShadow: VelloTokensPremium.shadowMD,
                  ),
                  child: Icon(
                    icon,
                    color: VelloTokensPremium.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceLG),
                // Título da seção
                Text(
                  title,
                  style: VelloTokensPremium.headlineSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // Itens da seção
          ...children,
        ],
      ),
    );
  }

  /// Constrói um item de switch para configurações booleanas
  /// [icon] - Ícone do item
  /// [title] - Título do item
  /// [subtitle] - Subtítulo explicativo
  /// [value] - Valor atual do switch
  /// [color] - Cor temática do item
  /// [onChanged] - Callback quando o valor muda
  Widget _buildSwitchItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
      child: Row(
        children: [
          // Container do ícone com cor temática
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: VelloTokensPremium.radiusMD,
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: VelloTokensPremium.spaceLG),
          // Coluna com título e subtítulo
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VelloTokensPremium.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: VelloTokensPremium.spaceXS),
                Text(
                  subtitle,
                  style: VelloTokensPremium.bodyMedium.copyWith(
                    color: VelloTokensPremium.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Switch customizado com cores temáticas
          Transform.scale(
            scale: 1.2,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: color,
              inactiveThumbColor: VelloTokensPremium.slate400,
              inactiveTrackColor: VelloTokensPremium.slate200,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  /// Constrói um item de menu clicável para navegação
  /// [icon] - Ícone do item
  /// [title] - Título do item
  /// [subtitle] - Subtítulo explicativo
  /// [color] - Cor temática do item
  /// [onTap] - Callback quando o item é tocado
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.02),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
            child: Row(
              children: [
                // Container do ícone com cor temática
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                    border: Border.all(
                      color: color.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceLG),
                // Coluna com título e subtítulo
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VelloTokensPremium.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceXS),
                      Text(
                        subtitle,
                        style: VelloTokensPremium.bodyMedium.copyWith(
                          color: VelloTokensPremium.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Ícone de seta indicando navegação
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusMD,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Constrói um divisor gradiente para separar itens de lista
  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: VelloTokensPremium.spaceXL),
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            VelloTokensPremium.slate200,
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  /// Exibe um diálogo modal com os termos de uso do aplicativo
  /// [context] - Contexto do widget para exibir o diálogo
  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ícone do cabeçalho com gradiente
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSecondary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.description,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // Título do diálogo
                Text(
                  'Termos de Uso',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // Conteúdo scrollável dos termos
                Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: Text(
                      '''1. ACEITAÇÃO DOS TERMOS
Ao utilizar o aplicativo Vello, você concorda com estes termos de uso.

2. DESCRIÇÃO DO SERVIÇO
O Vello é uma plataforma que conecta passageiros e motoristas para transporte urbano.

3. RESPONSABILIDADES DO USUÁRIO
- Fornecer informações verdadeiras
- Respeitar motoristas e outros usuários
- Cumprir as leis de trânsito

4. PAGAMENTOS
- Tarifas são calculadas automaticamente
- Pagamentos processados via app
- Cancelamentos podem gerar taxas

5. PRIVACIDADE
Seus dados são protegidos conforme nossa Política de Privacidade.

6. LIMITAÇÃO DE RESPONSABILIDADE
O Vello não se responsabiliza por danos indiretos ou consequenciais.

7. MODIFICAÇÕES
Estes termos podem ser alterados a qualquer momento.

8. CONTATO
Para dúvidas: suporte@vello.com.br''',
                      style: VelloTokensPremium.bodyMedium,
                    ),
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // Botão para fechar o diálogo
                PremiumButton(
                  text: 'Fechar',
                  variant: ButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Exibe um diálogo modal com a política de privacidade do aplicativo
  /// [context] - Contexto do widget para exibir o diálogo
  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassContainer(
            intensity: GlassIntensity.strong,
            padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ícone do cabeçalho com gradiente
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientPrimary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.policy,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // Título do diálogo
                Text(
                  'Política de Privacidade',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // Conteúdo scrollável da política
                Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: Text(
                      '''POLÍTICA DE PRIVACIDADE - VELLO

1. COLETA DE DADOS
Coletamos informações necessárias para fornecer nossos serviços:
- Dados pessoais (nome, telefone, email)
- Localização para viagens
- Informações de pagamento
- Histórico de viagens

2. USO DOS DADOS
Utilizamos seus dados para:
- Conectar você com motoristas
- Processar pagamentos
- Melhorar nossos serviços
- Comunicação sobre viagens

3. COMPARTILHAMENTO
Compartilhamos dados apenas:
- Com motoristas durante viagens
- Para processamento de pagamentos
- Quando exigido por lei

4. SEGURANÇA
Implementamos medidas de segurança para proteger seus dados:
- Criptografia de dados sensíveis
- Acesso restrito às informações
- Monitoramento de segurança

5. SEUS DIREITOS
Você pode:
- Acessar seus dados
- Corrigir informações
- Solicitar exclusão
- Revogar consentimentos

6. RETENÇÃO DE DADOS
Mantemos seus dados pelo tempo necessário para fornecer os serviços.

7. CONTATO
Para questões de privacidade: privacidade@vello.com.br

Última atualização: Janeiro 2024''',
                      style: VelloTokensPremium.bodyMedium,
                    ),
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // Botão para fechar o diálogo
                PremiumButton(
                  text: 'Fechar',
                  variant: ButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Extensão para adicionar funcionalidade de opacidade aos gradientes lineares
extension LinearGradientExtension on LinearGradient {
  /// Cria um novo gradiente linear com a opacidade especificada aplicada a todas as cores
  /// [opacity] - Valor de opacidade entre 0.0 e 1.0
  LinearGradient withOpacity(double opacity) {
    return LinearGradient(
      colors: colors.map((color) => color.withOpacity(opacity)).toList(),
      begin: begin,
      end: end,
    );
  }
}