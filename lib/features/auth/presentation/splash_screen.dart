// lib/features/auth/presentation/splash_screen.dart
// DragonFist — Animated splash screen that checks auth state and routes user.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/router/route_names.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for splash animation minimum display time
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) {
      if (mounted) context.goNamed(RouteNames.login);
      return;
    }

    // CRITICAL: Check if user record exists in database
    final repo = ref.read(authRepositoryProvider);
    final profile = await repo.fetchProfile(user.id);

    if (!mounted) return;

    if (profile == null) {
      // User has auth session but no DB record -> Logout
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) context.goNamed(RouteNames.login);
      return;
    }

    // Use role from DB
    final role = profile['role'] as String? ?? 'student';

    // Cache it
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);

    if (!mounted) return;
    if (role == 'teacher') {
      context.goNamed(RouteNames.teacherShell);
    } else {
      context.goNamed(RouteNames.studentShell);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dragon fist logo — stylized D with a fist icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    AppColors.dragonRed,
                    AppColors.darkCrimson,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.dragonRed.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.sports_martial_arts,
                size: 64,
                color: Colors.white,
              ),
            )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 28),
            Text(
              'DRAGON FIST',
              style: AppTextStyles.displayLarge(color: Colors.white),
            )
                .animate(delay: 300.ms)
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 8),
            Text(
              'Kung-Fu Class Management',
              style: AppTextStyles.bodyMedium(color: AppColors.beltGold),
            )
                .animate(delay: 500.ms)
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.3, end: 0),
            const SizedBox(height: 60),
            // Loading indicator
            const SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation(AppColors.dragonRed),
                minHeight: 2,
              ),
            ).animate(delay: 800.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}
