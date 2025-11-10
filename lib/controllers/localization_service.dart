import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocalizationService extends Translations {
  // Default locale
  static const locale = Locale('en', 'US');

  // Fallback locale (if something goes wrong)
  static const fallbackLocale = Locale('en', 'US');

  // ⭐️ UPDATED: Added new languages
  static final langs = [
    'English',
    'हिंदी', // Hindi
    'தமிழ்', // Tamil
    'తెలుగు', // Telugu
    'ಕನ್ನಡ', // Kannada
  ];

  // ⭐️ UPDATED: Added new locales
  static final locales = [
    const Locale('en', 'US'),
    const Locale('hi', 'IN'),
    const Locale('ta', 'IN'), // Tamil
    const Locale('te', 'IN'), // Telugu
    const Locale('kn', 'IN'), // Kannada
  ];

  @override
  Map<String, Map<String, String>> get keys => {
    // --- ENGLISH ---
    'en_US': {
      'welcome_to': 'Welcome to ',
      'my_profile': 'My Profile',
      'my_itineraries': 'My Itineraries',
      'community': 'Community',
      'currency_converter': 'Currency Converter',
      'emergency': 'Emergency',
      'language': 'Language',
      'about_us': 'About Us',
      'dark_mode': 'Dark Mode',
      'log_out': 'Log Out',
      'select_language': 'Select Language',
      'english': 'English',
      'hindi': 'हिंदी',
      'tamil': 'தமிழ்',
      'telugu': 'తెలుగు',
      'kannada': 'ಕನ್ನಡ',
      'language_updated': 'Language updated',
    },
    // --- HINDI ---
    'hi_IN': {
      'welcome_to': 'आपका स्वागत है ',
      'my_profile': 'मेरी प्रोफ़ाइल',
      'my_itineraries': 'मेरी यात्राएँ',
      'community': 'समुदाय',
      'currency_converter': 'मुद्रा परिवर्तक',
      'emergency': 'आपातकालीन',
      'language': 'भाषा',
      'about_us': 'हमारे बारे में',
      'dark_mode': 'डार्क मोड',
      'log_out': 'लॉग आउट',
      'select_language': 'भाषा चुने',
      'english': 'English',
      'hindi': 'हिंदी',
      'tamil': 'தமிழ்',
      'telugu': 'తెలుగు',
      'kannada': 'ಕನ್ನಡ',
      'language_updated': 'भाषा बदल गई है',
    },
    // ⭐️ --- TAMIL (New) ---
    'ta_IN': {
      'welcome_to': 'வருக ',
      'my_profile': 'என் சுயவிவரம்',
      'my_itineraries': 'எனது பயணத்திட்டங்கள்',
      'community': 'சமூகம்',
      'currency_converter': 'நாணய மாற்றி',
      'emergency': 'அவசரம்',
      'language': 'மொழி',
      'about_us': 'எங்களை பற்றி',
      'dark_mode': 'இருண்ட பயன்முறை',
      'log_out': 'வெளியேறு',
      'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
      'english': 'English',
      'hindi': 'हिंदी',
      'tamil': 'தமிழ்',
      'telugu': 'తెలుగు',
      'kannada': 'ಕನ್ನಡ',
      'language_updated': 'மொழி புதுப்பிக்கப்பட்டது',
    },
    // ⭐️ --- TELUGU (New) ---
    'te_IN': {
      'welcome_to': 'స్వాగతం ',
      'my_profile': 'నా ప్రొఫైల్',
      'my_itineraries': 'నా ప్రయాణాలు',
      'community': 'సంఘం',
      'currency_converter': 'కరెన్సీ మార్పిడి',
      'emergency': 'అత్యవసర',
      'language': 'భాష',
      'about_us': 'మా గురించి',
      'dark_mode': 'డార్క్ మోడ్',
      'log_out': 'లాగ్ అవుట్',
      'select_language': 'భాషను ఎంచుకోండి',
      'english': 'English',
      'hindi': 'हिंदी',
      'tamil': 'தமிழ்',
      'telugu': 'తెలుగు',
      'kannada': 'ಕನ್ನಡ',
      'language_updated': 'భాష నవీకరించబడింది',
    },
    // ⭐️ --- KANNADA (New) ---
    'kn_IN': {
      'welcome_to': 'ಸ್ವಾಗತ ',
      'my_profile': 'ನನ್ನ ವಿವರ',
      'my_itineraries': 'ನನ್ನ ಪ್ರವಾಸಗಳು',
      'community': 'ಸಮುದಾಯ',
      'currency_converter': 'ಕರೆನ್ಸಿ ಪರಿವರ್ತಕ',
      'emergency': 'ತುರ್ತು',
      'language': 'ಭಾಷೆ',
      'about_us': 'ನಮ್ಮ ಬಗ್ಗೆ',
      'dark_mode': 'ಡಾರ್ಕ್ ಮೋಡ್',
      'log_out': 'ಲಾಗ್ ಔಟ್',
      'select_language': 'ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      'english': 'English',
      'hindi': 'हिंदी',
      'tamil': 'தமிழ்',
      'telugu': 'తెలుగు',
      'kannada': 'ಕನ್ನಡ',
      'language_updated': 'ಭಾಷೆಯನ್ನು ನವೀಕರಿಸಲಾಗಿದೆ',
    },
  };

  // Get the locale from the language string
  static Locale getLocaleFromLanguage(String lang) {
    for (int i = 0; i < langs.length; i++) {
      if (lang == langs[i]) return locales[i];
    }
    return Get.locale ?? fallbackLocale;
  }
}
