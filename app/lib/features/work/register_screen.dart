import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/theme/hema_colors.dart';
import '../../l10n/app_localizations.dart';

/// The member register, exactly as row level security lets this user see it:
/// a clerk sees their church, a pastor their district, a field admin the field.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(registerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.register)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: InputDecoration(hintText: l.searchMembers, prefixIcon: const Icon(Icons.search_rounded)),
            ),
          ),
          Expanded(
            child: members.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton(onPressed: () => ref.invalidate(registerProvider), child: Text(l.retry)),
              ),
              data: (all) {
                final list = _q.isEmpty ? all : all.where((m) => m.fullName.toLowerCase().contains(_q)).toList();
                if (list.isEmpty) return Center(child: Text(l.registerEmpty));
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(l.registerCount(list.length), style: Theme.of(context).textTheme.labelLarge),
                      );
                    }
                    final m = list[i - 1];
                    final church = ref.watch(organizationByIdProvider(m.orgId));
                    return Card(
                      child: ListTile(
                        minVerticalPadding: 12,
                        leading: CircleAvatar(
                          backgroundColor: HemaColors.forIndex(i),
                          foregroundColor: HemaColors.indigo,
                          child: Text(m.fullName.isEmpty ? '?' : m.fullName[0]),
                        ),
                        title: Text(m.fullName),
                        subtitle: Text(church?.name ?? ''),
                        trailing: Text(switch (m.status) {
                          MemberStatus.member => l.statusMember,
                          MemberStatus.interest => l.statusInterest,
                          _ => l.statusOther,
                        }),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
