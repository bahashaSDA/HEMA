import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/security/secure_session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.validate();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
    // A random id per app launch. The database audit trail stores it with every
    // change, so an auditor can group everything one session did.
    headers: {'x-request-id': const Uuid().v4()},
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
      // Hema signs in with email + password only; no auth links are accepted
      // from outside the app.
      detectSessionInUri: false,
    ),
  );

  runApp(const ProviderScope(child: HemaApp()));
}
