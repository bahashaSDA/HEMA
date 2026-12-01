import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import 'secure_session_storage.dart';

/// App lock: when on, Hema asks for the phone's fingerprint, face or PIN when
/// it opens and after it has been in the background for [grace].
class AppLockState {
  const AppLockState({required this.enabled, required this.locked, required this.available});
  final bool enabled;
  final bool locked;

  /// The phone has a screen lock or biometrics we can use.
  final bool available;

  AppLockState copyWith({bool? enabled, bool? locked, bool? available}) => AppLockState(
        enabled: enabled ?? this.enabled,
        locked: locked ?? this.locked,
        available: available ?? this.available,
      );
}

class AppLockController extends Notifier<AppLockState> with WidgetsBindingObserver {
  static const Duration grace = Duration(seconds: 60);
  static const String _prefKey = 'app_lock';

  final LocalAuthentication _auth = LocalAuthentication();
  final SecurePrefs _prefs = const SecurePrefs();
  DateTime? _backgroundedAt;

  @override
  AppLockState build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    _load();
    return const AppLockState(enabled: false, locked: false, available: false);
  }

  Future<void> _load() async {
    final enabled = await _prefs.getBool(_prefKey);
    bool available = false;
    try {
      available = await _auth.isDeviceSupported();
    } catch (_) {}
    state = AppLockState(enabled: enabled && available, locked: enabled && available, available: available);
  }

  Future<bool> setEnabled(bool value, String reason) async {
    if (value) {
      // Prove it works before turning it on, so nobody locks themselves out.
      final ok = await _authenticate(reason);
      if (!ok) return false;
    }
    await _prefs.setBool(_prefKey, value);
    state = state.copyWith(enabled: value, locked: false);
    return true;
  }

  Future<void> unlock(String reason) async {
    if (await _authenticate(reason)) state = state.copyWith(locked: false);
  }

  Future<bool> _authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } catch (_) {
      return false;
    }
  }

  @override
  // Named `lifecycle` because `state` is the Notifier's state here.
  // ignore: avoid_renaming_method_parameters
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (!state.enabled) return;
    if (lifecycle == AppLifecycleState.paused || lifecycle == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
    } else if (lifecycle == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (since != null && DateTime.now().difference(since) > grace) {
        state = state.copyWith(locked: true);
      }
    }
  }
}

final appLockProvider = NotifierProvider<AppLockController, AppLockState>(AppLockController.new);
