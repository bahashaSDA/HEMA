import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/data/role_labels.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

/// The leaders' area. In Sprint 1 it shows where each role reaches and the
/// member register; reports, treasury and audit tools join it sprint by sprint.
class WorkScreen extends ConsumerWidget {
  const WorkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final roles = (ref.watch(myRolesProvider).asData?.value ?? const <RoleAssignment>[])
        .where((r) => r.role.isLeader)
        .toList();
    final register = ref.watch(registerProvider);

    return FruitBackdrop(
      intensity: 0.4,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myRolesProvider);
            ref.invalidate(registerProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            children: [
              Text(l.workTitle, style: t.headlineMedium),
              SectionHeader(l.inMyCare),
              for (final (i, r) in roles.indexed) ...[
                FruitCard(
                  color: HemaColors.forIndex(i),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(roleLabel(l, r.role), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text(ref.watch(organizationByIdProvider(r.orgId))?.name ?? '', style: t.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SectionHeader(l.register),
              FruitCard(
                color: HemaColors.fruitGreen,
                fruit: 'adventist_men',
                onTap: () => context.go('/work/register'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.register, style: t.titleLarge),
                    const SizedBox(height: 4),
                    register.when(
                      data: (m) => Text(l.registerCount(m.length), style: t.bodyLarge),
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => Text(l.errorGeneric),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
