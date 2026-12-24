import 'package:flutter/material.dart';

/// Surfaces, from the page to what sits on top of it.
const _pagina = Color(0xFF111111);
const _cartao = Color(0xFF1E1E1E);
const _controlo = Color(0xFF2A2A2A);

/// Unfilled part of a meter: a dark step of the same orange.
const corMedidorVazio = Color(0xFF4A3212);

/// State colours, always next to an icon and a word.
const corBom = Color(0xFF81C784);
const corNeutro = Color(0xFFBDBDBD);

const margem = 16.0;

final ThemeData temaSportslink = _tema();

ThemeData _tema() {
  const cores = ColorScheme.dark(
    primary: Colors.orange,
    onPrimary: Colors.black,
    primaryContainer: Color(0xFF5C3A00),
    onPrimaryContainer: Color(0xFFFFDDB0),
    secondary: Colors.orange,
    onSecondary: Colors.black,
    secondaryContainer: Color(0xFF5C3A00),
    onSecondaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFFF8A80),
    onError: Colors.black,
    surface: _pagina,
    onSurface: Color(0xFFF2F2F2),
    onSurfaceVariant: Color(0xFFBDBDBD),
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: _cartao,
    surfaceContainer: _cartao,
    surfaceContainerHigh: _controlo,
    surfaceContainerHighest: _controlo,
    outline: Color(0xFF8A8A8A),
    outlineVariant: Color(0xFF3A3A3A),
  );
  const alto = Size(64, 48);
  final cantos = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

  return ThemeData(
    useMaterial3: true,
    colorScheme: cores,
    scaffoldBackgroundColor: _pagina,
    appBarTheme: const AppBarTheme(
      backgroundColor: _pagina,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: _cartao,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: cantos,
      clipBehavior: Clip.antiAlias,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: alto, shape: cantos),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: alto, shape: cantos),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: alto)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _cartao,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: _pagina,
      selectedColor: Colors.orange,
      checkmarkColor: Colors.black,
    ),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: _cartao),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: Color(0xFF3A3A3A), space: 1),
  );
}
