import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/myovia_colors.dart';

ThemeData buildMyoviaTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: MyoviaColors.chair,
      secondary: MyoviaColors.dusk,
      surface: MyoviaColors.blanc,
      error: MyoviaColors.erreur,
    ),
    scaffoldBackgroundColor: MyoviaColors.creme,
  );

  final police = GoogleFonts.interTextTheme(base.textTheme);

  return base.copyWith(
    textTheme: police.apply(
      bodyColor: MyoviaColors.midnight,
      displayColor: MyoviaColors.midnight,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: MyoviaColors.creme,
      surfaceTintColor: MyoviaColors.creme,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: MyoviaColors.midnight,
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(color: MyoviaColors.midnight),
    ),
    cardTheme: CardThemeData(
      color: MyoviaColors.blanc,
      elevation: 0,
      surfaceTintColor: MyoviaColors.blanc,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MyoviaSpace.carte),
        side: const BorderSide(color: MyoviaColors.os, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: MyoviaColors.chair,
        foregroundColor: MyoviaColors.blanc,
        minimumSize: const Size.fromHeight(MyoviaSpace.bouton),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: MyoviaColors.chairProfonde,
        backgroundColor: MyoviaColors.blanc,
        side: const BorderSide(color: MyoviaColors.chairProfonde, width: 1.5),
        minimumSize: const Size.fromHeight(MyoviaSpace.bouton),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MyoviaColors.blanc,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: MyoviaSpace.moyen,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MyoviaColors.os),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MyoviaColors.os),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: MyoviaColors.chair, width: 1.5),
      ),
      hintStyle:
          const TextStyle(color: MyoviaColors.texteSecondaire, fontSize: 14),
      labelStyle: const TextStyle(color: MyoviaColors.midnight, fontSize: 14),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: MyoviaColors.blanc,
      side: const BorderSide(color: MyoviaColors.os),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(color: MyoviaColors.midnight, fontSize: 13),
      selectedColor: MyoviaColors.chair,
      secondaryLabelStyle:
          const TextStyle(color: MyoviaColors.blanc, fontSize: 13),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(MyoviaColors.blanc),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? MyoviaColors.chair
            : MyoviaColors.os,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dividerTheme: const DividerThemeData(color: MyoviaColors.os, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: MyoviaColors.midnight,
      contentTextStyle:
          const TextStyle(color: MyoviaColors.blanc, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: MyoviaColors.blanc,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MyoviaSpace.carte),
      ),
      titleTextStyle: const TextStyle(
        color: MyoviaColors.midnight,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
