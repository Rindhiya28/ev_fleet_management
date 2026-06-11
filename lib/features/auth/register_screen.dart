import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/auth_service.dart';
import 'widgets/auth_background.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  String _selectedRole = 'Admin';
  String? _errorMsg;
  final roles = ['Admin', 'Driver'];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _companyCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      setState(() => _errorMsg = 'Please agree to the Terms of Service');
      return;
    }
    setState(() { _isLoading = true; _errorMsg = null; });
    await Future.delayed(const Duration(seconds: 1));

    final error = AuthService.instance.register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      company: _companyCtrl.text.trim(),
      role: _selectedRole,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      setState(() => _errorMsg = error);
      return;
    }

    if (mounted) _showSuccessDialog();
  }

  void _showSuccessDialog() {
  showDialog(
    context: context,
    barrierColor: Colors.black38,
    builder: (ctx) {
      final isMobile = MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(
          horizontal: isMobile ? 40 : 320, // much narrower on desktop
          vertical: 24,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52, height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.accentGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 12),
              const Text(
                'Account Created!',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Welcome to EVFleet Pro, ${_firstNameCtrl.text}!\nCheck your email to verify your account.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.go(AppConstants.loginRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Go to Sign In',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
    return Scaffold(
      backgroundColor: Colors.white,
      body: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: const AuthBackground(
            title: 'Join EVFleet Pro\nToday',
            subtitle: 'Create your account and start managing your electric vehicle fleet with enterprise-grade tools.',
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            color: Colors.white,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _buildForm(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Stack(
      children: [
        const AuthBackground(title: 'Create Account', subtitle: 'Join EVFleet Pro free'),
        DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.65,
          maxChildSize: 0.98,
          builder: (context, sc) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(controller: sc, padding: const EdgeInsets.all(28), child: _buildForm()),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back
          GestureDetector(
            onTap: () => context.go(AppConstants.homeRoute),
            child: Row(children: const [
              Icon(Icons.arrow_back_rounded, color: AppColors.textMuted, size: 16),
              SizedBox(width: 6),
              Text('Back to home', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create Account', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                Text('Free forever — no credit card needed', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ]),
          const SizedBox(height: 28),
          // Role selector
          const Text('I want to register as', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(
            children: roles.map((role) {
              final isSelected = _selectedRole == role;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: role != roles.last ? 10 : 0),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedRole = role),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primarySurface : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.borderColor, width: isSelected ? 1.5 : 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.sectionAlt,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              role == 'Admin' ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                              color: isSelected ? Colors.white : AppColors.textMuted, size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(role, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.textSecondary, fontWeight: FontWeight.w700, fontSize: 13)),
                                Text(role == 'Admin' ? 'Manage fleet' : 'Drive & report', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                              ],
                            ),
                          ),
                          if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _buildField(ctrl: _firstNameCtrl, label: 'First Name', hint: 'John', icon: Icons.person_outline_rounded, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
            const SizedBox(width: 12),
            Expanded(child: _buildField(ctrl: _lastNameCtrl, label: 'Last Name', hint: 'Doe', icon: Icons.person_outline_rounded, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
          ]),
          const SizedBox(height: 14),
          _buildField(ctrl: _emailCtrl, label: 'Work Email', hint: 'john@company.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) {
            if (v == null || v.isEmpty) return 'Email is required';
            if (!v.contains('@')) return 'Enter a valid email';
            return null;
          }),
          const SizedBox(height: 14),
          _buildField(ctrl: _companyCtrl, label: 'Company Name', hint: 'Your company', icon: Icons.business_rounded, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
          const SizedBox(height: 14),
          _buildField(
            ctrl: _passwordCtrl, label: 'Password', hint: '••••••••', icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword, onPasswordToggle: () => setState(() => _obscurePassword = !_obscurePassword),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) return 'Minimum 8 characters';
              return null;
            },
          ),
          const SizedBox(height: 14),
          _buildField(
            ctrl: _confirmPasswordCtrl, label: 'Confirm Password', hint: '••••••••', icon: Icons.lock_outline_rounded,
            obscureText: _obscureConfirm, onPasswordToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm password';
              if (v != _passwordCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 14),
          _buildPasswordStrength(),
          const SizedBox(height: 16),
          // Terms
          GestureDetector(
            onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 18, height: 18,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: _agreeToTerms ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: _agreeToTerms ? AppColors.primary : AppColors.borderColor, width: 1.5),
                  ),
                  child: _agreeToTerms ? const Icon(Icons.check_rounded, color: Colors.white, size: 12) : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 13, height: 1.4),
                      children: [
                        TextSpan(text: 'I agree to the ', style: TextStyle(color: AppColors.textSecondary)),
                        TextSpan(text: 'Terms of Service', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                        TextSpan(text: ' and ', style: TextStyle(color: AppColors.textSecondary)),
                        TextSpan(text: 'Privacy Policy', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_errorMsg != null) Container(
            margin: const EdgeInsets.only(bottom: 12, top: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(_errorMsg!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
            ]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Create Free Account', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14),
                children: [
                  const TextSpan(text: 'Already have an account? ', style: TextStyle(color: AppColors.textMuted)),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () => context.go(AppConstants.loginRoute),
                      child: const Text('Sign in', style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildPasswordStrength() {
    final p = _passwordCtrl.text;
    if (p.isEmpty) return const SizedBox.shrink();
    int strength = 0;
    if (p.length >= 8) strength++;
    if (p.contains(RegExp(r'[A-Z]'))) strength++;
    if (p.contains(RegExp(r'[0-9]'))) strength++;
    if (p.contains(RegExp(r'[!@#$%^&*]'))) strength++;
    final colors = [AppColors.error, AppColors.warning, AppColors.info, AppColors.accentGreen];
    final labels = ['Weak', 'Fair', 'Good', 'Strong'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (i) => Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
              decoration: BoxDecoration(
                color: i < strength ? colors[strength - 1] : AppColors.borderColor,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          )),
        ),
        const SizedBox(height: 4),
        if (strength > 0)
          Text('Password strength: ${labels[strength - 1]}', style: TextStyle(color: colors[strength - 1], fontSize: 11)),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    VoidCallback? onPasswordToggle,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            prefixIcon: Icon(icon, color: AppColors.textMuted, size: 18),
            suffixIcon: onPasswordToggle != null
                ? IconButton(
                    icon: Icon(obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textMuted, size: 18),
                    onPressed: onPasswordToggle,
                  )
                : null,
            filled: true,
            fillColor: AppColors.sectionAlt,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error)),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
            errorStyle: const TextStyle(color: AppColors.error, fontSize: 11),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
