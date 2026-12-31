import 'package:flutter/material.dart';

class MyoviaColors {
  MyoviaColors._();

  static const Color chair = Color(0xFFCA7868);

  static const Color chairProfonde = Color(0xFFA05044);

  static const Color os = Color(0xFFE4DED2);

  static const Color blanc = Color(0xFFFFFFFF);

  static const Color creme = Color(0xFFFAF8F5);

  static const Color dusk = Color(0xFF8FB4E3);

  static const Color midnight = Color(0xFF2F4B7C);

  static const Color texteSecondaire = Color(0x992F4B7C);

  static const Color chairClair = Color(0x1ACA7868);

  static const Color duskClair = Color(0x1A8FB4E3);

  static const Color succes = Color(0xFF6E9F7B);
  static const Color succesClair = Color(0x1A6E9F7B);

  static const Color erreur = Color(0xFFB4553F);
}

class MyoviaSpace {
  MyoviaSpace._();

  static const double page = 20.0;

  static const double carte = 20.0;

  static const double bouton = 56.0;

  static const double petit = 8.0;
  static const double moyen = 16.0;
  static const double grand = 24.0;

  static const double retour = 44.0;
}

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
