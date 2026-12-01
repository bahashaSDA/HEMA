import 'package:flutter/material.dart';

import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

/// Sprint 1 shell for the AI receptionist. Voice, Groq and the library arrive
/// in Sprint 5; the big gold mic is already where it will live.
class AskScreen extends StatelessWidget {
  const AskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FruitBackdrop(
      intensity: 0.7,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          children: [
            Text(l.askTitle, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(l.askHint, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HemaColors.inkMuted)),
            const SizedBox(height: 40),
            Center(
              child: Semantics(
                button: true,
                enabled: false,
                label: l.micLabel,
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    color: HemaColors.gold,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: HemaColors.gold.withValues(alpha: 0.35), blurRadius: 40, spreadRadius: 6)],
                  ),
                  child: const Icon(Icons.mic_rounded, size: 64, color: HemaColors.indigo),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FruitEmptyState(title: l.askSoonTitle, body: l.askSoonBody, fruit: 'mission'),
          ],
        ),
      ),
    );
  }
}
