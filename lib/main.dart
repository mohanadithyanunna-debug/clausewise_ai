import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The app can open without a key; AI analysis will explain how to configure it.
  }
  runApp(const ClauseWiseApp());
}

class ClauseWiseApp extends StatelessWidget {
  const ClauseWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF18251F);
    const forest = Color(0xFF176B52);
    return MaterialApp(
      title: 'ClauseWise AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        colorScheme: ColorScheme.fromSeed(seedColor: forest, brightness: Brightness.light),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.8),
          titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: ink),
          bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: ink),
          bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: Color(0xFF65736B)),
        ),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF6F8F5), foregroundColor: ink, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE3E9E3))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE3E9E3))),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
