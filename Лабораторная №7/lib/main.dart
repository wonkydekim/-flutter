import 'package:flutter/material.dart';
import 'db_provider.dart';
import 'screens/main_screens_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBProvider.db.database;
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6371)),
        scaffoldBackgroundColor: const Color(0xFFF3F6F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, foregroundColor: Color(0xFF203D48),
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF203D48)),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, height: 1.4),
          bodyLarge: TextStyle(fontSize: 17, height: 1.4),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        cardTheme: CardThemeData(
          color: Colors.white, elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE0E7EC))),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2F6371), foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        )),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF2F6371), minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 16),
          side: const BorderSide(color: Color(0xFF9FB8C0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        )),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFBCCBD1))),
        ),
      ),
      home: const MainScreenProvider(),
    );
  }
}

