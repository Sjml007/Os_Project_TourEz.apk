import 'package:flutter/material.dart';

// import 'package.flutter/material.dart';
// import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:mohan/controllers/home_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';

class MapScreen extends StatelessWidget {
  final CameraPosition initialPosition;
  final Function(GoogleMapController) onMapCreated;
  final VoidCallback onGoToMePressed;
  final TextEditingController searchController;
  final VoidCallback onSearchPressed;

  const MapScreen({
    super.key,
    required this.initialPosition,
    required this.onMapCreated,
    required this.onGoToMePressed,
    required this.searchController,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: initialPosition,
          zoomControlsEnabled: false,
          onMapCreated: onMapCreated,
          myLocationButtonEnabled: false,
          myLocationEnabled: true,
          padding: const EdgeInsets.only(top: 80.0),
        ),

        Positioned(
          top: 10.0,
          left: 15.0,
          right: 15.0,
          child: _buildMapSearchField(context),
        ),

        // --- Go To Me Button (Unchanged) ---
        Positioned(
          bottom: 30.0,
          right: 15.0,
          child: FloatingActionButton(
            onPressed: onGoToMePressed,
            backgroundColor: Theme.of(context).primaryColor,
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // Helper widget for the search bar (Unchanged)
  Widget _buildMapSearchField(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 4.0,
      color: Theme.of(context).cardColor,
      child: TextField(
        controller: searchController,
        style: AppTextStyle.bodyMedium.copyWith(
          color: Theme.of(context).textTheme.bodyLarge!.color,
        ),
        decoration: InputDecoration(
          hintText: 'Search for a location...',
          hintStyle: AppTextStyle.bodyMedium.copyWith(color: Colors.grey),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0.0,
            horizontal: 20.0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30.0),
            borderSide: BorderSide.none,
          ),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search),
            onPressed: onSearchPressed,
          ),
        ),
        onSubmitted: (value) => onSearchPressed(),
      ),
    );
  }
}
