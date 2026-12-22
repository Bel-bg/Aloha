import 'package:flutter/material.dart';
import 'historique_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aloha Présence',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6F3EB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A4F66)),
        useMaterial3: true,
      ),
      home: const HistoriqueScreen(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlohaApp());
}
