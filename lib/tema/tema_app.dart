import 'package:flutter/material.dart';

import 'colores_app.dart';

class TemaApp {
  const TemaApp._();

  static ThemeData get claro => _crear(brillo: Brightness.light);
  static ThemeData get oscuro => _crear(brillo: Brightness.dark);

  static ThemeData _crear({required Brightness brillo}) {
    final oscuro = brillo == Brightness.dark;
    final fondo = oscuro ? ColoresApp.fondoOscuro : ColoresApp.fondoClaro;
    final superficie = oscuro
        ? ColoresApp.superficieOscura
        : ColoresApp.superficieClara;
    final texto = oscuro ? ColoresApp.textoOscuro : ColoresApp.textoClaro;
    final borde = oscuro ? ColoresApp.bordeOscuro : ColoresApp.bordeClaro;

    final esquema = ColorScheme.fromSeed(
      seedColor: ColoresApp.azulMedio,
      brightness: brillo,
      primary: ColoresApp.azulMedio,
      secondary: ColoresApp.azulClaro,
      surface: superficie,
      error: ColoresApp.peligro,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brillo,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: superficie,
        foregroundColor: texto,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borde),
        ),
      ),
      dividerColor: borde,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: superficie,
        indicatorColor: ColoresApp.azulMedio.withValues(alpha: .14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? ColoresApp.azulMedio
                : texto,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: oscuro ? ColoresApp.suaveOscuro : ColoresApp.suaveClaro,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColoresApp.azulMedio, width: 1.5),
        ),
        labelStyle: TextStyle(
          color: oscuro
              ? ColoresApp.textoAtenuadoOscuro
              : ColoresApp.textoAtenuadoClaro,
        ),
        hintStyle: TextStyle(
          color: oscuro
              ? ColoresApp.textoAtenuadoOscuro
              : ColoresApp.textoAtenuadoClaro,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ColoresApp.azulMedio,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: oscuro
              ? ColoresApp.azulClaro
              : ColoresApp.azulOscuro,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: const BorderSide(color: ColoresApp.azulMedio),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: borde),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: superficie,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: base.textTheme.apply(bodyColor: texto, displayColor: texto),
    );
  }
}
