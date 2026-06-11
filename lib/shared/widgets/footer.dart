import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Container(
      color: const Color(0xFF0F172A),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: 60),
            child: isMobile ? _buildMobileFooter() : _buildDesktopFooter(),
          ),
          Container(height: 1, margin: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80), color: Colors.white.withOpacity(0.08)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: 24),
            child: isMobile
                ? Column(children: [_buildCopyright(), const SizedBox(height: 12), _buildBottomLinks()])
                : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildCopyright(), _buildBottomLinks()]),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFooter() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildBrandColumn()),
        const SizedBox(width: 60),
        Expanded(child: _buildLinksColumn('Product', ['Features', 'Solutions', 'Pricing', 'Changelog'])),
        Expanded(child: _buildLinksColumn('Company', ['About Us', 'Careers', 'Blog', 'Press'])),
        Expanded(child: _buildLinksColumn('Support', ['Documentation', 'FAQ', 'Contact', 'Status'])),
        Expanded(child: _buildLinksColumn('Legal', ['Privacy Policy', 'Terms of Service', 'Cookie Policy'])),
      ],
    );
  }

  Widget _buildMobileFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBrandColumn(),
        const SizedBox(height: 40),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _buildLinksColumn('Product', ['Features', 'Solutions', 'Pricing'])),
          Expanded(child: _buildLinksColumn('Company', ['About Us', 'Careers', 'Blog'])),
        ]),
        const SizedBox(height: 24),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _buildLinksColumn('Support', ['Documentation', 'FAQ', 'Contact'])),
          Expanded(child: _buildLinksColumn('Legal', ['Privacy', 'Terms', 'Cookies'])),
        ]),
      ],
    );
  }

  Widget _buildBrandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.electric_car_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            RichText(
              text: const TextSpan(children: [
                TextSpan(text: 'EV', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary)),
                TextSpan(text: 'Fleet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300, color: Colors.white)),
                TextSpan(text: ' Pro', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.accent)),
              ]),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'The most comprehensive EV fleet management platform. Monitor, optimize, and scale your electric vehicle operations.',
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14, height: 1.6),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _SocialButton(icon: Icons.language, onTap: () {}),
            const SizedBox(width: 8),
            _SocialButton(icon: Icons.alternate_email, onTap: () {}),
            const SizedBox(width: 8),
            _SocialButton(icon: Icons.link, onTap: () {}),
          ],
        ),
      ],
    );
  }

  Widget _buildLinksColumn(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        const SizedBox(height: 16),
        ...links.map((link) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _FooterLink(label: link),
        )),
      ],
    );
  }

  Widget _buildCopyright() {
    return Text(
      '© 2024 EVFleet Pro. All rights reserved.',
      style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
    );
  }

  Widget _buildBottomLinks() {
    return Row(
      children: [
        _FooterLink(label: 'Privacy'),
        const SizedBox(width: 20),
        _FooterLink(label: 'Terms'),
        const SizedBox(width: 20),
        _FooterLink(label: 'Sitemap'),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  const _FooterLink({required this.label});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: TextStyle(
          color: _hovered ? AppColors.primary : Colors.white.withOpacity(0.4),
          fontSize: 13,
        ),
        child: Text(widget.label),
      ),
    );
  }
}

class _SocialButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SocialButton({required this.icon, required this.onTap});

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: _hovered ? AppColors.primary : Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Icon(widget.icon, color: Colors.white.withOpacity(0.6), size: 16),
        ),
      ),
    );
  }
}
