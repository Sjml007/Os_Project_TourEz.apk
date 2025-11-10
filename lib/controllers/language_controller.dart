import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mohan/controllers/localization_service.dart';

class LanguageController extends GetxController {
  final _storage = GetStorage();
  final _key = 'language_code';

  final RxString currentLanguage =
      LocalizationService.langs[0].obs; // Default to English

  @override
  void onInit() {
    super.onInit();
    _loadSavedLocale();
  }

  void _loadSavedLocale() {
    String? langCode = _storage.read(_key);
    if (langCode != null) {
      // ⭐️ UPDATED: Handle new language codes
      if (langCode == 'hi') {
        Get.updateLocale(const Locale('hi', 'IN'));
        currentLanguage.value = LocalizationService.langs[1]; // "हिंदी"
      } else if (langCode == 'ta') {
        Get.updateLocale(const Locale('ta', 'IN'));
        currentLanguage.value = LocalizationService.langs[2]; // "தமிழ்"
      } else if (langCode == 'te') {
        Get.updateLocale(const Locale('te', 'IN'));
        currentLanguage.value = LocalizationService.langs[3]; // "తెలుగు"
      } else if (langCode == 'kn') {
        Get.updateLocale(const Locale('kn', 'IN'));
        currentLanguage.value = LocalizationService.langs[4]; // "ಕನ್ನಡ"
      } else {
        Get.updateLocale(const Locale('en', 'US'));
        currentLanguage.value = LocalizationService.langs[0]; // "English"
      }
    }
  }

  // Update and save the locale
  void updateLocale(String newLang) {
    final locale = LocalizationService.getLocaleFromLanguage(newLang);
    Get.updateLocale(locale);

    currentLanguage.value = newLang;

    _storage.write(_key, locale.languageCode);
    Get.snackbar(
      'Language',
      'language_updated'.tr, // Show a translated snackbar
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
