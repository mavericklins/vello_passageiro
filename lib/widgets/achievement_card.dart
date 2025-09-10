import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import 'common/vello_card.dart';

/// 🏆 Widget de card de conquista reutilizável
/// 🔧 Exibe conquistas do usuário com progresso e status
/// ⚙️ Suporta estados desbloqueado/bloqueado com animações
/// ✅ Design consistente com sistema de tokens premium
class AchievementCard extends StatelessWidget {
  /// 📊 Dados da conquista (mapa com informações)
  final Map<String, dynamic> achievement;
  /// 👆 Callback para interação do usuário com o card
  final VoidCallback? onTap;

  /// 🔧 Construtor do AchievementCard
  const AchievementCard({
    Key? key,
    required this.achievement,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    /// 🎨 Obtém tema atual do contexto
    final theme = Theme.of(context);
    /// 🔓 Verifica se conquista está desbloqueada
    final isUnlocked = achievement['unlocked'] ?? false;
    /// 📈 Obtém progresso atual (0.0 a 1.0)
    final progress = achievement['progress'] ?? 1.0;

    /// 🎯 Retorna card premium com tipo baseado no status
    return VelloCard(
      /// ✅ Card elevado se desbloqueado, padrão se bloqueado
      type: isUnlocked ? VelloCardType.elevated : VelloCardType.standard,
      onTap: onTap,
      /// 📏 Margem bottom padrão do sistema de tokens
      margin: const EdgeInsets.only(bottom: VelloTokensPremium.spaceM),
      child: Padding(
        /// 📏 Padding interno padrão
        padding: const EdgeInsets.all(VelloTokensPremium.spaceL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔝 Linha superior com ícone e informações
            Row(
              children: [
                /// 🎨 Container do ícone com design diferenciado
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceM),
                  decoration: BoxDecoration(
                    /// 🎨 Cor de fundo baseada no status
                    color: isUnlocked
                        ? VelloTokensPremium.success.withOpacity(0.1)  // ✅ Verde se desbloqueado
                        : VelloTokensPremium.gray200,                   // ⚪ Cinza se bloqueado
                    borderRadius: VelloTokensPremium.radiusMedium,
                    /// 🔲 Borda especial para conquistas desbloqueadas
                    border: isUnlocked
                        ? Border.all(
                            color: VelloTokensPremium.success.withOpacity(0.3),
                            width: 2,
                          )
                        : null,
                  ),
                  child: Text(
                    /// 🏆 Ícone da conquista ou emoji padrão
                    achievement['icone'] ?? '🏆',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceM),
                /// 📝 Área de informações da conquista
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🏷️ Linha do título com badge opcional
                      Row(
                        children: [
                          /// 📖 Título da conquista
                          Expanded(
                            child: Text(
                              achievement['titulo'] ?? 'Conquista',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                /// 🎨 Cor baseada no status de desbloqueio
                                color: isUnlocked
                                    ? theme.colorScheme.onSurface      // ✅ Cor normal se desbloqueado
                                    : theme.colorScheme.onSurfaceVariant, // 🔒 Cor acinzentada se bloqueado
                              ),
                            ),
                          ),
                          /// 🏅 Badge "Concluída" apenas se desbloqueado
                          if (isUnlocked)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: VelloTokensPremium.success,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  /// ✅ Ícone de check
                                  Icon(
                                    Icons.check,
                                    color: VelloTokensPremium.white,
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Concluída',
                                    style: TextStyle(
                                      color: VelloTokensPremium.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      /// 📄 Descrição da conquista
                      Text(
                        achievement['descricao'] ?? 'Descrição não disponível',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,    // 📏 Altura da linha para legibilidade
                        ),
                      ),
                      /// 🎯 Badge de pontos XP se disponível
                      if (achievement['pontos'] != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: VelloTokensPremium.brandPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${achievement['pontos']} XP',
                            style: TextStyle(
                              color: VelloTokensPremium.brandPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            /// 📊 Seção de progresso (apenas se não desbloqueado e progresso < 100%)
            if (!isUnlocked && progress < 1.0) ...[
              const SizedBox(height: VelloTokensPremium.spaceM),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 📊 Linha com label e percentual
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progresso',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: VelloTokensPremium.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  /// 📈 Barra de progresso visual
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,                                    // 📊 Valor atual (0.0-1.0)
                      backgroundColor: VelloTokensPremium.gray200,       // 🔘 Cor de fundo
                      valueColor: AlwaysStoppedAnimation<Color>(VelloTokensPremium.brandPrimary), // 🎨 Cor de progresso
                      minHeight: 8,                                      // 📏 Altura da barra
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}