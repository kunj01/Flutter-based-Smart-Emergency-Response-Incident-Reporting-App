import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _fillDemo(String email, String password) {
    _emailCtrl.text = email;
    _passwordCtrl.text = password;
    setState(() => _errorMessage = null);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);
    final error = await context.read<AuthProvider>().login(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
        );
    if (error != null && mounted) {
      setState(() => _errorMessage = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                    child: _buildForm(isLoading),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 52, 24, 44),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF111827)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryAccent.withOpacity(0.25),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryAccent, Color(0xFF6366F1)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryAccent.withOpacity(0.45),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(Icons.shield_rounded,
                color: Colors.white, size: 46),
          )
              .animate()
              .scale(duration: 600.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 400.ms),
          const SizedBox(height: 20),
          Text(
            'Emergency Response',
            style: AppTheme.headingStyle.copyWith(fontSize: 24),
          ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 6),
          Text(
            'Sign in to access incident management',
            style: AppTheme.subtitleStyle.copyWith(fontSize: 13),
            textAlign: TextAlign.center,
          ).animate(delay: 180.ms).fadeIn(duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),

          // Quick login chips
          Text('Quick Demo Login', style: AppTheme.labelStyle)
              .animate(delay: 200.ms)
              .fadeIn(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DemoChip(
                  label: '👤  User Demo',
                  color: AppTheme.primaryAccent,
                  onTap: () =>
                      _fillDemo('user@emergency.com', 'User@123'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DemoChip(
                  label: '🛡️  Admin Demo',
                  color: AppTheme.critical,
                  onTap: () =>
                      _fillDemo('admin@emergency.com', 'Admin@123'),
                ),
              ),
            ],
          ).animate(delay: 260.ms).fadeIn(duration: 300.ms).slideY(begin: 0.08),

          const SizedBox(height: 28),

          Text('Email', style: AppTheme.labelStyle)
              .animate(delay: 300.ms)
              .fadeIn(),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: AppTheme.bodyStyle,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'Enter your email',
              prefixIcon: Icon(Icons.email_outlined, size: 18),
            ),
          ).animate(delay: 340.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05),

          const SizedBox(height: 16),
          Text('Password', style: AppTheme.labelStyle)
              .animate(delay: 380.ms)
              .fadeIn(),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            style: AppTheme.bodyStyle,
            onFieldSubmitted: (_) => _login(),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              return null;
            },
            decoration: InputDecoration(
              hintText: 'Enter your password',
              prefixIcon:
                  const Icon(Icons.lock_outline_rounded, size: 18),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ).animate(delay: 420.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05),

          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.critical.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.critical.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: AppTheme.critical, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: AppTheme.captionStyle
                          .copyWith(color: AppTheme.critical),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 200.ms).shakeX(amount: 4),
          ],

          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : _login,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text('Sign In'),
            ),
          ).animate(delay: 480.ms).fadeIn(duration: 300.ms).slideY(begin: 0.1),

          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                Text('Demo Credentials',
                    style: AppTheme.captionStyle.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                _CredRow(
                    icon: Icons.admin_panel_settings_rounded,
                    color: AppTheme.critical,
                    text: 'admin@emergency.com  /  Admin@123'),
                const SizedBox(height: 6),
                _CredRow(
                    icon: Icons.person_rounded,
                    color: AppTheme.primaryAccent,
                    text: 'user@emergency.com  /  User@123'),
              ],
            ),
          ).animate(delay: 540.ms).fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}

class _DemoChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _DemoChip(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.captionStyle.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _CredRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _CredRow(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: AppTheme.captionStyle.copyWith(fontSize: 11)),
        ),
      ],
    );
  }
}
