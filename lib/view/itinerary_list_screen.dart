import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mohan/controllers/home_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/itinerary_setup_screen.dart';

class ItineraryListScreen extends StatelessWidget {
  const ItineraryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Find the controller that already exists
    final HomeController controller = Get.find<HomeController>();
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Itineraries', style: AppTextStyle.h2),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: primaryColor),
            onPressed: () {
              Get.to(
                () => const ItinerarySetupScreen(),
                transition: Transition.downToUp,
              );
            },
          ),
        ],
      ),
      // Use Obx to automatically update the list when data changes
      body: Obx(() {
        if (controller.itineraryList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text('No trips planned yet', style: AppTextStyle.h3),
                const SizedBox(height: 8),
                Text(
                  'Tap the "+" icon to plan your first trip.',
                  style: AppTextStyle.bodyMedium,
                ),
              ],
            ),
          );
        }

        // --- Show the list of trips ---
        return ListView.builder(
          itemCount: controller.itineraryList.length,
          itemBuilder: (context, index) {
            final trip = controller.itineraryList[index];
            final name = trip['name'] as String;
            final startDate = trip['startDate'] as DateTime;
            final endDate = trip['endDate'] as DateTime;
            // Use Supabase 'id' (which is an int) and convert to String
            final docId = trip['id'].toString();
            final format = DateFormat.MMMd(); // e.g., "Nov 6"

            return Dismissible(
              key: Key(docId),
              direction: DismissDirection.endToStart,
              // Call the controller's delete function
              onDismissed: (direction) {
                controller.deleteItinerary(docId);
                Get.snackbar(
                  'Itinerary Removed',
                  '"$name" was deleted.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primaryColor,
                    child: const Icon(
                      Icons.flight_takeoff,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(name, style: AppTextStyle.bodyLarge),
                  subtitle: Text(
                    '${format.format(startDate)} - ${format.format(endDate)}',
                    style: AppTextStyle.bodyMedium,
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Navigate to a details screen for this trip
                    Get.snackbar("Trip", "Tapped on $name");
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
