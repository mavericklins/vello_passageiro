import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🏷️ Enums para status de viagem
/// 🔧 Define estados possíveis de uma corrida
enum RideStatus {
  /// ⏳ Aguardando confirmação
  waiting,
  /// 🔍 Procurando motorista
  searching,
  /// ✅ Motorista encontrado
  found,
  /// 🚗 Viagem em andamento
  inProgress,
  /// ✅ Viagem concluída
  completed,
  /// ❌ Viagem cancelada
  cancelled,
}

/// 🏷️ Enums para status do passageiro
/// 🔧 Define estados do usuário na plataforma
enum PassengerStatus {
  /// 🟢 Online e disponível
  online,
  /// 🔴 Offline
  offline,
  /// 🚗 Em viagem
  inRide,
  /// ⏳ Aguardando
  waiting,
}

/// 🏷️ Widget chip para exibir status premium
/// 🔧 Componente reutilizável para estados visuais
/// ⚙️ Suporta diferentes tipos e estilos
/// ✅ Design consistente com tokens premium
class StatusChip extends StatelessWidget {
  /// 🚗 Status da viagem (opcional)
  final RideStatus? rideStatus;
  /// 👤 Status do passageiro (opcional)
  final PassengerStatus? passengerStatus;
  /// 📝 Texto customizado (sobrepõe status)
  final String? text;
  /// 🏷️ Label adicional (prefixo)
  final String? label;
  /// 💰 Valor para exibir (sufixo)
  final String? value;
  /// 🎨 Cor personalizada de texto
  final Color? textColor;
  /// 🎨 Cor personalizada de fundo
  final Color? backgroundColor;
  /// 🎨 Cor personalizada do label
  final Color? labelColor;
  /// 🎨 Cor personalizada do valor
  final Color? valueColor;
  /// 📏 Tamanho da fonte
  final double fontSize;
  /// 📏 Padding interno
  final EdgeInsetsGeometry padding;
  /// 🎯 Callback de tap
  final VoidCallback? onTap;
  /// 🎨 Se deve mostrar ícone indicador
  final bool showIcon;
  /// 📦 Versão compacta do chip
  final bool isCompact;

  /// 🔧 Construtor principal do StatusChip
  const StatusChip({
    Key? key,
    this.rideStatus,
    this.passengerStatus,
    this.text,
    this.label,
    this.value,
    this.textColor,
    this.backgroundColor,
    this.labelColor,
    this.valueColor,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.onTap,
    this.showIcon = true,
    this.isCompact = false,
  }) : super(key: key);

  /// 🚗 Factory para status de viagem
  /// 🔧 Pré-configurado com cores e textos específicos
  factory StatusChip.ride({
    Key? key,
    required RideStatus status,
    VoidCallback? onTap,
    bool isCompact = false,
  }) {
    return StatusChip(
      key: key,
      rideStatus: status,
      onTap: onTap,
      isCompact: isCompact,
    );
  }

  /// 👤 Factory para status de passageiro
  /// 🔧 Pré-configurado para estados do usuário
  factory StatusChip.passenger({
    Key? key,
    required PassengerStatus status,
    VoidCallback? onTap,
    bool isCompact = false,
  }) {
    return StatusChip(
      key: key,
      passengerStatus: status,
      onTap: onTap,
      isCompact: isCompact,
    );
  }

  /// 📝 Factory para texto customizado
  /// 🔧 Chip simples com texto livre
  factory StatusChip.custom({
    Key? key,
    required String text,
    Color? textColor,
    Color? backgroundColor,
    VoidCallback? onTap,
    bool showIcon = false,
    bool isCompact = false,
  }) {
    return StatusChip(
      key: key,
      text: text,
      textColor: textColor,
      backgroundColor: backgroundColor,
      onTap: onTap,
      showIcon: showIcon,
      isCompact: isCompact,
    );
  }

