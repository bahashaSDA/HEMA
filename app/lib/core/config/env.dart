import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with --dart-define (see README).
/// Nothing secret ever goes here: the Supabase anon/publishable key is public
/// by design and every table is protected by row level security.
class Env {
  Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Shows the demo role switcher. Never set in a production build.
  static const bool demo = bool.fromEnvironment('DEMO');

  /// Password shared by the seeded demo accounts (demo builds only).
  static const String demoPassword = String.fromEnvironment('DEMO_PASSWORD');

  /// Refuse to start with a configuration that would be unsafe to ship.
  static void validate() {
    if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
      throw StateError('SUPABASE_URL and SUPABASE_ANON_KEY must be passed with --dart-define.');
    }
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || !uri.hasScheme) {
      throw StateError('SUPABASE_URL is not a valid URL.');
    }
    // Release builds talk to the server over TLS only.
    if (kReleaseMode && uri.scheme != 'https') {
      throw StateError('Release builds must use an https SUPABASE_URL.');
    }
    if (isPrivilegedKey(supabaseKey)) {
      throw StateError('A secret/service_role key was passed to the app. Use the anon or publishable key.');
    }
    if (kReleaseMode && demo) {
      // Allowed for demo-day APKs, but make it loud in the logs.
      debugPrint('WARNING: DEMO=true in a release build. Do not distribute this build to members.');
    }
  }

  /// True for any key that bypasses row level security. Such a key must never
  /// be inside a mobile app, because anyone can extract it from the APK.
  @visibleForTesting
  static bool isPrivilegedKey(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final role = (jsonDecode(payload) as Map<String, dynamic>)['role'];
      return role == 'service_role' || role == 'supabase_admin';
    } catch (_) {
      return false;
    }
  }
}
