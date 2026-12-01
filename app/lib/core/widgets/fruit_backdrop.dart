import 'package:flutter/material.dart';

import '../theme/hema_colors.dart';

/// The Hema signature background: Bahasha's fruits scattered softly over a
/// green-to-white wash, with the church logo as a faint watermark.
///
/// Fruits are decorative only ([ExcludeSemantics]) so screen readers skip them,
/// and they are decoded at small sizes ([cacheWidth]) to stay light on
/// low-end phones.
class FruitBackdrop extends StatelessWidget {
  const FruitBackdrop({
    super.key,
    required this.child,
    this.intensity = 1,
    this.showLogo = true,
  });

  final Widget child;

  /// 0..1 — how visible the fruits are. Busy screens use less.
  final double intensity;
  final bool showLogo;

  static const List<_Fruit> _fruits = <_Fruit>[
    _Fruit('tithe', -0.06, 0.02, 120, -0.35),
    _Fruit('mission', 0.80, 0.06, 96, 0.30),
    _Fruit('offering', 0.62, 0.30, 70, -0.15),
    _Fruit('church_budget', -0.10, 0.46, 104, 0.20),
    _Fruit('camp_offering', 0.84, 0.56, 110, -0.40),
    _Fruit('development', 0.06, 0.78, 84, 0.45),
    _Fruit('children_ministry', 0.70, 0.86, 96, 0.10),
  ];

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HemaColors.panelGreenTop, HemaColors.canvas, Colors.white],
          stops: [0, 0.45, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, c) => Stack(
                  children: [
                    if (showLogo)
                      Positioned(
                        right: -40,
                        bottom: c.maxHeight * 0.18,
                        child: Opacity(
                          opacity: 0.05,
                          child: Image.asset('assets/brand/sda_logo.png',
                              width: 260, cacheWidth: (260 * dpr).round()),
                        ),
                      ),
                    for (final f in _fruits)
                      Positioned(
                        left: c.maxWidth * f.x,
                        top: c.maxHeight * f.y,
                        child: Transform.rotate(
                          angle: f.turn,
                          child: Opacity(
                            opacity: (0.16 * intensity).clamp(0, 1),
                            child: Image.asset('assets/fruits/${f.name}.png',
                                width: f.size, cacheWidth: (f.size * dpr).round()),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Fruit {
  const _Fruit(this.name, this.x, this.y, this.size, this.turn);
  final String name;
  final double x, y, size, turn;
}
