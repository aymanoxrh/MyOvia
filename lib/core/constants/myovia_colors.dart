import 'package:flutter/material.dart';

/// Myovia design system — section 1.1 / 2 of the master spec.
/// Seven colors only. Names follow the French design doc.
class MyoviaColors {
  MyoviaColors._();

  /// Chair — primary buttons, active chips, enabled switches, bottom-bar center.
  static const Color chair = Color(0xFFCA7868);

  /// Chair profonde — accent text (« Tout voir »), outline buttons, delete,
  /// 3D model round buttons.
  static const Color chairProfonde = Color(0xFFA05044);

  /// Os (Bone) — card borders, inactive tracks/chips.
  static const Color os = Color(0xFFE4DED2);

  /// Blanc — cards and input fields.
  static const Color blanc = Color(0xFFFFFFFF);

  /// Crème — page background everywhere (spec fix #1: single background).
  static const Color creme = Color(0xFFFAF8F5);

  /// Dusk blue — informational details, 3D alternate color, « Résolu » tint.
  static const Color dusk = Color(0xFF8FB4E3);

  /// Midnight — titles, main text, active tab, selection tag.
  static const Color midnight = Color(0xFF2F4B7C);

  /// Secondary text = Midnight at ~60% opacity (design doc §1.1).
  static const Color texteSecondaire = Color(0x992F4B7C); // 60% midnight

  /// Selection/alert backgrounds = Chair at ~10% opacity.
  static const Color chairClair = Color(0x1ACA7868); // 10% chair

  /// « Résolu » background = Dusk blue light tint.
  static const Color duskClair = Color(0x1A8FB4E3); // 10% dusk

  /// Enabled/positive state.
  static const Color succes = Color(0xFF6E9F7B);
  static const Color succesClair = Color(0x1A6E9F7B);

  /// Error / delete.
  static const Color erreur = Color(0xFFB4553F);
}

/// Spacing + component constants (spec §1.4 / §11).
class MyoviaSpace {
  MyoviaSpace._();

  /// Side page margin.
  static const double page = 20.0;

  /// Card corner radius.
  static const double carte = 20.0;

  /// Primary button height.
  static const double bouton = 56.0;

  static const double petit = 8.0;
  static const double moyen = 16.0;
  static const double grand = 24.0;

  /// Back button diameter (design doc §1.3: 44 px white circle).
  static const double retour = 44.0;
}

/// Typography (spec §1.2 / §11): single family, four sizes.
/// Screen title 26 bold · card title 18 · body 14 · caption 12 grey-blue.
class MyoviaText {
  MyoviaText._();

  static const String famille = 'Inter';

  static TextStyle titreEcran(BuildContext c) => TextStyle(
        color: MyoviaColors.midnight,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        fontFamily: famille,
      );

  static TextStyle titreCarte(BuildContext c) => const TextStyle(
        color: MyoviaColors.midnight,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: famille,
      );

  static TextStyle corps(BuildContext c) => const TextStyle(
        color: MyoviaColors.midnight,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontFamily: famille,
      );

  static TextStyle legende(BuildContext c) => const TextStyle(
        color: MyoviaColors.texteSecondaire,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        fontFamily: famille,
      );
}
