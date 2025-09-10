import 'package:flutter/material.dart';
import '../../theme/vello_tokens_premium.dart';
import 'glass_container.dart';

/// Banner de boas-vindas premium com design moderno
class PremiumWelcomeBanner extends StatefulWidget {
  final String userName;
  final VoidCallback? onTap;

  const PremiumWelcomeBanner({
    Key? key, 
    required this.userName,
    this.onTap,
  }) : super(key: key);

  @override
  State<PremiumWelcomeBanner> createState() => _PremiumWelcomeBannerState();
}

class _PremiumWelcomeBannerState extends State<PremiumWelcomeBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              margin: const EdgeInsets.all(VelloTokensPremium.spaceLG),
              child: GestureDetector(
                onTap: widget.onTap,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: VelloTokensPremium.gradientSunset,
                    borderRadius: VelloTokensPremium.radiusXL,
                    boxShadow: VelloTokensPremium.shadowBrandPrimary,
                  ),
                  child: ClipRRect(
                    borderRadius: VelloTokensPremium.radiusXL,
                    child: Stack(
                      children: [
                        // Background com padrão geométrico sutil
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  VelloTokensPremium.white.withOpacity(0.1),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),
                        
                        // Conteúdo principal
                        Padding(
                          padding: const EdgeInsets.all(VelloTokensPremium.spaceXXL),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Saudação personalizada
                                    Text(
                                      _getGreeting(),
                                      style: VelloTokensPremium.bodyMedium.copyWith(
                                        color: VelloTokensPremium.white.withOpacity(0.9),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: VelloTokensPremium.spaceXS),
                                    
                                    // Nome do usuário
                                    Text(
                                      widget.userName,
                                      style: VelloTokensPremium.displayMedium.copyWith(
                                        color: VelloTokensPremium.white,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: VelloTokensPremium.spaceSM),
                                    
                                    // Chamada para ação
                                    Text(
                                      'Para onde vamos hoje?',
                                      style: VelloTokensPremium.bodyLarge.copyWith(
                                        color: VelloTokensPremium.white.withOpacity(0.85),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(width: VelloTokensPremium.spaceLG),
                              
                              // Ícone premium com animação
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: const Duration(milliseconds: 1200),
                                curve: Curves.elasticOut,
                                builder: (context, value, child) {
                                  return Transform.scale(
                                    scale: value,
                                    child: Transform.rotate(
                                      angle: (1 - value) * 0.5,
                                      child: Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          color: VelloTokensPremium.white.withOpacity(0.2),
                                          borderRadius: VelloTokensPremium.radiusLG,
                                          border: Border.all(
                                            color: VelloTokensPremium.white.withOpacity(0.3),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: VelloTokensPremium.black.withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.navigation,
                                          color: VelloTokensPremium.white,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        
                        // Overlay de toque
                        Positioned.fill(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: widget.onTap,
                              borderRadius: VelloTokensPremium.radiusXL,
                              splashColor: VelloTokensPremium.white.withOpacity(0.1),
                              highlightColor: VelloTokensPremium.white.withOpacity(0.05),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    
    if (hour >= 5 && hour < 12) {
      return 'Bom dia';
    } else if (hour >= 12 && hour < 18) {
      return 'Boa tarde';
    } else {
      return 'Boa noite';
    }
  }
}