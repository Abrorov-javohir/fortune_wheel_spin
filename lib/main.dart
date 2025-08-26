import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fortune_wheel_spin/wheel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

// Asosiy MaterialApp app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, // debug nishoni o‘chirildi
      home: Wheel(),
    );
  }
}

