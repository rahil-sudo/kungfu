// lib/features/auth/data/auth_repository.dart
// DragonFist — Supabase authentication repository.
// Handles sign in, sign out, password reset, and user profile fetching.

import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  /// Stream of auth state changes.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Current signed-in user, or null.
  User? get currentUser => _client.auth.currentUser;

  /// Sign in with email and password. Returns the user's Firestore role.
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final uid = response.user?.id;
      if (uid == null) throw Exception('Authentication failed');

      // Fetch role from profiles table
      final profile = await _client
          .from('users')
          .select('role, name, email')
          .eq('id', uid)
          .maybeSingle();

      if (profile == null) {
        throw Exception('User profile not found. Please contact support.');
      }

      return profile;
    } on AuthException catch (e) {
      log('AuthRepository.signIn AuthException: ${e.message}', name: 'Auth');
      throw Exception(_friendlyAuthError(e.message));
    } catch (e) {
      log('AuthRepository.signIn error: $e', name: 'Auth');
      rethrow;
    }
  }

  /// Register a new teacher.
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name, 'phone': phone},
      );

      final uid = response.user?.id;
      if (uid == null) throw Exception('Registration failed');

      // Insert into users table with teacher role
      final profile = {
        'id': uid,
        'name': name,
        'email': email.trim(),
        'phone': phone,
        'role': 'teacher',
      };

      await _client.from('users').insert(profile);

      return profile;
    } on AuthException catch (e) {
      log('AuthRepository.signUp AuthException: ${e.message}', name: 'Auth');
      throw Exception(_friendlyAuthError(e.message));
    } catch (e) {
      log('AuthRepository.signUp error: $e', name: 'Auth');
      rethrow;
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      log('AuthRepository.signOut error: $e', name: 'Auth');
      rethrow;
    }
  }

  /// Send password reset email.
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      log('AuthRepository.resetPassword: ${e.message}', name: 'Auth');
      throw Exception(_friendlyAuthError(e.message));
    }
  }

  /// Fetch user profile from the `users` table.
  Future<Map<String, dynamic>?> fetchProfile(String uid) async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('id', uid)
          .maybeSingle();
      return data;
    } catch (e) {
      log('AuthRepository.fetchProfile error: $e', name: 'Auth');
      return null;
    }
  }

  String _friendlyAuthError(String msg) {
    if (msg.contains('Invalid login credentials')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (msg.contains('Email not confirmed')) {
      return 'Please verify your email before signing in.';
    }
    if (msg.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment.';
    }
    return msg;
  }
}
