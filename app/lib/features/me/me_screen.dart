import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app.dart';
import '../../core/config/env.dart';
import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/data/role_labels.dart';
import '../../core/security/app_lock.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_repository.dart';
import '../demo/demo_accounts.dart';

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final profile = ref.watch(profileProvider).asData?.value;
    final roles = ref.watch(myRolesProvider).asData?.value ?? const <RoleAssignment>[];
    final lock = ref.watch(appLockProvider);
    final lang = ref.watch(localeProvider)?.languageCode ?? Localizations.localeOf(context).languageCode;

    return FruitBackdrop(
      intensity: 0.4,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            Text(l.meTitle, style: t.headlineMedium),
            const SizedBox(height: 16),
            if (signedIn && profile != null)
              FruitCard(
                color: HemaColors.panelGreen,
                fruit: 'women_ministry',
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: HemaColors.indigo,
                      child: Text(
                        profile.firstName.isEmpty ? '?' : profile.firstName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.fullName, style: t.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                          if (ref.watch(organizationByIdProvider(profile.homeOrgId)) case final church?)
                            Text(church.name, style: t.bodyMedium?.copyWith(color: HemaColors.inkMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (!signedIn)
              FilledButton(onPressed: () => context.go('/welcome'), child: Text(l.signIn)),

            if (signedIn) ...[
              SectionHeader(l.myRoles),
              if (roles.isEmpty)
                Text(l.noRoles, style: t.bodyMedium)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, r) in roles.indexed)
                      _RoleChip(assignment: r, color: HemaColors.forIndex(i + 1)),
                  ],
                ),
            ],

            SectionHeader(l.language),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'en', label: Text(l.english)),
                ButtonSegment(value: 'sw', label: Text(l.swahili)),
              ],
              selected: {lang == 'sw' ? 'sw' : 'en'},
              onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
            ),

            if (signedIn) ...[
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  value: lock.enabled,
                  onChanged: lock.available
                      ? (v) => ref.read(appLockProvider.notifier).setEnabled(v, l.unlockReason)
                      : null,
                  secondary: const Icon(Icons.fingerprint_rounded, color: HemaColors.teal),
                  title: Text(l.appLock),
                  subtitle: Text(lock.available ? l.appLockBody : l.appLockUnavailable),
                ),
              ),
            ],

            if (Env.demo) ...[
              SectionHeader(l.demoSwitcher),
              Text(l.demoSwitcherBody, style: t.bodySmall?.copyWith(color: HemaColors.inkMuted)),
              const SizedBox(height: 8),
              const _DemoSwitcher(),
            ],

            const SizedBox(height: 24),
            Text(l.privacyNote, style: t.bodySmall?.copyWith(color: HemaColors.inkMuted)),
            if (signedIn) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: HemaColors.danger, side: const BorderSide(color: HemaColors.danger)),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l.signOut),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      content: Text(l.signOutConfirm),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
                        FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size(100, 48)),
                          onPressed: () => Navigator.pop(c, true),
                          child: Text(l.signOut),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) await ref.read(authRepositoryProvider).signOut();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoleChip extends ConsumerWidget {
  const _RoleChip({required this.assignment, required this.color});
  final RoleAssignment assignment;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final org = ref.watch(organizationByIdProvider(assignment.orgId));
    final end = assignment.termEnd;
    final until = end == null
        ? l.termOpen
        : l.termUntil(DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(end));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(roleLabel(l, assignment.role), style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('${org?.name ?? ''} · $until', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _DemoSwitcher extends ConsumerStatefulWidget {
  const _DemoSwitcher();

  @override
  ConsumerState<_DemoSwitcher> createState() => _DemoSwitcherState();
}

class _DemoSwitcherState extends ConsumerState<_DemoSwitcher> {
  String? _busy;

  Future<void> _switchTo(DemoAccount? a) async {
    final repo = ref.read(authRepositoryProvider);
    setState(() => _busy = a?.email ?? 'visitor');
    try {
      await repo.signOut();
      if (a == null) {
        ref.read(visitorModeProvider.notifier).enter();
      } else {
        await repo.signIn(a.email, Env.demoPassword);
      }
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: Text(l.visitorSignedOut),
            trailing: _busy == 'visitor' ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            onTap: _busy == null ? () => _switchTo(null) : null,
          ),
          for (final a in demoAccounts)
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(roleLabel(l, a.role)),
              subtitle: Text(a.where),
              trailing: _busy == a.email ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
              onTap: _busy == null ? () => _switchTo(a) : null,
            ),
        ],
      ),
    );
  }
}
