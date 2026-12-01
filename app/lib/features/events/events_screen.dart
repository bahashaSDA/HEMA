import 'package:flutter/material.dart';

import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

/// Events with RSVP, QR tickets and check-in arrive in Sprint 2.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FruitBackdrop(
      intensity: 0.6,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
          children: [
            Text(l.eventsTitle, style: Theme.of(context).textTheme.headlineMedium),
            FruitEmptyState(title: l.eventsSoonTitle, body: l.eventsSoonBody, fruit: 'camp_offering'),
          ],
        ),
      ),
    );
  }
}
