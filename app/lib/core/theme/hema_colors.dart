import 'package:flutter/material.dart';

/// The Hema palette: Bahasha's fruit/offertory colours, joined by the gold and
/// teal of the church logo so every screen reads as one family.
///
/// Screens never hard-code a hex value; they take it from here.
class HemaColors {
  HemaColors._();

  // --- From Bahasha (the fruit design) --------------------------------------
  /// Deep indigo: primary actions, bars, headings.
  static const Color indigo = Color(0xFF231F4F);

  /// Soft green panel behind headers and cards.
  static const Color panelGreen = Color(0xFFD1EFBD);
  static const Color panelGreenTop = Color(0xFFDEFFCD);

  /// The fruit row colours, cycled by position like Bahasha's categories.
  static const Color fruitGreen = Color(0xFF89D385);
  static const Color fruitCyan = Color(0xFF6CD1F0);
  static const Color fruitViolet = Color(0xFFA1A1F7);

  static const List<Color> cycle = <Color>[panelGreen, fruitGreen, fruitCyan, fruitViolet];

  // --- From the logo ---------------------------------------------------------
  /// The flame gold.
  static const Color gold = Color(0xFFD9A419);

  /// The open-Bible teal.
  static const Color teal = Color(0xFF134F4F);

  // --- Neutrals --------------------------------------------------------------
  static const Color ink = Color(0xFF231F4F);
  static const Color inkMuted = Color(0xFF5B5873);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF7FBF3);
  static const Color line = Color(0xFFE4EBDD);
  static const Color danger = Color(0xFFB3261E);

  /// A fruit colour for item [i] in a list, so lists feel like Bahasha's grid.
  static Color forIndex(int i) => cycle[i % cycle.length];
}