  /// 💰 Factory para exibir valor monetário
  /// 🔧 Formato especial para preços e valores
  factory StatusChip.value({
    Key? key,
    String? label,
    required String value,
    Color? valueColor,
    VoidCallback? onTap,
    bool isCompact = false,
  }) {
    return StatusChip(
      key: key,
      label: label,
      value: value,
      valueColor: valueColor,
      onTap: onTap,
      isCompact: isCompact,
      showIcon: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    /// 💰 Formato especial para label + valor
    if (label != null || value != null) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? theme.colorScheme.surfaceVariant,
            borderRadius: VelloTokensPremium.radiusSmall,
            border: Border.all(
              color: (textColor ?? theme.colorScheme.onSurfaceVariant).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 🏷️ Label (se fornecido)
              if (label != null) ...[
                Text(
                  label!,
                  style: TextStyle(
                    color: labelColor ?? textColor.withOpacity(0.7),
                    fontSize: fontSize - 1,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (value != null) const SizedBox(width: 4),
              ],
              /// 💰 Valor (se fornecido)
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    color: valueColor ?? textColor,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    /// 📝 Formato simples com texto/status
    final displayText = text ?? label ?? _getStatusText();
    final colors = _getStatusColors();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: colors?['background'] ?? backgroundColor,
          borderRadius: VelloTokensPremium.radiusSmall,
          border: Border.all(
            color: (colors?['border'] ?? textColor).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🟢 Indicador visual se habilitado
            if (showIcon && !isCompact && _hasStatus()) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors?['indicator'] ?? textColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            /// 📝 Texto do status
            Text(
              displayText,
              style: TextStyle(
                color: colors?['text'] ?? textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ❓ Verifica se tem status definido
  /// 🔧 Helper para lógica condicional
  bool _hasStatus() {
    return rideStatus != null || passengerStatus != null;
  }

  /// 🎨 Obtém mapa de cores baseado no status
  /// 🔧 Cores específicas para cada estado
  Map<String, Color>? _getStatusColors() {
    if (rideStatus != null) {
      return _getRideStatusColors();
    }
    if (passengerStatus != null) {
      return _getPassengerStatusColors();
    }
    return null;
  }

  /// 🚗 Cores para status de viagem
  /// 🎨 Paleta específica para estados da corrida
  Map<String, Color> _getRideStatusColors() {
    switch (rideStatus!) {
      case RideStatus.waiting:
        return {
          'background': VelloTokensPremium.info.withOpacity(0.1),
          'border': VelloTokensPremium.info,
          'text': VelloTokensPremium.info,
          'indicator': VelloTokensPremium.info,
        };
      case RideStatus.searching:
        return {
          'background': VelloTokensPremium.warning.withOpacity(0.1),
          'border': VelloTokensPremium.warning,
          'text': VelloTokensPremium.warning,
          'indicator': VelloTokensPremium.warning,
        };
      case RideStatus.found:
      case RideStatus.inProgress:
        return {
          'background': VelloTokensPremium.success.withOpacity(0.1),
          'border': VelloTokensPremium.success,
          'text': VelloTokensPremium.success,
          'indicator': VelloTokensPremium.success,
        };
      case RideStatus.completed:
        return {
          'background': VelloTokensPremium.success.withOpacity(0.1),
          'border': VelloTokensPremium.success,
          'text': VelloTokensPremium.success,
          'indicator': VelloTokensPremium.success,
        };
      case RideStatus.cancelled:
        return {
          'background': VelloTokensPremium.danger.withOpacity(0.1),
          'border': VelloTokensPremium.danger,
          'text': VelloTokensPremium.danger,
          'indicator': VelloTokensPremium.danger,
        };
    }
  }

  /// 👤 Cores para status de passageiro
  /// 🎨 Paleta específica para estados do usuário
  Map<String, Color> _getPassengerStatusColors() {
    switch (passengerStatus!) {
      case PassengerStatus.online:
        return {
          'background': VelloTokensPremium.success.withOpacity(0.1),
          'border': VelloTokensPremium.success,
          'text': VelloTokensPremium.success,
          'indicator': VelloTokensPremium.success,
        };
      case PassengerStatus.offline:
        return {
          'background': VelloTokensPremium.gray300.withOpacity(0.3),
          'border': VelloTokensPremium.gray400,
          'text': VelloTokensPremium.textSecondary,
          'indicator': VelloTokensPremium.gray400,
        };
      case PassengerStatus.inRide:
        return {
          'background': VelloTokensPremium.brandPrimary.withOpacity(0.1),
          'border': VelloTokensPremium.brandPrimary,
          'text': VelloTokensPremium.brandPrimary,
          'indicator': VelloTokensPremium.brandPrimary,
        };
      case PassengerStatus.waiting:
        return {
          'background': VelloTokensPremium.info.withOpacity(0.1),
          'border': VelloTokensPremium.info,
          'text': VelloTokensPremium.info,
          'indicator': VelloTokensPremium.info,
        };
    }
  }

  /// 📝 Obtém texto baseado no status
  /// 🔧 Textos em português para cada estado
  String _getStatusText() {
    if (rideStatus != null) {
      switch (rideStatus!) {
        case RideStatus.waiting:
          return 'Aguardando';
        case RideStatus.searching:
          return 'Buscando Motorista';
        case RideStatus.found:
          return 'Motorista Encontrado';
        case RideStatus.inProgress:
          return 'Em Viagem';
        case RideStatus.completed:
          return 'Concluída';
        case RideStatus.cancelled:
          return 'Cancelada';
      }
    }

    if (passengerStatus != null) {
      switch (passengerStatus!) {
        case PassengerStatus.online:
          return 'Online';
        case PassengerStatus.offline:
          return 'Offline';
        case PassengerStatus.inRide:
          return 'Em Viagem';
        case PassengerStatus.waiting:
          return 'Aguardando';
      }
    }

    return '';
  }
}

/// 📋 Widget premium para exibir múltiplos status
/// 🔧 Grupo de chips para diferentes estados
/// ⚙️ Suporta layout horizontal e vertical
class StatusChipGroup extends StatelessWidget {
  /// 🚗 Lista de status de viagem
  final List<RideStatus> rideStatuses;
  /// 👤 Lista de status de passageiro
  final List<PassengerStatus> passengerStatuses;
  /// 📦 Versão compacta dos chips
  final bool isCompact;
  /// 📐 Direção do layout (horizontal/vertical)
  final Axis direction;
  /// 📏 Espaçamento entre chips
  final double spacing;
  /// 🎯 Callback para tap em status de viagem
  final Function(RideStatus)? onRideStatusTap;
  /// 🎯 Callback para tap em status de passageiro
  final Function(PassengerStatus)? onPassengerStatusTap;

  /// 🔧 Construtor do StatusChipGroup
  const StatusChipGroup({
    Key? key,
    this.rideStatuses = const [],
    this.passengerStatuses = const [],
    this.isCompact = false,
    this.direction = Axis.horizontal,
    this.spacing = VelloTokensPremium.spaceS,
    this.onRideStatusTap,
    this.onPassengerStatusTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = [];

    /// 🚗 Adiciona chips de status de viagem
    for (final status in rideStatuses) {
      chips.add(
        StatusChip(
          rideStatus: status,
          isCompact: isCompact,
          onTap: onRideStatusTap != null ? () => onRideStatusTap!(status) : null,
        ),
      );
    }

    /// 👤 Adiciona chips de status de passageiro
    for (final status in passengerStatuses) {
      chips.add(
        StatusChip(
          passengerStatus: status,
          isCompact: isCompact,
          onTap: onPassengerStatusTap != null ? () => onPassengerStatusTap!(status) : null,
        ),
      );
    }

    /// 📐 Layout horizontal com wrap
    if (direction == Axis.horizontal) {
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: chips,
      );
    }

    /// 📐 Layout vertical
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: chips.map((chip) => 
        Padding(
          padding: EdgeInsets.only(bottom: spacing),
          child: chip,
        ),
      ).toList(),
    );
  }
}

/// 🏷️ Badge numérico premium para contadores
/// 🔧 Componente para exibir números com destaque
/// ⚙️ Usado em notificações, contadores, etc.
class VelloBadge extends StatelessWidget {
  /// 🔢 Valor numérico a ser exibido
  final int count;
  /// 🎨 Cor de fundo personalizada
  final Color? backgroundColor;
  /// 🎨 Cor do texto personalizada
  final Color? textColor;
  /// 📏 Tamanho do badge
  final double? size;

  /// 🔧 Construtor do VelloBadge
  const VelloBadge({
    Key? key,
    required this.count,
    this.backgroundColor,
    this.textColor,
    this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeSize = size ?? 20;

    /// 👻 Badge invisível se count = 0
    if (count == 0) return const SizedBox.shrink();

    return Container(
      constraints: BoxConstraints(
        minWidth: badgeSize,
        minHeight: badgeSize,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor ?? VelloTokensPremium.danger,
        borderRadius: BorderRadius.circular(badgeSize / 2),
        boxShadow: VelloTokensPremium.elevationLow,
      ),
      child: Center(
        child: Text(
          /// 🔢 Limita exibição a 99+ para valores altos
          count > 99 ? '99+' : count.toString(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: textColor ?? VelloTokensPremium.white,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// 🏷️ Enum para tipos de StatusChip (para extensibilidade futura)
/// 🔧 Categorização de tipos de chip
enum StatusChipType {
  /// ✅ Sucesso/positivo
  success,
  /// ⚠️ Aviso/atenção
  warning,
  /// ❌ Erro/negativo
  error,
  /// ℹ️ Informação/neutro
  info,
}

/// 📏 Enum para tamanhos de StatusChip
/// 🔧 Variações de tamanho pré-definidas
enum StatusChipSize {
  /// 📦 Tamanho pequeno
  small,
  /// 📋 Tamanho médio (padrão)
  medium,
  /// 📄 Tamanho grande
  large,
}