import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// The Supabase client. Every query below runs as the signed-in user (or as an
/// anonymous visitor); row level security on the server decides what comes back.
final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

/// Emits on sign-in, sign-out and token refresh.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseProvider).auth.onAuthStateChange;
});

/// The signed-in user's id, or null for a visitor.
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser?.id;
});

/// The public church directory.
final organizationsProvider = FutureProvider<List<Organization>>((ref) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('organizations')
      .select('id, parent_id, type, name, code, latitude, longitude, phone, service_times')
      .order('name');
  return [for (final r in rows) Organization.fromJson(r)];
});

final organizationByIdProvider = Provider.family<Organization?, String?>((ref, id) {
  if (id == null) return null;
  final orgs = ref.watch(organizationsProvider).asData?.value ?? const <Organization>[];
  for (final o in orgs) {
    if (o.id == id) return o;
  }
  return null;
});

final profileProvider = FutureProvider<Profile?>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  final row = await ref
      .watch(supabaseProvider)
      .from('profiles')
      .select('id, full_name, language, phone, home_org_id')
      .eq('id', uid)
      .maybeSingle();
  return row == null ? null : Profile.fromJson(row);
});

/// The user's roles that are active today.
final myRolesProvider = FutureProvider<List<RoleAssignment>>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return const [];
  final rows = await ref
      .watch(supabaseProvider)
      .from('role_assignments')
      .select('id, org_id, role, department, term_start, term_end')
      .eq('user_id', uid)
      .order('term_start');
  final today = DateTime.now();
  return [
    for (final r in rows)
      if (RoleAssignment.tryParse(r) case final a? when a.isActiveOn(today)) a,
  ];
});

final isLeaderProvider = Provider<bool>((ref) {
  final roles = ref.watch(myRolesProvider).asData?.value ?? const <RoleAssignment>[];
  return roles.any((r) => r.role.isLeader);
});

/// The member register as this user is allowed to see it.
final registerProvider = FutureProvider<List<Member>>((ref) async {
  ref.watch(currentUserIdProvider);
  final rows = await ref
      .watch(supabaseProvider)
      .from('members')
      .select('id, org_id, full_name, phone, status')
      .order('full_name')
      .limit(500);
  return [for (final r in rows) Member.fromJson(r)];
});

/// App language: the profile's choice when signed in, else the phone's.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final profile = ref.watch(profileProvider).asData?.value;
    return profile == null ? null : Locale(profile.language);
  }

  Future<void> set(String code) async {
    if (code != 'en' && code != 'sw') return;
    state = Locale(code);
    final uid = ref.read(currentUserIdProvider);
    if (uid != null) {
      await ref.read(supabaseProvider).from('profiles').update({'language': code}).eq('id', uid);
      ref.invalidate(profileProvider);
    }
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);
