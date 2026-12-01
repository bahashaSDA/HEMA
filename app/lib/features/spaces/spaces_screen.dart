import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

/// Sprint 1: the public church finder (directory). Church, choir and group
/// spaces with feeds and chat land here in Sprint 2.
class SpacesScreen extends ConsumerStatefulWidget {
  const SpacesScreen({super.key});

  @override
  ConsumerState<SpacesScreen> createState() => _SpacesScreenState();
}

class _SpacesScreenState extends ConsumerState<SpacesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orgsAsync = ref.watch(organizationsProvider);

    return FruitBackdrop(
      intensity: 0.5,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              sliver: SliverList.list(children: [
                Text(l.directoryTitle, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  decoration: InputDecoration(hintText: l.searchChurches, prefixIcon: const Icon(Icons.search_rounded)),
                ),
                const SizedBox(height: 8),
              ]),
            ),
            ...orgsAsync.when(
              loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
              error: (_, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: TextButton(onPressed: () => ref.invalidate(organizationsProvider), child: Text(l.retry)),
                  ),
                ),
              ],
              data: (orgs) => _results(context, l, orgs),
            ),
            SliverToBoxAdapter(
              child: FruitEmptyState(title: l.spacesSoonTitle, body: l.spacesSoonBody, fruit: 'children_ministry'),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, AppLocalizations l, List<Organization> orgs) {
    final byId = {for (final o in orgs) o.id: o};
    final churches = orgs.where((o) {
      if (!o.isCongregation) return false;
      if (_query.isEmpty) return true;
      final district = byId[o.parentId]?.name ?? '';
      return o.name.toLowerCase().contains(_query) || district.toLowerCase().contains(_query);
    }).toList();

    if (churches.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(l.noChurchesFound, textAlign: TextAlign.center),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.separated(
          itemCount: churches.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final c = churches[i];
            final t = Theme.of(context).textTheme;
            return FruitCard(
              color: HemaColors.forIndex(i),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(byId[c.parentId]?.name ?? '', style: t.bodyMedium?.copyWith(color: HemaColors.inkMuted)),
                  if (c.serviceTimes['divine_service'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('${l.divineService} · ${c.serviceTimes['divine_service']}', style: t.bodyMedium),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ];
  }
}
