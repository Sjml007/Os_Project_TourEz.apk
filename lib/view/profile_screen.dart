import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/auth_controller.dart';
import 'package:mohan/controllers/theme_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/community_screen.dart';
import 'package:mohan/view/currency_converter_screen.dart';
import 'package:mohan/view/edit_profile_screen.dart';
import 'package:mohan/view/emergency_screen.dart';
import 'package:mohan/view/itinerary_list_screen.dart';
import 'package:mohan/view/language_settings_screen.dart';
import 'package:mohan/view/about_us_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final ThemeController themeController = Get.find<ThemeController>();
    final primaryColor = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ⭐️ --- THIS IS THE FIX --- ⭐️
    // Get email using the new public getter
    final String userEmail = authController.isLoggedIn
        ? (authController.currentUser?.email ?? 'No Email')
        : 'No Email';
    // ⭐️ --- END OF FIX --- ⭐️

    return Scaffold(
      appBar: AppBar(title: Text('My Profile', style: AppTextStyle.h2)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // --- User Info Card ---
          Obx(() {
            final String name = authController.userName.value;
            final String avatarUrl = authController.userAvatarUrl.value;
            final String fallbackLetter = name.isNotEmpty
                ? name[0].toUpperCase()
                : 'T';

            return Card(
              elevation: isDark ? 1 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Theme.of(
                        context,
                      ).scaffoldBackgroundColor,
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
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: AppTextStyle.h3),
                          const SizedBox(height: 4),
                          Text(userEmail, style: AppTextStyle.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            '+91 12345 67890', // Placeholder
                            style: AppTextStyle.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.to(() => const EditProfileScreen());
                      },
                      icon: Icon(Icons.edit_outlined, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),

          // --- Menu Options ---
          Text(
            'My Account',
            style: AppTextStyle.bodySmall.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          _buildProfileTile(
            title: 'My Itineraries',
            icon: Icons.map_outlined,
            onTap: () {
              Get.to(() => const ItineraryListScreen());
            },
          ),
          _buildProfileTile(
            title: 'Community',
            icon: Icons.group_outlined,
            onTap: () {
              Get.to(() => const CommunityScreen());
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Tools',
            style: AppTextStyle.bodySmall.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          _buildProfileTile(
            title: 'Currency Converter',
            icon: Icons.currency_exchange_outlined,
            onTap: () {
              Get.to(() => const CurrencyConverterScreen());
            },
          ),
          _buildProfileTile(
            title: 'Emergency',
            icon: Icons.emergency_outlined,
            onTap: () {
              Get.to(() => const EmergencyScreen());
            },
          ),

          const SizedBox(height: 24),
          Text(
            'Settings & Info',
            style: AppTextStyle.bodySmall.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Theme.of(context).cardColor,
              title: Text('Dark Mode', style: AppTextStyle.bodyLarge),
              secondary: Icon(Icons.brightness_6_outlined, color: primaryColor),
              value: themeController.isDarkMode,
              onChanged: (value) {
                themeController.toggleTheme();
              },
            ),
          ),
          const SizedBox(height: 8),
          _buildProfileTile(
            title: 'Language',
            icon: Icons.language_outlined,
            onTap: () {
              Get.to(() => const LanguageSettingsScreen());
            },
          ),
          const SizedBox(height: 8),
          _buildProfileTile(
            title: 'About Us',
            icon: Icons.info_outline,
            onTap: () {
              Get.to(() => const AboutUsScreen());
            },
          ),

          const SizedBox(height: 32),
          // --- Logout Button ---
          Center(
            child: TextButton.icon(
              onPressed: () {
                authController.logout();
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: Text(
                'Log Out',
                style: AppTextStyle.withColor(
                  AppTextStyle.buttonMedium,
                  Colors.red,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Helper widget to build consistent list tiles
  Widget _buildProfileTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Get.theme.primaryColor),
        title: Text(title, style: AppTextStyle.bodyLarge),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
