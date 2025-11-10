import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mohan/controllers/auth_controller.dart';
import 'package:mohan/controllers/language_controller.dart'; // ⭐️ 1. IMPORT
import 'package:mohan/controllers/localization_service.dart'; // ⭐️ 2. IMPORT
import 'package:mohan/controllers/theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mohan/utils/app_themes.dart';
import 'package:mohan/view/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cmjxuarxemjsuwoaicsl.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNtanh1YXJ4ZW1qc3V3b2FpY3NsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTg0NzkwMjEsImV4cCI6MjA3NDA1NTAyMX0.qwV10d7eK_P_hBV6QIaAMsyNJu1bxuVmEDXhyUsVRMo',
  );

  await GetStorage.init();
  Get.put(ThemeController());
  Get.put(AuthController());
  Get.put(LanguageController()); // ⭐️ 3. INITIALIZE LANGUAGE CONTROLLER
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TourEz',
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: themeController.theme,
      defaultTransition: Transition.fade,

      // ⭐️ 4. ADD LOCALIZATION SETTINGS
      translations: LocalizationService(), // Your translations
      locale: LocalizationService.locale, // Default language
      fallbackLocale: LocalizationService.fallbackLocale, // Fallback language

      home: SplashScreen(),
    );
  }
}
