import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/sabbath/sunset.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final profile = ref.watch(profileProvider).asData?.value;
    final church = ref.watch(organizationByIdProvider(profile?.homeOrgId));
    final orgs = ref.watch(organizationsProvider).asData?.value ?? const <Organization>[];

    // Sunset for the home church, or the field office for visitors.
    final place = church ?? orgs.where((o) => o.type == OrgType.field).firstOrNull;

    return FruitBackdrop(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(organizationsProvider);
            ref.invalidate(profileProvider);
            ref.invalidate(myRolesProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            children: [
              Row(
                children: [
                  const HemaMark(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_greeting(l, profile),
                        style: Theme.of(context).textTheme.headlineSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              if (!signedIn) ...[
                const SizedBox(height: 16),
                FruitCard(
                  color: HemaColors.fruitCyan,
                  onTap: () => context.go('/welcome'),
                  child: Text(l.visitorBanner, style: Theme.of(context).textTheme.bodyLarge),
                ),
              ],
              const SizedBox(height: 16),
              if (place?.latitude != null && place?.longitude != null)
                _SabbathCard(org: place!),
              SectionHeader(l.yourChurch),
              if (church != null)
                _ChurchCard(church: church)
              else
                FruitCard(
                  color: HemaColors.panelGreen,
                  fruit: 'church_budget',
                  child: Text(signedIn ? l.noHomeChurch : l.visitorBanner, style: Theme.of(context).textTheme.bodyLarge),
                ),
              SectionHeader(l.quickLinks),
              FruitCard(
                color: HemaColors.fruitGreen,
                fruit: 'tithe',
                semanticLabel: '${l.giveTitle}. ${l.giveBody}',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.giveSoon))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.giveTitle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(l.giveBody, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FruitCard(
                color: HemaColors.fruitViolet,
                fruit: 'mission',
                onTap: () => context.go('/ask'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.askTitle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(l.askHint, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(AppLocalizations l, Profile? p) {
    if (p == null || p.firstName.isEmpty) return l.greetingVisitor;
    final h = DateTime.now().hour;
    if (h < 12) return l.greetingMorning(p.firstName);
    if (h < 17) return l.greetingAfternoon(p.firstName);
    return l.greetingEvening(p.firstName);
  }
}

class _SabbathCard extends StatelessWidget {
  const _SabbathCard({required this.org});
  final Organization org;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final s = Sunset.nextSabbath(DateTime.now(), org.latitude!, org.longitude!);
    if (s == null) return const SizedBox.shrink();
    final time = DateFormat.Hm(locale);
    final day = DateFormat.EEEE(locale).format(s.start.toLocal());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(colors: [HemaColors.indigo, Color(0xFF3A3478)]),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_twilight_rounded, color: HemaColors.gold, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.isNow ? l.sabbathNow(time.format(s.end.toLocal())) : l.sabbathBeginsAt(day, time.format(s.start.toLocal())),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(l.sunsetAt(org.name), style: const TextStyle(color: Color(0xFFCFCBF5), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChurchCard extends StatelessWidget {
  const _ChurchCard({required this.church});
  final Organization church;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final times = <(String, String?)>[
      (l.sabbathSchool, church.serviceTimes['sabbath_school']),
      (l.divineService, church.serviceTimes['divine_service']),
      (l.afternoonProgram, church.serviceTimes['afternoon']),
    ].where((e) => e.$2 != null).toList();

    return FruitCard(
      color: HemaColors.panelGreen,
      fruit: 'offering',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(church.name, style: t.titleLarge),
          if (times.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l.serviceTimes, style: t.labelLarge?.copyWith(color: HemaColors.teal)),
            const SizedBox(height: 4),
            for (final (label, time) in times)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('$label · $time', style: t.bodyMedium),
              ),
          ],
          if (church.phone != null) ...[
            const SizedBox(height: 8),
            Text('☎ ${church.phone}', style: t.bodyMedium?.copyWith(color: HemaColors.inkMuted)),
          ],
        ],
      ),
    );
  }
}
