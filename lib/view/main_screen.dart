import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/view/signin_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Main Screen')),
      body: Center(
        child: IconButton(
          onPressed: () {
            Get.offAll(() => SigninScreen());
          },
          icon: const Icon(Icons.logout_outlined),
        ),
      ),
    );
  }
}
