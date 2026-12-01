import 'package:flutter/material.dart';

import '../theme/hema_colors.dart';

/// A rounded tile in one of the fruit colours, optionally with a fruit image
/// tucked into the corner — the building block that makes every list feel like
/// Bahasha's offertory grid.
class FruitCard extends StatelessWidget {
  const FruitCard({
    super.key,
    required this.child,
    this.color = HemaColors.panelGreen,
    this.fruit,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.semanticLabel,
  });

  final Widget child;
  final Color color;

  /// Asset name in assets/fruits (without extension).
  final String? fruit;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final card = Material(
      color: color,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            if (fruit != null)
              Positioned(
                right: -14,
                bottom: -14,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: 0.9,
                    child: Image.asset('assets/fruits/$fruit.png',
                        width: 96, cacheWidth: (96 * dpr).round()),
                  ),
                ),
              ),
            Padding(
              padding: fruit != null ? padding.copyWith(right: padding.right + 64) : padding,
              child: child,
            ),
          ],
        ),
      ),
    );
    return semanticLabel == null
        ? card
        : Semantics(label: semanticLabel, button: onTap != null, child: card);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The logo mark used in headers.
class HemaMark extends StatelessWidget {
  const HemaMark({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      label: 'Hema',
      image: true,
      child: Image.asset('assets/brand/sda_logo.png',
          width: size, height: size, cacheWidth: (size * dpr).round()),
    );
  }
}

/// The floating microphone, present on every main screen. Opens the Ask tab.
class MicFab extends StatelessWidget {
  const MicFab({super.key, required this.onPressed, required this.label});
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: FloatingActionButton(
        heroTag: 'mic',
        onPressed: onPressed,
        backgroundColor: HemaColors.gold,
        foregroundColor: HemaColors.indigo,
        elevation: 3,
        shape: const CircleBorder(),
        tooltip: label,
        child: const Icon(Icons.mic_rounded, size: 30),
      ),
    );
  }
}

/// Friendly empty / coming-soon state with a fruit.
class FruitEmptyState extends StatelessWidget {
  const FruitEmptyState({super.key, required this.title, required this.body, this.fruit = 'basket_full'});
  final String title;
  final String body;
  final String fruit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Image.asset('assets/fruits/$fruit.png', width: 150, cacheWidth: (150 * dpr).round()),
          ),
          const SizedBox(height: 20),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body, style: t.bodyMedium?.copyWith(color: HemaColors.inkMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
