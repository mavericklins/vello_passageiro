import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../widgets/premium/premium_app_bar.dart';
import '../../widgets/premium/glass_container.dart';
import '../../widgets/premium/premium_button.dart';

/// ❤️ Tela de Lugares Favoritos do Aplicativo Vello Mobilidade
/// 
/// Esta tela permite que o usuário gerencie seus lugares favoritos para viagens
/// ✅ FUNCIONALIDADES:
/// - Visualizar lista de lugares favoritos
/// - Adicionar novos lugares favoritos
/// - Editar lugares existentes
/// - Remover lugares da lista
/// - Animações premium com efeitos de vidro
/// 
/// 🚨 DEBUG: Use esta tela para testar gerenciamento de favoritos
/// 📱 CONSOLE: Procure por mensagens com [DEBUG] para acompanhar ações
class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

/// 🎯 Estado da tela de favoritos com animações e controle de lista
/// 
/// 📋 RESPONSABILIDADES:
/// - Gerenciar animações de entrada da tela
/// - Controlar exibição da lista de favoritos
/// - Gerenciar diálogos de adição/edição/remoção
/// - Fornecer feedback visual ao usuário
/// 
/// 🐛 DEBUG TIP: Monitore o console para logs de animações e ações do usuário
class _FavoritosScreenState extends State<FavoritosScreen>
    with TickerProviderStateMixin {
  
  /// 🎬 Controller para animações de fade da interface
  late AnimationController _fadeController;
  
  /// ✨ Animação de transição suave para elementos da tela
  late Animation<double> _fadeAnimation;

  /// 🚀 Inicializa o estado do widget e configura as animações
  /// 
  /// 📌 CONFIGURAÇÕES:
  /// - Configura controller de animação com duração média
  /// - Cria animação de fade de 0.0 a 1.0
  /// - Inicia animação de entrada automaticamente
  /// 
  /// 🎬 DEBUG: Monitore logs de inicialização das animações
  @override
  void initState() {
    super.initState();
    print('🚀 [DEBUG] Inicializando tela de favoritos...'); // Debug log

    // 🎬 Configura o controller de animação com duração média
    _fadeController = AnimationController(
      duration: VelloTokensPremium.animationMedium,
      vsync: this,
    );
    print('✅ [DEBUG] Controller de animação criado'); // Debug log

    // ✨ Cria a animação de fade de 0.0 a 1.0 com curva suave
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: VelloTokensPremium.curveDefault,
    ));
    print('✅ [DEBUG] Animação de fade configurada'); // Debug log

    // 🎪 Inicia a animação de entrada
    _fadeController.forward();
    print('🎪 [DEBUG] Animação de entrada iniciada'); // Debug log
  }

  /// 🧹 Limpa recursos quando o widget é removido da árvore
  /// 
  /// 🔄 LIMPEZA:
  /// - Disposa controller de animação para evitar memory leaks
  /// 
  /// 🐛 DEBUG: Monitore se a limpeza está sendo executada corretamente
  @override
  void dispose() {
    print('🧹 [DEBUG] Limpando recursos da tela de favoritos...'); // Debug log
    _fadeController.dispose();
    super.dispose();
    print('✅ [DEBUG] Recursos limpos com sucesso'); // Debug log
  }

  /// 🎨 Constrói a interface da tela de favoritos
  /// 
  /// 📱 ESTRUTURA DA UI:
  /// - AppBar premium com animação
  /// - Lista de favoritos com cards animados
  /// - Botão flutuante para adicionar favoritos
  /// - Efeitos de vidro (Glass) em todos os containers
  /// 
  /// 🎯 DEBUG: Use esta build para verificar a renderização da UI
  @override
  Widget build(BuildContext context) {
    print('🎨 [DEBUG] Construindo interface da tela de favoritos'); // Debug log
    
    return Scaffold(
      backgroundColor: VelloTokensPremium.backgroundSecondary,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // 🏆 Barra de aplicativo premium com animação
                SliverToBoxAdapter(
                  child: PremiumAppBar(
                    title: Row(
                      children: [
                        // 💖 Container do ícone com gradiente sunset
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: VelloTokensPremium.gradientSunset,
                            borderRadius: VelloTokensPremium.radiusMD,
                            boxShadow: VelloTokensPremium.shadowBrandPrimary,
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: VelloTokensPremium.spaceLG),
                        // 📍 Título da tela
                        Text(
                          'Lugares Favoritos',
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

                // 📜 Container principal com padding para todo o conteúdo
                SliverPadding(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 📍 Lista de favoritos premium com dados mockados
                      const SizedBox(height: VelloTokensPremium.spaceMD),

                      // 🔄 Gera 5 cards de favoritos com animação escalonada
                      ...List.generate(5, (index) {
                        print('🔄 [DEBUG] Gerando card de favorito $index'); // Debug log
                        
                        // 📋 Lista de favoritos mockados para demonstração
                        final List<Map<String, dynamic>> favoritos = [
                          {
                            'icon': Icons.home,
                            'title': 'Casa',
                            'address': 'Rua das Flores, 123 - Centro',
                            'color': VelloTokensPremium.brandPrimarySuccess,
                          },
                          {
                            'icon': Icons.work,
                            'title': 'Trabalho',
                            'address': 'Av. Paulista, 456 - Bela Vista',
                            'color': VelloTokensPremium.brandPrimaryPrimary,
                          },
                          {
                            'icon': Icons.local_hospital,
                            'title': 'Hospital',
                            'address': 'Rua da Saúde, 789 - Vila Mariana',
                            'color': VelloTokensPremium.brandPrimaryError,
                          },
                          {
                            'icon': Icons.shopping_cart,
                            'title': 'Shopping Center',
                            'address': 'Av. das Nações, 321 - Moema',
                            'color': VelloTokensPremium.brandPrimaryWarning,
                          },
                          {
                            'icon': Icons.school,
                            'title': 'Universidade',
                            'address': 'Rua do Conhecimento, 654 - Cidade Universitária',
                            'color': VelloTokensPremium.brandPrimarySecondary,
                          },
                        ];

                        final favorito = favoritos[index];
                        print('📍 [DEBUG] Criando card para: ${favorito['title']}'); // Debug log

                        // 🎬 Animação escalonada para cada card
                        return TweenAnimationBuilder<double>(
                          duration: Duration(milliseconds: 300 + (index * 100)),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: VelloTokensPremium.curveDefault,
                          builder: (context, animation, child) {
                            return Transform.scale(
                              scale: animation,
                              child: Container(
                                margin: const EdgeInsets.only(
                                  bottom: VelloTokensPremium.spaceLG,
                                ),
                                child: GlassContainer(
                                  intensity: GlassIntensity.medium,
                                  padding: const EdgeInsets.all(VelloTokensPremium.spaceXL),
                                  child: Row(
                                    children: [
                                      // 🎨 Container do ícone com gradiente personalizado
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              (favorito['color'] as Color).withOpacity(0.2),
                                              (favorito['color'] as Color).withOpacity(0.05),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: VelloTokensPremium.radiusLG,
                                          border: Border.all(
                                            color: (favorito['color'] as Color).withOpacity(0.3),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: (favorito['color'] as Color).withOpacity(0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          favorito['icon'] as IconData,
                                          color: favorito['color'] as Color,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: VelloTokensPremium.spaceXL),
                                      
                                      // 📝 Coluna com informações do favorito
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // 📍 Título do lugar favorito
                                            Text(
                                              favorito['title'] as String,
                                              style: VelloTokensPremium.headlineSmall.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: VelloTokensPremium.spaceXS),
                                            // 📍 Endereço do lugar favorito
                                            Text(
                                              favorito['address'] as String,
                                              style: VelloTokensPremium.bodyMedium.copyWith(
                                                color: VelloTokensPremium.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // ⚙️ Menu de opções do favorito
                                      Container(
                                        padding: const EdgeInsets.all(VelloTokensPremium.spaceMD),
                                        decoration: BoxDecoration(
                                          color: (favorito['color'] as Color).withOpacity(0.1),
                                          borderRadius: VelloTokensPremium.radiusFull,
                                        ),
                                        child: PopupMenuButton<String>(
                                          onSelected: (value) {
                                            print('⚙️ [DEBUG] Menu ação selecionada: $value para ${favorito['title']}'); // Debug log
                                            _handleMenuAction(value, favorito['title'] as String);
                                          },
                                          itemBuilder: (context) => [
                                            // ✏️ Opção de editar favorito
                                            PopupMenuItem(
                                              value: 'editar',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.edit,
                                                    size: 16,
                                                    color: VelloTokensPremium.brandPrimarySecondary,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Text('✏️ Editar'),
                                                ],
                                              ),
                                            ),
                                            // 🗑️ Opção de remover favorito
                                            PopupMenuItem(
                                              value: 'remover',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.delete,
                                                    size: 16,
                                                    color: VelloTokensPremium.brandPrimaryError,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '🗑️ Remover',
                                                    style: TextStyle(
                                                      color: VelloTokensPremium.brandPrimaryError,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                          icon: Icon(
                                            Icons.more_vert,
                                            color: favorito['color'] as Color,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      const SizedBox(height: VelloTokensPremium.spaceXXL),

                      // ➕ Botão adicionar favorito premium com animação
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 800),
                        tween: Tween(begin: 0.0, end: 1.0),
                        curve: VelloTokensPremium.curveSpring,
                        builder: (context, animation, child) {
                          return Transform.scale(
                            scale: animation,
                            child: PremiumButton(
                              text: '➕ Adicionar Lugar Favorito',
                              icon: Icons.add_location,
                              variant: ButtonVariant.primary,
                              size: ButtonSize.large,
                              width: double.infinity,
                              onPressed: () {
                                print('➕ [DEBUG] Botão adicionar favorito pressionado'); // Debug log
                                _showAddFavoriteDialog(context);
                              },
                            ),
                          );
                        },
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

  /// ⚙️ Manipula ações do menu de opções dos favoritos
  /// 
  /// 📋 AÇÕES DISPONÍVEIS:
  /// - 'editar': Abre diálogo de edição
  /// - 'remover': Abre diálogo de confirmação de remoção
  /// 
  /// 🐛 DEBUG: Monitore os logs para verificar qual ação foi selecionada
  void _handleMenuAction(String action, String title) {
    print('⚙️ [DEBUG] Processando ação: $action para $title'); // Debug log
    
    switch (action) {
      case 'editar':
        print('✏️ [DEBUG] Abrindo diálogo de edição para: $title'); // Debug log
        _showEditFavoriteDialog(context, title);
        break;
      case 'remover':
        print('🗑️ [DEBUG] Abrindo diálogo de remoção para: $title'); // Debug log
        _showRemoveFavoriteDialog(context, title);
        break;
      default:
        print('❓ [DEBUG] Ação desconhecida: $action'); // Debug log
    }
  }

  /// ➕ Exibe diálogo para adicionar novo lugar favorito
  /// 
  /// 🎨 CARACTERÍSTICAS DO DIÁLOGO:
  /// - Design premium com efeito glass
  /// - Campos para nome e endereço
  /// - Botões de cancelar e confirmar
  /// - Feedback visual com SnackBar
  /// 
  /// 🚀 DEBUG: Monitore logs de abertura e interações do diálogo
  void _showAddFavoriteDialog(BuildContext context) {
    print('➕ [DEBUG] Abrindo diálogo de adicionar favorito'); // Debug log
    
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
                // 🎯 Ícone do cabeçalho com gradiente
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientPrimary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.add_location,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 📝 Título do diálogo
                Text(
                  '➕ Adicionar Favorito',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 📋 Formulário de entrada
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    color: VelloTokensPremium.slate100,
                    borderRadius: VelloTokensPremium.radiusLG,
                  ),
                  child: Column(
                    children: [
                      // 🏷️ Campo nome do local
                      TextField(
                        decoration: InputDecoration(
                          labelText: '🏷️ Nome do local',
                          border: OutlineInputBorder(
                            borderRadius: VelloTokensPremium.radiusMD,
                          ),
                          contentPadding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                        ),
                        onChanged: (value) {
                          print('📝 [DEBUG] Nome do local alterado: $value'); // Debug log
                        },
                      ),
                      const SizedBox(height: VelloTokensPremium.spaceLG),
                      // 📍 Campo endereço completo
                      TextField(
                        decoration: InputDecoration(
                          labelText: '📍 Endereço completo',
                          border: OutlineInputBorder(
                            borderRadius: VelloTokensPremium.radiusMD,
                          ),
                          contentPadding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                        ),
                        maxLines: 2,
                        onChanged: (value) {
                          print('📝 [DEBUG] Endereço alterado: $value'); // Debug log
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // 🎛️ Botões de ação
                Row(
                  children: [
                    // ❌ Botão cancelar
                    Expanded(
                      child: PremiumButton(
                        text: '❌ Cancelar',
                        variant: ButtonVariant.outline,
                        onPressed: () {
                          print('❌ [DEBUG] Cancelando adição de favorito'); // Debug log
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    // ✅ Botão adicionar
                    Expanded(
                      child: PremiumButton(
                        text: '✅ Adicionar',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          print('✅ [DEBUG] Confirmando adição de favorito'); // Debug log
                          Navigator.of(context).pop();
                          
                          // 💚 Feedback de sucesso
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('🎉 Favorito adicionado com sucesso!'),
                              backgroundColor: VelloTokensPremium.brandPrimarySuccess,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: VelloTokensPremium.radiusLG,
                              ),
                            ),
                          );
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
  }

  /// ✏️ Exibe diálogo para editar lugar favorito
  /// 
  /// 📝 FUNCIONALIDADE:
  /// - Mostra diálogo informativo sobre edição
  /// - Placeholder para implementação futura
  /// - Design consistente com tema premium
  /// 
  /// 🚧 DEBUG: Funcionalidade em desenvolvimento - apenas placeholder
  void _showEditFavoriteDialog(BuildContext context, String title) {
    print('✏️ [DEBUG] Abrindo diálogo de edição para: $title'); // Debug log
    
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
                // ✏️ Ícone do cabeçalho com gradiente secundário
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSecondary,
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 📝 Título do diálogo
                Text(
                  '✏️ Editar $title',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // 🚧 Mensagem de desenvolvimento
                Text(
                  '🚧 Funcionalidade de edição será implementada em breve.',
                  style: VelloTokensPremium.bodyMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // ✅ Botão OK
                PremiumButton(
                  text: '✅ OK',
                  variant: ButtonVariant.primary,
                  width: double.infinity,
                  onPressed: () {
                    print('✅ [DEBUG] Fechando diálogo de edição'); // Debug log
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 🗑️ Exibe diálogo de confirmação para remover favorito
  /// 
  /// ⚠️ CARACTERÍSTICAS DO DIÁLOGO:
  /// - Confirma ação destrutiva
  /// - Design com cores de alerta (vermelho)
  /// - Botões de cancelar e confirmar
  /// - Feedback visual após remoção
  /// 
  /// 🚨 DEBUG: Monitore confirmações de remoção para evitar perdas acidentais
  void _showRemoveFavoriteDialog(BuildContext context, String title) {
    print('🗑️ [DEBUG] Abrindo diálogo de remoção para: $title'); // Debug log
    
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
                // 🗑️ Ícone do cabeçalho com gradiente de erro
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceLG),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        VelloTokensPremium.brandPrimaryError,
                        VelloTokensPremiumExtension.darken(VelloTokensPremium.brandPrimaryError, 0.2),
                      ],
                    ),
                    borderRadius: VelloTokensPremium.radiusFull,
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: VelloTokensPremium.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceXL),

                // 🗑️ Título do diálogo
                Text(
                  '🗑️ Remover Favorito',
                  style: VelloTokensPremium.headlineLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: VelloTokensPremium.spaceLG),

                // ⚠️ Mensagem de confirmação
                Text(
                  '⚠️ Tem certeza que deseja remover "$title" dos seus favoritos?',
                  style: VelloTokensPremium.bodyMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: VelloTokensPremium.spaceXXL),

                // 🎛️ Botões de ação
                Row(
                  children: [
                    // ❌ Botão cancelar
                    Expanded(
                      child: PremiumButton(
                        text: '❌ Cancelar',
                        variant: ButtonVariant.outline,
                        onPressed: () {
                          print('❌ [DEBUG] Cancelando remoção de favorito'); // Debug log
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: VelloTokensPremium.spaceMD),
                    // 🗑️ Botão remover
                    Expanded(
                      child: PremiumButton(
                        text: '🗑️ Remover',
                        variant: ButtonVariant.primary,
                        gradient: LinearGradient(
                          colors: [
                            VelloTokensPremium.brandPrimaryError,
                            VelloTokensPremiumExtension.darken(VelloTokensPremium.brandPrimaryError, 0.2),
                          ],
                        ),
                        onPressed: () {
                          print('🗑️ [DEBUG] Confirmando remoção de favorito: $title'); // Debug log
                          Navigator.of(context).pop();
                          
                          // 🔴 Feedback de remoção
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('🗑️ $title removido dos favoritos'),
                              backgroundColor: VelloTokensPremium.brandPrimaryError,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: VelloTokensPremium.radiusLG,
                              ),
                            ),
                          );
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
  }
}