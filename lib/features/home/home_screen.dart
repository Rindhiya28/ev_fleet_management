import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../shared/widgets/navbar.dart';
import '../../shared/widgets/footer.dart';
import 'sections/hero_section.dart';
import 'sections/brands_section.dart';
import 'sections/features_section.dart';
import 'sections/about_section.dart';
import 'sections/stats_section.dart';
import 'sections/how_it_works_section.dart';
import 'sections/testimonials_section.dart';
import 'sections/cta_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  // GlobalKeys for each section so we can scroll to them
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _solutionsKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 400 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (_scrollController.offset <= 400 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: false,
      appBar: AppNavbar(
        onMenuTap: () => _showMobileMenu(context),
        onFeaturesTap: () => _scrollToKey(_featuresKey),
        onSolutionsTap: () => _scrollToKey(_solutionsKey),
        onAboutTap: () => _scrollToKey(_aboutKey),
        onFaqTap: () => _scrollToKey(_faqKey),
      ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              backgroundColor: AppColors.primary,
              onPressed: () => _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              ),
              child: const Icon(Icons.keyboard_arrow_up_rounded, color: Colors.white),
            )
          : null,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            const HeroSection(),
            const BrandsSection(),
            FeaturesSection(key: _featuresKey),
            AboutSection(key: _aboutKey),
            const StatsSection(),
            HowItWorksSection(key: _solutionsKey),
            const TestimonialsSection(),
            CtaSection(key: _faqKey),
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderColor,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 24),
            _MobileMenuItem(
              label: 'Features',
              icon: Icons.star_rounded,
              onTap: () { Navigator.pop(ctx); _scrollToKey(_featuresKey); },
            ),
            _MobileMenuItem(
              label: 'Solutions',
              icon: Icons.lightbulb_rounded,
              onTap: () { Navigator.pop(ctx); _scrollToKey(_solutionsKey); },
            ),
            _MobileMenuItem(
              label: 'About',
              icon: Icons.info_rounded,
              onTap: () { Navigator.pop(ctx); _scrollToKey(_aboutKey); },
            ),
            _MobileMenuItem(
              label: 'FAQ',
              icon: Icons.help_rounded,
              onTap: () { Navigator.pop(ctx); _scrollToKey(_faqKey); },
            ),
            const Divider(color: AppColors.borderColor),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () { Navigator.pop(ctx); context.go(AppConstants.loginRoute); },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () { Navigator.pop(ctx); context.go(AppConstants.registerRoute); },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Get Started Free', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _MobileMenuItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _MobileMenuItem({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 20),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 14),
      onTap: onTap,
    );
  }
}
