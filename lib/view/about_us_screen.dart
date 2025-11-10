import 'package:flutter/material.dart';
import 'package:mohan/utils/app_teststyle.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('About Us', style: AppTextStyle.h2)),
      body: Center(child: Text('About TourEz', style: AppTextStyle.bodyLarge)),
    );
  }
}
