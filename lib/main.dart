import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'domain/providers/product_provider.dart';
import 'domain/providers/sale_provider.dart';
import 'presentation/home/home_page.dart';

// Importar sqflite_common_ffi solo en plataformas no-web
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    if (dart.library.html) 'dart:async';

void main() async {
  // 1. Asegurar inicialización
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializar sqflite_common_ffi para plataformas de escritorio
  if (!kIsWeb) {
    try {
      sqfliteFfiInit();
      print('✅ sqflite FFI inicializado para plataforma de escritorio');
    } catch (e) {
      print('⚠️  Error inicializando sqflite_common_ffi: $e');
    }
  }

  // 3. Configurar manejo de errores
  runZonedGuarded(
    () {
      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ProductProvider()
                ..initialize().catchError((e) {
                  print('❌ Error inicializando ProductProvider: $e');
                }),
            ),
            ChangeNotifierProvider(create: (_) => SaleProvider()),
          ],
          child: const MyApp(),
        ),
      );
    },
    (error, stack) {
      print('❌ Error no capturado: $error');
      print('Stack trace: $stack');
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tienda Familiar',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4AECBA),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4AECBA),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}
