import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mohan/controllers/home_controller.dart';
// import 'package:mohan/utils/attraction_model.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/map_screen.dart';
import 'package:mohan/view/community_screen.dart';
import 'package:mohan/view/profile_screen.dart';
import 'package:mohan/features/home_screen/attraction_story_item.dart';
import 'package:mohan/view/itinerary_list_screen.dart';
import 'package:mohan/view/widgets/app_drawer.dart'; // ⭐️ Import the drawer

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ⭐️ Initialize the controller
    final HomeController controller = Get.put(HomeController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    final List<Widget> widgetOptions = <Widget>[
      HomeScreenContent(controller: controller),
      // ⭐️ Pass search parameters to MapScreen
      MapScreen(
        initialPosition: HomeController.kInitialMapPosition,
        onMapCreated: (mapController) {
          controller.mapController = mapController;
          controller.setMapStyle();
        },
        onGoToMePressed: controller.goToCurrentUserLocation,
        searchController: controller.searchController,
        onSearchPressed: controller.searchLocation,
      ),
      Container(), // For the "Add" button placeholder
      const CommunityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        title: Obx(
          () => controller.selectedIndex.value == 0
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Welcome to ', style: AppTextStyle.h2),
                    Text(
                      'TourEz',
                      style: AppTextStyle.withColor(
                        AppTextStyle.h2,
                        primaryColor,
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ),
      // ⭐️ Add the drawer
      drawer: const AppDrawer(),
      body: Obx(
        () => Center(
          child: widgetOptions.elementAt(controller.selectedIndex.value),
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              label: 'Maps',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle, size: 40),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.group_outlined),
              label: 'Community',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
          currentIndex: controller.selectedIndex.value,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          onTap: controller.onBottomNavItemTapped,
        ),
      ),
    );
  }
}

// --- HomeScreenContent Widget ---
class HomeScreenContent extends StatelessWidget {
  final HomeController controller;
  const HomeScreenContent({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Obx(
      () => controller.isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: controller.handleGPSLocation,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                children: [
                  InkWell(
                    onTap: controller.showChangeLocationDialog,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: primaryColor,
                            size: 35,
                          ),
                          Flexible(
                            child: Text(
                              controller.currentAddress.value,
                              style: AppTextStyle.h3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.edit_outlined,
                            color: Colors.grey,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Nearby Attractions', style: AppTextStyle.h3),
                  const SizedBox(height: 16),
                  Obx(
                    () =>
                        controller.nearbyAttractions.isEmpty &&
                            !controller.isLoading.value
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Text(
                                "No attractions found within 150km. Try changing location.",
                              ),
                            ),
                          )
                        : SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.nearbyAttractions.length,
                              itemBuilder: (context, index) {
                                final attraction =
                                    controller.nearbyAttractions[index];
                                return AttractionStoryItem(
                                  attraction: attraction,
                                  distance: controller.calculateDistanceString(
                                    attraction,
                                  ),
                                  onTap: () => controller.showAttractionDetails(
                                    attraction,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                  Text('My Itinerary', style: AppTextStyle.h3),
                  const SizedBox(height: 16),
                  Obx(() {
                    if (controller.activeItinerary == null) {
                      return _buildPlannerPrompt(context, controller);
                    } else {
                      return _buildPlannerProgress(context, controller);
                    }
                  }),
                  const SizedBox(height: 20),
                  Text(
                    'Explore India',
                    style: AppTextStyle.withColor(
                      AppTextStyle.h3,
                      Theme.of(context).textTheme.bodyLarge!.color!,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.allAttractionsList.length,
                      itemBuilder: (context, index) {
                        final attraction = controller.allAttractionsList[index];
                        return AttractionStoryItem(
                          attraction: attraction,
                          distance: controller.calculateDistanceString(
                            attraction,
                          ),
                          onTap: () =>
                              controller.showAttractionDetails(attraction),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildPlannerPrompt(BuildContext context, HomeController controller) {
    final primaryColor = Theme.of(context).primaryColor;
    return InkWell(
      onTap: () {
        Get.to(() => const ItineraryListScreen());
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: primaryColor, size: 30),
            const SizedBox(height: 8),
            Text(
              "Plan a new trip",
              style: AppTextStyle.withColor(
                AppTextStyle.bodyLarge,
                primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannerProgress(
    BuildContext context,
    HomeController controller,
  ) {
    final primaryColor = Theme.of(context).primaryColor;
    final planName = controller.activeItinerary!['name'] ?? "My Trip";
    final progress = controller.itineraryProgress;
    final progressString = controller.itineraryProgressString;

    return InkWell(
      onTap: () {
        Get.to(() => const ItineraryListScreen());
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(planName, style: AppTextStyle.h3),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(progressString, style: AppTextStyle.bodyMedium),
                Text(
                  "${(progress * 100).toStringAsFixed(0)}%",
                  style: AppTextStyle.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Theme.of(context).dividerColor,
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
