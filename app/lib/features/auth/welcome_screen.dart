import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      body: FruitBackdrop(
        showLogo: false,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 40),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: HemaColors.indigo.withValues(alpha: 0.10), blurRadius: 30, offset: const Offset(0, 12)),
                            ],
                          ),
                          child: const HemaMark(size: 104),
                        ),
                        const SizedBox(height: 24),
                        Text(l.appTitle,
                            style: t.displayMedium?.copyWith(
                                fontFamily: 'Quicksand', fontWeight: FontWeight.w700, color: HemaColors.indigo, letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Text(l.tagline, style: t.titleMedium?.copyWith(color: HemaColors.teal)),
                      ],
                    ),
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Image.asset('assets/fruits/basket_full.png', height: 170, cacheHeight: (170 * dpr).round()),
                      ),
                    ),
                    Column(
                      children: [
                        FilledButton(onPressed: () => context.push('/sign-in'), child: Text(l.signIn)),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: () => context.push('/sign-up'), child: Text(l.signUp)),
                        const SizedBox(height: 8),
                        TextButton(
                          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                          onPressed: () {
                            ref.read(visitorModeProvider.notifier).enter();
                            context.go('/home');
                          },
                          child: Text(l.continueAsVisitor, style: const TextStyle(color: HemaColors.teal, fontSize: 16)),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
