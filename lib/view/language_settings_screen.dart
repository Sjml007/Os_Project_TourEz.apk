import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/language_controller.dart';
import 'package:mohan/controllers/localization_service.dart';
import 'package:mohan/utils/app_teststyle.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LanguageController controller = Get.find<LanguageController>();

    return Scaffold(
      appBar: AppBar(title: Text('language'.tr, style: AppTextStyle.h2)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('select_language'.tr, style: AppTextStyle.h3),
          const SizedBox(height: 16),
          ...LocalizationService.langs.map((lang) {
            return Obx(
              () => RadioListTile(
                title: Text(lang, style: AppTextStyle.bodyLarge),
                value: lang,

                // ⭐️ FIX: Read the .value from the RxString
                groupValue: controller.currentLanguage.value,

                onChanged: (String? value) {
                  if (value != null) {
                    controller.updateLocale(value);
                  }
                },
                activeColor: Theme.of(context).primaryColor,
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
