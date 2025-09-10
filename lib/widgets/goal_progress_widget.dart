import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';

/// 🎯 Widget para exibir progresso de metas/objetivos
/// 🔧 Componente visual para acompanhar evolução do usuário
/// ⚙️ Suporta diferentes tipos de progresso e animações
/// ✅ Design consistente com sistema de tokens premium
class GoalProgressWidget extends StatefulWidget {
  /// 🏷️ Título da meta/objetivo
  final String title;
  /// 📊 Valor atual do progresso
  final double currentValue;
  /// 🎯 Valor alvo da meta
  final double targetValue;
  /// 🎨 Cor da barra de progresso (opcional)
  final Color? progressColor;
  /// 🎨 Cor de fundo da barra (opcional)
  final Color? backgroundColor;
  /// 📏 Altura da barra de progresso
  final double barHeight;
  /// 🔢 Se deve mostrar percentual
  final bool showPercentage;
  /// 🔢 Se deve mostrar valores numéricos
  final bool showValues;
  /// 🎭 Se deve animar o progresso
  final bool animated;
  /// 📋 Descrição adicional (opcional)
  final String? subtitle;
  /// 🎨 Ícone da meta (opcional)
  final IconData? icon;

  /// 🔧 Construtor do GoalProgressWidget
  const GoalProgressWidget({
    Key? key,
    required this.title,
    required this.currentValue,
    required this.targetValue,
    this.progressColor,
    this.backgroundColor,
    this.barHeight = 8.0,
    this.showPercentage = true,
    this.showValues = false,
    this.animated = true,
    this.subtitle,
    this.icon,
  }) : super(key: key);

  @override
  State<GoalProgressWidget> createState() => _GoalProgressWidgetState();
}

/// 🔧 Estado interno do widget de progresso de metas
class _GoalProgressWidgetState extends State<GoalProgressWidget>
    with SingleTickerProviderStateMixin {
  /// 🎭 Controlador de animação
  late AnimationController _animationController;
  /// 📈 Animação do progresso
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    /// 🎭 Inicializa controlador de animação
    _animationController = AnimationController(
      duration: VelloTokensPremium.animationMedium, // ⏱️ Duração média
      vsync: this,
    );

    /// 📈 Configura animação de progresso com curva suave
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: _calculateProgress(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic, // 🎨 Curva suave
    ));

    /// ▶️ Inicia animação se habilitada
    if (widget.animated) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(GoalProgressWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    /// 🔄 Atualiza animação quando valores mudam
    if (oldWidget.currentValue != widget.currentValue ||
        oldWidget.targetValue != widget.targetValue) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: _calculateProgress(),
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ));

      /// 🔄 Reinicia animação
      _animationController.reset();
      if (widget.animated) {
        _animationController.forward();
      }
    }
  }

  @override
  void dispose() {
    /// 🧹 Limpeza do controlador
    _animationController.dispose();
    super.dispose();
  }

  /// 🧮 Calcula progresso como percentual (0.0 a 1.0)
  /// 🔧 Garante que não ultrapasse 1.0 (100%)
  double _calculateProgress() {
    if (widget.targetValue <= 0) return 0.0;
    final progress = widget.currentValue / widget.targetValue;
    return progress.clamp(0.0, 1.0); // 🔒 Limita entre 0% e 100%
  }

  /// 📊 Calcula percentual para exibição
  /// 🔢 Retorna valor inteiro de 0 a 100
  int _getPercentage() {
    return (_calculateProgress() * 100).round();
  }

  /// 🎨 Obtém cor da barra de progresso
  /// 🔧 Usa cor fornecida ou cor primária do tema
  Color _getProgressColor(BuildContext context) {
    return widget.progressColor ?? 
           VelloTokensPremium.brandPrimary;
  }

  /// 🎨 Obtém cor de fundo da barra
  /// 🔧 Usa cor fornecida ou cinza padrão
  Color _getBackgroundColor(BuildContext context) {
    return widget.backgroundColor ?? 
           VelloTokensPremium.gray200;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      /// 📏 Padding padrão do sistema de tokens
      padding: const EdgeInsets.all(VelloTokensPremium.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔝 Linha superior com ícone, título e progresso
          Row(
            children: [
              /// 🎨 Ícone da meta (se fornecido)
              if (widget.icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(VelloTokensPremium.spaceS),
                  decoration: BoxDecoration(
                    color: _getProgressColor(context).withOpacity(0.1),
                    borderRadius: VelloTokensPremium.radiusSmall,
                  ),
                  child: Icon(
                    widget.icon,
                    color: _getProgressColor(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: VelloTokensPremium.spaceM),
              ],

              /// 📝 Título da meta
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),

              /// 📊 Percentual ou valores
              if (widget.showPercentage || widget.showValues) ...[
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    /// 📊 Exibe percentual se habilitado
                    if (widget.showPercentage) {
                      final percentage = (_progressAnimation.value * 100).round();
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: VelloTokensPremium.spaceS,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getProgressColor(context).withOpacity(0.1),
                          borderRadius: VelloTokensPremium.radiusSmall,
                        ),
                        child: Text(
                          '$percentage%',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: _getProgressColor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }

                    /// 🔢 Exibe valores atual/meta se habilitado
                    if (widget.showValues) {
                      final current = (widget.currentValue * _progressAnimation.value).round();
                      return Text(
                        '$current/${widget.targetValue.round()}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ],
          ),

          /// 📋 Subtítulo (se fornecido)
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: VelloTokensPremium.spaceM),

          /// 📊 Barra de progresso animada
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return Column(
                children: [
                  /// 📈 Container da barra de progresso
                  Container(
                    width: double.infinity,
                    height: widget.barHeight,
                    decoration: BoxDecoration(
                      color: _getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(widget.barHeight / 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(widget.barHeight / 2),
                      child: LinearProgressIndicator(
                        value: widget.animated 
                            ? _progressAnimation.value 
                            : _calculateProgress(),
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getProgressColor(context),
                        ),
                        minHeight: widget.barHeight,
                      ),
                    ),
                  ),

                  /// 📊 Linha com valores detalhados (se habilitado)
                  if (widget.showValues) ...[
                    const SizedBox(height: VelloTokensPremium.spaceS),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${widget.targetValue.round()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}