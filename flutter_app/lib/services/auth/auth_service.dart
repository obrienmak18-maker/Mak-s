import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/secure_storage_service.dart';
import '../../models/user_model.dart';
import 'dart:convert';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final SecureStorageService _secureStorage = SecureStorageService();

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  User? get currentUser => _supabase.auth.currentUser;

  Session? get currentSession => _supabase.auth.currentSession;

  bool get isAuthenticated => currentUser != null;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: displayName != null ? {'display_name': displayName} : null,
    );

    if (response.user != null) {
      await _createUserProfile(response.user!.id, email, displayName);
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.session != null) {
      await _secureStorage.saveTokens(
        accessToken: response.session!.accessToken,
        refreshToken: response.session!.refreshToken,
      );
      await _secureStorage.saveUserInfo(
        userId: response.user!.id,
        email: email,
      );
    }

    return response;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    await _secureStorage.clearAuthData();
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<UserModel?> getUserProfile() async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    final response = await _supabase
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;

    return UserModel.fromJson(response);
  }

  Future<UserModel?> updateUserProfile({
    String? displayName,
    String? avatarUrl,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (displayName != null) updates['display_name'] = displayName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    final response = await _supabase
        .from('users')
        .update(updates)
        .eq('id', userId)
        .select()
        .maybeSingle();

    if (response == null) return null;

    return UserModel.fromJson(response);
  }

  Future<void> _createUserProfile(
    String userId,
    String email,
    String? displayName,
  ) async {
    await _supabase.from('users').insert({
      'id': userId,
      'email': email,
      'display_name': displayName,
      'subscription_tier': 'free',
      'is_active': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> createUserStatistics() async {
    final userId = currentUser?.id;
    if (userId == null) return;

    final existing = await _supabase
        .from('user_statistics')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (existing == null) {
      await _supabase.from('user_statistics').insert({
        'user_id': userId,
        'total_connections': 0,
        'total_time_seconds': 0,
        'total_bytes_uploaded': 0,
        'total_bytes_downloaded': 0,
        'longest_connection_seconds': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<AuthResponse> refreshSession() async {
    final response = await _supabase.auth.refreshSession();
    return AuthResponse(
      session: response.session,
      user: response.user,
    );
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authServiceProvider).isAuthenticated;
});

final userProfileProvider = FutureProvider<UserModel?>((ref) async {
  return ref.watch(authServiceProvider).getUserProfile();
});
