import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../utils/validators.dart';
import '../widgets/brand_logo.dart';
import '../widgets/password_security_widget.dart';
import '../widgets/custom_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  bool _isLoginTab = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = false;
  bool _demoLoading = false;

  late AnimationController _heroAnimController;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;

  late AnimationController _panelAnimController;
  late Animation<Offset> _panelSlide;

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();

  // ── Gradient stops ─────────────────────────────────────────────────────────
  static const _heroTop = Color(0xFF0A0F2C);
  static const _heroMid = Color(0xFF0D1B4B);
  static const _heroBot = Color(0xFF1A2F7A);
  static const _glowColor = Color(0xFF3B82F6);

  @override
  void initState() {
    super.initState();

    _heroAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _heroFade = CurvedAnimation(parent: _heroAnimController, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(begin: const Offset(0, -0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _heroAnimController, curve: Curves.easeOutCubic));

    _panelAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _panelSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _panelAnimController, curve: Curves.easeOutCubic));

    _heroAnimController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _panelAnimController.forward();
    });

    _loadSavedEmail();
    _registerPasswordController.addListener(() {
      if (mounted) setState(() {});
    });
    _registerConfirmPasswordController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadSavedEmail() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final email = await authService.getSavedEmail();
    if (email != null && email.isNotEmpty && mounted) {
      setState(() {
        _loginEmailController.text = email;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _heroAnimController.dispose();
    _panelAnimController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    super.dispose();
  }

  void _switchTab(bool isLogin) => setState(() => _isLoginTab = isLogin);

  // ── Auth handlers ──────────────────────────────────────────────────────────

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    final authService = Provider.of<AuthService>(context, listen: false);
    try {
      await authService.signInWithEmailPassword(
        email: _loginEmailController.text.trim(),
        password: _loginPasswordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;
      // AuthGate's StreamBuilder switches to the app automatically
      _showToast('Welcome back to NutriTrack! 🎉', AppColors.success);
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog('Login Failed', e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _handleRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;
    final authService = Provider.of<AuthService>(context, listen: false);
    try {
      await authService.registerWithEmailPassword(
        email: _registerEmailController.text.trim(),
        password: _registerPasswordController.text,
        displayName: _registerNameController.text.trim(),
      );
      if (!mounted) return;
      // AuthGate's StreamBuilder switches to the app automatically
      _showToast('Account created! Welcome aboard ✨', AppColors.success);
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog('Registration Failed', e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _handleDemoLogin() async {
    setState(() => _demoLoading = true);
    _loginEmailController.text = 'hammad.mehdi@nutritrack.app';
    _loginPasswordController.text = '123456';
    if (!_isLoginTab) _switchTab(true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final authService = Provider.of<AuthService>(context, listen: false);
    try {
      try {
        await authService.signInWithEmailPassword(
          email: _loginEmailController.text.trim(),
          password: _loginPasswordController.text,
          rememberMe: _rememberMe,
        );
      } on AuthFailure {
        // First run: the demo account doesn't exist yet, so create it
        await authService.registerWithEmailPassword(
          email: _loginEmailController.text.trim(),
          password: _loginPasswordController.text,
          displayName: 'Demo User',
        );
      }
      if (mounted) _showToast('Signed in with the demo account', AppColors.success);
    } catch (e) {
      if (mounted) _showErrorDialog('Demo Login Failed', e.toString());
    } finally {
      if (mounted) setState(() => _demoLoading = false);
    }
  }

  void _showToast(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController(text: _loginEmailController.text);
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.lock_reset_rounded, color: AppColors.primary),
          SizedBox(width: 10),
          Text('Reset Password'),
        ]),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
              'Enter your email and we will send a reset link.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: emailCtrl,
              label: 'Email',
              hint: 'user@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.validateEmail,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final auth = Provider.of<AuthService>(context, listen: false);
              try {
                await auth.sendPasswordResetEmail(emailCtrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) _showToast('Reset link sent! Check your inbox.', AppColors.success);
              } catch (e) {
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) _showErrorDialog('Error', e.toString().replaceFirst('Exception: ', ''));
              }
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          const SizedBox(width: 8),
          Flexible(child: Text(title)),
        ]),
        content: Text(message),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ════════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    // The login card is designed as a white sheet on a dark hero, so this
    // screen always uses the light theme, even when the app is in dark mode.
    return Theme(
      data: AppTheme.lightTheme,
      child: Builder(builder: _buildAuthScreen),
    );
  }

  Widget _buildAuthScreen(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Dark hero background ──────────────────────────────────────────
          Container(
            height: size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_heroTop, _heroMid, _heroBot],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ── Decorative glow circles ───────────────────────────────────────
          Positioned(
            top: -60,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _glowColor.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: -80,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            top: 160,
            left: size.width * 0.3,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _glowColor.withValues(alpha: 0.06),
              ),
            ),
          ),

          // ── Full scrollable layout ────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // ── Hero section (dark, fixed height) ────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  child: SlideTransition(
                    position: _heroSlide,
                    child: FadeTransition(
                      opacity: _heroFade,
                      child: _buildHeroSection(),
                    ),
                  ),
                ),

                // ── White panel (expands to fill remaining space) ─────────
                Expanded(
                  child: SlideTransition(
                    position: _panelSlide,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 40,
                            offset: Offset(0, -8),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // drag handle
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),

                            // Tab switcher
                            _buildTabSwitcher(),
                            const SizedBox(height: 24),

                            // Forms
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(opacity: anim, child: child),
                              child: _isLoginTab
                                  ? _buildLoginForm(authService, key: const ValueKey('l'))
                                  : _buildRegisterForm(authService, key: const ValueKey('r')),
                            ),

                            const SizedBox(height: 20),

                            // Divider
                            Row(children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'or use demo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade400,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ]),

                            const SizedBox(height: 16),
                            _buildDemoCard(),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero Section (dark background) ─────────────────────────────────────────

  Widget _buildHeroSection() {
    return Column(
      children: [
        // Logo with glow ring
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _glowColor.withValues(alpha: 0.12),
            border: Border.all(color: _glowColor.withValues(alpha: 0.2), width: 1.5),
          ),
          child: const NutriTrackBrandLogo(
            size: LogoSize.large,
            showText: false,
            isDarkBackground: true,
          ),
        ),
        const SizedBox(height: 16),

        // App name
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            text: 'Nutri',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            children: [
              TextSpan(
                text: 'Track',
                style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Tagline
        const Text(
          'Smart Meal & Nutrition Tracker',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF93C5FD),
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),

        // Academic pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school_rounded, size: 13, color: Color(0xFFBFDBFE)),
              const SizedBox(width: 6),
              Text(
                '${AppConstants.courseName}  •  ${AppConstants.studentName}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFBFDBFE),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Tab Switcher ────────────────────────────────────────────────────────────

  Widget _buildTabSwitcher() {
    return Row(
      children: [
        _buildTab(label: 'Sign In', isActive: _isLoginTab, onTap: () => _switchTab(true)),
        const SizedBox(width: 24),
        _buildTab(label: 'Create Account', isActive: !_isLoginTab, onTap: () => _switchTab(false)),
      ],
    );
  }

  Widget _buildTab({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppColors.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: 16,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
            color: isActive ? AppColors.textPrimaryLight : AppColors.textSecondaryLight,
          ),
          child: Text(label),
        ),
      ),
    );
  }

  // ── Login Form ──────────────────────────────────────────────────────────────

  Widget _buildLoginForm(AuthService authService, {Key? key}) {
    return Form(
      key: _loginFormKey,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Welcome back 👋',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in to continue tracking your nutrition',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
          ),
          const SizedBox(height: 20),

          CustomTextField(
            controller: _loginEmailController,
            label: 'Email',
            hint: 'your.email@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: AppValidators.validateEmail,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _loginPasswordController,
            label: 'Password',
            hint: '••••••••',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            validator: AppValidators.validatePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textSecondaryLight,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 10),

          // Remember Me + Forgot
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: Row(children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (v) => setState(() => _rememberMe = v ?? false),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      activeColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('Remember Me',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight)),
                ]),
              ),
              TextButton(
                onPressed: _showForgotPasswordDialog,
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 36)),
                child: const Text('Forgot Password?',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _buildPrimaryButton(
            label: 'Sign In',
            icon: Icons.arrow_forward_rounded,
            isLoading: authService.isLoading,
            onPressed: _handleLogin,
          ),
        ],
      ),
    );
  }

  // ── Register Form ───────────────────────────────────────────────────────────

  Widget _buildRegisterForm(AuthService authService, {Key? key}) {
    return Form(
      key: _registerFormKey,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Create account ✨',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
          ),
          const SizedBox(height: 4),
          const Text(
            'Start your nutrition journey today',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
          ),
          const SizedBox(height: 20),

          CustomTextField(
            controller: _registerNameController,
            label: 'Full Name',
            hint: 'John Doe',
            prefixIcon: Icons.person_outline_rounded,
            validator: (v) => AppValidators.validateRequired(v, 'Name'),
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _registerEmailController,
            label: 'Email',
            hint: 'your.email@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: AppValidators.validateEmail,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _registerPasswordController,
            label: 'Password',
            hint: 'Min 6 chars, uppercase & number',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            validator: AppValidators.validatePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textSecondaryLight,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _registerConfirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            prefixIcon: Icons.lock_reset_rounded,
            obscureText: _obscureConfirmPassword,
            validator: (v) => AppValidators.validateConfirmPassword(v, _registerPasswordController.text),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textSecondaryLight,
              ),
              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            ),
          ),
          PasswordSecurityWidget(
            password: _registerPasswordController.text,
            confirmPassword: _registerConfirmPasswordController.text,
          ),
          const SizedBox(height: 22),
          _buildPrimaryButton(
            label: 'Create Account',
            icon: Icons.check_rounded,
            isLoading: authService.isLoading,
            onPressed: _handleRegister,
          ),
        ],
      ),
    );
  }

  // ── Primary Button ──────────────────────────────────────────────────────────

  Widget _buildPrimaryButton({
    required String label,
    required IconData icon,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 54,
        decoration: BoxDecoration(
          gradient: isLoading
              ? const LinearGradient(colors: [Color(0xFF93C5FD), Color(0xFF60A5FA)])
              : const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isLoading
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: -4,
                  ),
                ],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(icon, color: Colors.white, size: 18),
                  ],
                ),
        ),
      ),
    );
  }

  // ── Demo Card ────────────────────────────────────────────────────────────────

  Widget _buildDemoCard() {
    return GestureDetector(
      onTap: _demoLoading ? null : _handleDemoLogin,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0A0F2C), Color(0xFF1A2F7A)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D4ED8).withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
              ),
              child: const Icon(Icons.person_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Text(
                      '1-Tap Demo Login',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF93C5FD).withValues(alpha: 0.4), width: 1),
                      ),
                      child: const Text(
                        'DEMO',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFBFDBFE),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    '${AppConstants.studentName}  •  ${AppConstants.courseName}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF93C5FD),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow / loader
            if (_demoLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }
}
