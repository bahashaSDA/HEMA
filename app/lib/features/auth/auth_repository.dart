import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/data/providers.dart';

/// Why an auth call failed, in terms the UI can translate. Raw server messages
/// are never shown, so nothing about the backend leaks to the screen.
enum AuthFailure { badCredentials, network, tooManyAttempts, weakPassword, unknown }

class AuthFailureException implements Exception {
  const AuthFailureException(this.reason);
  final AuthFailure reason;
}

class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static bool isValidEmail(String v) => _emailPattern.hasMatch(v.trim());

  /// Same rule the server enforces (config: 10+ chars, upper, lower, digit).
  static bool isStrongPassword(String v) =>
      v.length >= 10 && v.contains(RegExp(r'[a-z]')) && v.contains(RegExp(r'[A-Z]')) && v.contains(RegExp(r'[0-9]'));

  Future<void> signIn(String email, String password) =>
      _guard(() => _client.auth.signInWithPassword(email: email.trim(), password: password));

  /// Returns true when the user is signed in straight away, false when they
  /// must confirm their email first.
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String? homeOrgId,
    required String language,
  }) async {
    final res = await _guard(() => _client.auth.signUp(
          email: email.trim(),
          password: password,
          // Only these keys are read by the database trigger; it validates them.
          data: {
            'full_name': fullName.trim(),
            'home_org_id': ?homeOrgId,
            'language': language,
            'consent_version': 'privacy-2026-12',
          },
        ));
    return res.session != null;
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 25));
    } on AuthRetryableFetchException {
      // Must come first: it is a subtype of AuthException.
      throw const AuthFailureException(AuthFailure.network);
    } on AuthException catch (e) {
      final code = e.code ?? '';
      if (e.statusCode == '429' || code.contains('rate_limit')) {
        throw const AuthFailureException(AuthFailure.tooManyAttempts);
      }
      if (code == 'weak_password') throw const AuthFailureException(AuthFailure.weakPassword);
      if (code == 'invalid_credentials' || e.statusCode == '400') {
        throw const AuthFailureException(AuthFailure.badCredentials);
      }
      throw const AuthFailureException(AuthFailure.unknown);
    } on SocketException {
      throw const AuthFailureException(AuthFailure.network);
    } on TimeoutException {
      throw const AuthFailureException(AuthFailure.network);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(supabaseProvider)));
