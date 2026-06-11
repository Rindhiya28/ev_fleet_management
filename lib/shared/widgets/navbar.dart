import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

class AppNavbar extends StatefulWidget implements PreferredSizeWidget {
  final bool isTransparent;
  final VoidCallback? onMenuTap;

  /// Scroll callbacks for each nav section. If null, navbar renders without scroll links.
  final VoidCallback? onFeaturesTap;
  final VoidCallback? onSolutionsTap;
  final VoidCallback? onAboutTap;
  final VoidCallback? onFaqTap;

  const AppNavbar({
    super.key,
    this.isTransparent = false,
    this.onMenuTap,
    this.onFeaturesTap,
    this.onSolutionsTap,
    this.onAboutTap,
    this.onFaqTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  State<AppNavbar> createState() => _AppNavbarState();
}

class _AppNavbarState extends State<AppNavbar> {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;

    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderColor, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : 60,
        ),
        child: Row(
          children: [
            _buildLogo(context),
            const Spacer(),
            if (!isMobile) ...[
              _NavLink(label: 'Features', onTap: widget.onFeaturesTap ?? () {}),
              _NavLink(label: 'Solutions', onTap: widget.onSolutionsTap ?? () {}),
              _NavLink(label: 'About', onTap: widget.onAboutTap ?? () {}),
              _NavLink(label: 'FAQ', onTap: widget.onFaqTap ?? () {}),
              const SizedBox(width: 16),
            ],
            if (!isMobile) ...[
              _buildLoginBtn(context),
              const SizedBox(width: 12),
              _buildGetStartedBtn(context),
            ] else ...[
              IconButton(
                icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
                onPressed: widget.onMenuTap,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppConstants.homeRoute),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.electric_car_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'EV',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary),
                ),
                TextSpan(
                  text: 'Fleet',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
                ),
                TextSpan(
                  text: ' Pro',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginBtn(BuildContext context) {
    return TextButton(
      onPressed: () => context.go(AppConstants.loginRoute),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          side: const BorderSide(color: AppColors.borderColor),
        ),
      ),
      child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
    );
  }

  Widget _buildGetStartedBtn(BuildContext context) {
    return ElevatedButton(
      onPressed: () => context.go(AppConstants.registerRoute),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        ),
      ),
      child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink({required this.label, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: _hovered ? AppColors.primary : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
