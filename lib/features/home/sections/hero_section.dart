import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _floatController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
    final size = MediaQuery.of(context).size;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF0F4FF),
            Color(0xFFE8F0FF),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Decorative background circles
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Rotating ring decoration
          Positioned(
            top: size.height * 0.1,
            right: 60,
            child: AnimatedBuilder(
              animation: _rotateController,
              builder: (context, child) => Transform.rotate(
                angle: _rotateController.value * 2 * math.pi,
                child: child,
              ),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.08),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),

          // Main content
          Padding(
            padding: EdgeInsets.only(
              top: isMobile ? 100 : 0,
              left: isMobile ? 24 : 80,
              right: isMobile ? 24 : 80,
              bottom: 60,
            ),
            child: isMobile
                ? _buildMobileLayout(context, size)
                : _buildDesktopLayout(context, size),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, Size size) {
    return SizedBox(
      height: size.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left content
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBadge(),
                const SizedBox(height: 28),
                _buildHeadline(),
                const SizedBox(height: 24),
                _buildSubheadline(),
                const SizedBox(height: 40),
                _buildCTAButtons(context),
                const SizedBox(height: 52),
              ],
            ),
          ),
          const SizedBox(width: 40),
          // Right — Car Image
          Expanded(
            flex: 5,
            child: _buildCarVisual(),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, Size size) {
    return Column(
      children: [
        const SizedBox(height: 20),
        _buildBadge(),
        const SizedBox(height: 20),
        _buildHeadline(),
        const SizedBox(height: 20),
        _buildSubheadline(),
        const SizedBox(height: 32),
        _buildCTAButtons(context),
        const SizedBox(height: 40),
        _buildCarVisual(),
        const SizedBox(height: 32),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.accentGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'AI-Powered Fleet Analytics',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0);
  }

  Widget _buildHeadline() {
    final isMobile = MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Where Electric',
          style: TextStyle(
            fontSize: isMobile ? 34 : 56,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            height: 1.1,
            letterSpacing: -1.5,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
          child: Text(
            'Vehicle Freedom',
            style: TextStyle(
              fontSize: isMobile ? 34 : 56,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -1.5,
            ),
          ),
        ),
        Text(
          'Meets Smart Control',
          style: TextStyle(
            fontSize: isMobile ? 34 : 56,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            height: 1.1,
            letterSpacing: -1.5,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 800.ms, delay: 200.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildSubheadline() {
    return const Text(
      'Monitor battery health and reduce operational costs with our comprehensive EV fleet management platform.',
      style: TextStyle(
        fontSize: 16,
        color: AppColors.textSecondary,
        height: 1.7,
      ),
    ).animate().fadeIn(duration: 800.ms, delay: 400.ms);
  }

  Widget _buildCTAButtons(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        ElevatedButton(
          onPressed: () => context.go(AppConstants.registerRoute),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            ),
            shadowColor: AppColors.primary.withOpacity(0.3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text('Get Started Free', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 800.ms, delay: 600.ms).slideY(begin: 0.3, end: 0);
  }

  // ── Car Visual ──
  Widget _buildCarVisual() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final float = math.sin(_floatController.value * math.pi) * 10;
        return Transform.translate(
          offset: Offset(0, float),
          child: child,
        );
      },
      child: _carCard(),
    ).animate().fadeIn(duration: 1000.ms, delay: 300.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _carCard() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Glowing platform under car
        Positioned(
          bottom: 0,
          child: Container(
            width: 400,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 50,
                  spreadRadius: 15,
                ),
              ],
            ),
          ),
        ),

        // Car image
        _CarImageWidget(),

        // Floating info badges
        Positioned(
          top: 30,
          right: 20,
          child: _FloatingBadge(
            icon: Icons.battery_charging_full_rounded,
            label: '87% Battery',
            color: AppColors.accentGreen,
          ),
        ),
        Positioned(
          bottom: 60,
          left: 10,
          child: _FloatingBadge(
            icon: Icons.speed_rounded,
            label: '72 km/h',
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

// ── Car Image Widget ──
class _CarImageWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cyan/blue glow behind car to match the photo's lighting
          Container(
            width: 420,
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(200),
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF00BCD4).withOpacity(0.15),
                  AppColors.primary.withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Actual EV car photo
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/car.png',
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image not found
                return Container(
                  height: 260,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withOpacity(0.1),
                        AppColors.accent.withOpacity(0.05),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.electric_car_rounded, size: 80, color: AppColors.primary),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Floating Badge ──
class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FloatingBadge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .shimmer(duration: 3000.ms, color: color.withOpacity(0.1));
  }
}