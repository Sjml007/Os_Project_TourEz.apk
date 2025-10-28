import 'package:flutter/material.dart';
import 'package:mohan/view/home_screen.dart';

// ⭐️ See? No more GetMaterialApp.
// It's just a simple widget that returns the HomeScreen.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
