import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/auth_controller.dart';
import 'package:mohan/controllers/theme_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/about_us_screen.dart';
import 'package:mohan/view/community_screen.dart';
import 'package:mohan/view/currency_converter_screen.dart';
import 'package:mohan/view/emergency_screen.dart';
import 'package:mohan/view/itinerary_list_screen.dart';
import 'package:mohan/view/language_settings_screen.dart';
import 'package:mohan/view/profile_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final ThemeController themeController = Get.find<ThemeController>();
    final Color primaryColor = Theme.of(context).primaryColor;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // --- Drawer Header ---
            Obx(() {
              final String name = authController.userName.value;
              final String avatarUrl = authController.userAvatarUrl.value;
              final String fallbackLetter = name.isNotEmpty
                  ? name[0].toUpperCase()
                  : 'T';

              return UserAccountsDrawerHeader(
                accountName: Text(
                  name,
                  style: AppTextStyle.withColor(AppTextStyle.h3, Colors.white),
                ),
                accountEmail: null,
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: (avatarUrl.isNotEmpty)
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: (avatarUrl.isEmpty)
                      ? Text(
                          fallbackLetter,
                          style: AppTextStyle.withColor(
                            AppTextStyle.h1,
                            primaryColor,
                          ),
                        )
                      : null,
                ),
                decoration: BoxDecoration(color: primaryColor),
              );
            }),

            // ⭐️ --- Drawer Body Items (Updated with .tr) --- ⭐️
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('my_profile'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back(); // Close the drawer
                Get.to(() => const ProfileScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.map_outlined),
              title: Text('my_itineraries'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back(); // Close the drawer
                Get.to(() => const ItineraryListScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text('community'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back();
                Get.to(() => const CommunityScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.currency_exchange_outlined),
              title: Text(
                'currency_converter'.tr,
                style: AppTextStyle.bodyLarge,
              ),
              onTap: () {
                Get.back();
                Get.to(() => const CurrencyConverterScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.emergency_outlined),
              title: Text('emergency'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back();
                Get.to(() => const EmergencyScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.language_outlined),
              title: Text('language'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back();
                Get.to(() => const LanguageSettingsScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text('about_us'.tr, style: AppTextStyle.bodyLarge),
              onTap: () {
                Get.back();
                Get.to(() => const AboutUsScreen());
              },
            ),
            const Divider(),

            // --- Theme Toggle ---
            Obx(
              () => SwitchListTile(
                title: Text('dark_mode'.tr, style: AppTextStyle.bodyLarge),
                secondary: const Icon(Icons.brightness_6_outlined),
                value: themeController.isDarkMode,
                onChanged: (value) {
                  themeController.toggleTheme();
                },
              ),
            ),

            const Divider(),

            // --- Logout Button ---
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(
                'log_out'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodyLarge,
                  Colors.red,
                ),
              ),
              onTap: () {
                Get.back(); // Close the drawer
                authController.logout();
              },
            ),
            const SizedBox(height: 16), // Padding at the bottom
          ],
        ),
      ),
    );
  }
}
