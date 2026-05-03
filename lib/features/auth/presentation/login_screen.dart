// lib/features/auth/presentation/login_screen.dart
// DragonFist — Login screen with role segmented control and forgot password.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  int _selectedRole = 0; // 0 = Student, 1 = Teacher/Admin

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final notifier = ref.read(authNotifierProvider.notifier);
    final role = await notifier.signIn(_emailCtrl.text, _passCtrl.text);

    if (!mounted) return;

    if (role == null) {
      final error = ref.read(authNotifierProvider).error?.toString() ??
          'Sign-in failed. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.replaceAll('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Role guard
    final expectedRole = _selectedRole == 0 ? 'student' : 'teacher';
    if (role != expectedRole) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'This account is not a ${expectedRole == 'student' ? 'Student' : 'Teacher/Admin'} account.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (role == 'teacher') {
      context.goNamed(RouteNames.teacherShell);
    } else {
      context.goNamed(RouteNames.studentShell);
    }
  }

  void _showForgotPassword() {
    final emailCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ForgotPasswordSheet(emailCtrl: emailCtrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authNotifierProvider).isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Logo row
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const RadialGradient(
                          colors: [AppColors.dragonRed, AppColors.darkCrimson],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.sports_martial_arts,
                          color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DRAGONFIST',
                            style: AppTextStyles.headlineLarge()),
                        Text('Kung-Fu Management',
                            style: AppTextStyles.bodySmall(
                                color: AppColors.beltGold)),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.2),
                const SizedBox(height: 40),

                // Welcome text
                Text('Welcome back,',
                        style: AppTextStyles.displayMedium())
                    .animate(delay: 100.ms)
                    .fadeIn()
                    .slideY(begin: 0.2),
                Text('Sign in to continue',
                        style: AppTextStyles.bodyMedium(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary))
                    .animate(delay: 150.ms)
                    .fadeIn(),
                const SizedBox(height: 32),

                // Role segmented control
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _RoleTab(
                        label: 'Student',
                        icon: Icons.school_outlined,
                        selected: _selectedRole == 0,
                        onTap: () => setState(() => _selectedRole = 0),
                      ),
                      _RoleTab(
                        label: 'Teacher / Admin',
                        icon: Icons.admin_panel_settings_outlined,
                        selected: _selectedRole == 1,
                        onTap: () => setState(() => _selectedRole = 1),
                      ),
                    ],
                  ),
                ).animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 28),

                // Email
                CustomTextField(
                  label: 'Email Address',
                  hint: 'you@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 16),

                // Password
                CustomTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passCtrl,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _signIn(),
                  validator: Validators.password,
                ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 12),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ).animate(delay: 350.ms).fadeIn(),
                const SizedBox(height: 24),

                // Sign in button
                CustomButton(
                  label: 'Sign In',
                  icon: Icons.login_rounded,
                  onPressed: _signIn,
                  isLoading: isLoading,
                ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),
                const SizedBox(height: 32),

                // Footer note
                Center(
                  child: _selectedRole == 1
                      ? TextButton(
                          onPressed: () =>
                              context.pushNamed(RouteNames.teacherRegister),
                          child: Text(
                            'Create an account',
                            style: AppTextStyles.labelMedium(
                                color: AppColors.dragonRed),
                          ),
                        )
                      : Text(
                          'No account? Contact your instructor.',
                          style: AppTextStyles.bodySmall(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary),
                        ),
                ).animate(delay: 450.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Role tab widget ─────────────────────────────────────────────────────────
class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.dragonRed : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: selected ? Colors.white : Colors.grey),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMedium(
                    color: selected ? Colors.white : Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Forgot password bottom sheet ────────────────────────────────────────────
class _ForgotPasswordSheet extends ConsumerStatefulWidget {
  const _ForgotPasswordSheet({required this.emailCtrl});
  final TextEditingController emailCtrl;

  @override
  ConsumerState<_ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<_ForgotPasswordSheet> {
  bool _sent = false;
  bool _loading = false;

  Future<void> _sendReset() async {
    final email = widget.emailCtrl.text.trim();
    if (Validators.email(email) != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ref
          .read(authNotifierProvider.notifier)
          .resetPassword(email);
      setState(() => _sent = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Reset Password', style: AppTextStyles.headlineMedium()),
          const SizedBox(height: 8),
          if (_sent) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.successGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.successGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.successGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reset link sent! Check your email inbox.',
                      style: AppTextStyles.bodyMedium(
                          color: AppColors.successGreen),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              'Enter your registered email to receive a reset link.',
              style: AppTextStyles.bodyMedium(
                  color: AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Email Address',
              hint: 'you@example.com',
              controller: widget.emailCtrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: 'Send Reset Link',
              onPressed: _sendReset,
              isLoading: _loading,
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
