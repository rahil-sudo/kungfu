// lib/features/auth/providers/auth_provider.dart
// DragonFist — Riverpod providers for authentication state and actions.

import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/auth_repository.dart';

// ── Supabase client provider ───────────────────────────────────────────────
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

// ── Auth repository provider ───────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

// ── Auth state stream ──────────────────────────────────────────────────────
final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

// ── Current user profile (cached in memory) ────────────────────────────────
final userProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>(
  (ref) async {
    final client = ref.watch(supabaseClientProvider);
    final uid = client.auth.currentUser?.id;
    if (uid == null) return null;
    final repo = ref.read(authRepositoryProvider);
    return repo.fetchProfile(uid);
  },
);

// ── Cached role from SharedPreferences ────────────────────────────────────
final cachedRoleProvider = FutureProvider<String?>(
  (ref) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  },
);

// ── Auth notifier (sign in / sign out actions) ─────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._repo) : super(const AsyncValue.data(null));

  final AuthRepository _repo;

  /// Returns the role string ("student" | "teacher") on success.
  Future<String?> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repo.signIn(email: email, password: password);
      final role = profile['role'] as String? ?? 'student';

      // Cache role locally for faster re-launch
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', role);

      state = const AsyncValue.data(null);
      return role;
    } catch (e, st) {
      log('AuthNotifier.signIn: $e', name: 'Auth', stackTrace: st);
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repo.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      final role = profile['role'] as String? ?? 'teacher';

      // Cache role locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', role);

      state = const AsyncValue.data(null);
      return role;
    } catch (e, st) {
      log('AuthNotifier.signUp: $e', name: 'Auth', stackTrace: st);
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_role');
      await _repo.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      log('AuthNotifier.signOut: $e', name: 'Auth', stackTrace: st);
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> resetPassword(String email) async {
    await _repo.resetPassword(email);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);
