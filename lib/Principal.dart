// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/HomePage.dart';
import 'package:sabore/PesquisaReceita.dart';
import 'package:sabore/DetalheReceita.dart';
import 'package:sabore/Tema.dart';

class Principal extends StatelessWidget {
  const Principal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Saborê',
      theme: _construirTema(),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomePage(),
        '/pesquisa': (_) => const PesquisaReceita(),
        '/detalhe': (_) => const DetalheReceita(),
      },
    );
  }

  ThemeData _construirTema() {
    const base = ColorScheme.light(
      primary: Tema.verdeEscuro,
      onPrimary: Colors.white,
      secondary: Tema.verdeMedio,
      surface: Tema.creme,
      onSurface: Tema.verdeEscuro,
      error: Tema.vermelho,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      scaffoldBackgroundColor: Tema.creme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Tema.creme,
        foregroundColor: Tema.verdeEscuro,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Tema.verdeEscuro),
        titleTextStyle: TextStyle(
          color: Tema.verdeEscuro,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: Tema.verdeEscuro,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: Tema.verdeEscuro,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: Tema.verdeEscuro, fontSize: 15),
        bodyMedium: TextStyle(color: Tema.textoSecundario, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Tema.verdeEscuro,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Tema.verdeEscuro,
          side: const BorderSide(color: Tema.verdeEscuro),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: Tema.textoSecundario),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Tema.cinzaBorda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Tema.cinzaBorda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Tema.verdeEscuro, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Tema.vermelho),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Tema.vermelho, width: 1.4),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Tema.creme,
        selectedItemColor: Tema.verdeEscuro,
        unselectedItemColor: Tema.textoSecundario,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
