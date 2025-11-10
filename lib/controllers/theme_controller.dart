import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';

class ThemeController extends GetxController {
  final _box = GetStorage();
  final _key = 'isDarkMode';

  late final RxBool _isDarkMode;

  @override
  void onInit() {
    super.onInit();

    // ⭐️ --- THIS IS THE FIX --- ⭐️
    // We must explicitly cast the read value to a bool
    // before calling .obs on it.
    _isDarkMode = (_box.read<bool>(_key) ?? false).obs;
  }

  ThemeMode get theme => _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
  bool get isDarkMode => _isDarkMode.value;

  void saveTheme(bool isDarkMode) {
    _box.write(_key, isDarkMode);
  }

  void toggleTheme() {
    _isDarkMode.value = !_isDarkMode.value;
    Get.changeThemeMode(_isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    saveTheme(_isDarkMode.value);
  }
}
