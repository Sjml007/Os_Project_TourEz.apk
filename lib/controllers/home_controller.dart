import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart'; // ⭐️ 1. IMPORT IMAGE_PICKER
import 'package:mohan/data/attraction_data.dart';
import 'package:mohan/features/home_screen/attraction_card.dart';
import 'package:mohan/features/home_screen/location_service.dart';
import 'package:mohan/utils/attraction_model.dart';

class HomeController extends GetxController {
  // --- SERVICES ---
  final LocationService _locationService = LocationService();
  final PolylinePoints _polylinePoints = PolylinePoints(
    apiKey: 'AIzaSyAzvA-aZGFs173zOr66wbpOnogfNF4sBWU',
  );
  final ImagePicker _imagePicker = ImagePicker(); // ⭐️ 2. ADD IMAGEPICKER

  // --- CONSTANTS ---
  static const CameraPosition kInitialMapPosition = CameraPosition(
    target: LatLng(20.5937, 78.9629),
    zoom: 4,
  );

  // --- UI STATE ---
  final RxInt selectedIndex = 0.obs;

  // --- HOME SCREEN STATE ---
  final RxBool isLoading = true.obs;
  final RxString currentAddress = "Getting location...".obs;
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxList<Attraction> nearbyAttractions = <Attraction>[].obs;
  final List<Attraction> allAttractionsList = allAttractions;

  // --- MAP SCREEN STATE ---
  GoogleMapController? mapController;
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Polyline> polylines = <Polyline>{}.obs;
  final TextEditingController searchController = TextEditingController();
  String _mapLightStyle = '';
  String _mapDarkStyle = '';

  // --- SUPABASE & AUTH ---
  final SupabaseClient _db = Supabase.instance.client;
  late final String _userId;
  StreamSubscription? _itinerarySubscription;

  // --- ITINERARY STATE ---
  final RxList<Map<String, dynamic>> itineraryList =
      <Map<String, dynamic>>[].obs;

  HomeController() {
    _userId = _db.auth.currentUser?.id ?? 'unknown_user';
  }

  @override
  void onInit() {
    super.onInit();
    handleGPSLocation();
    _loadItineraries();
    _loadMapStyles();
  }

  @override
  void onClose() {
    mapController?.dispose();
    _itinerarySubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  // --- ⭐️ ITINERARY LOGIC (SUPABASE) ---
  Future<void> addItinerary(Map<String, dynamic> newItinerary) async {
    if (_userId == 'unknown_user') {
      Get.snackbar("Error", "You must be logged in to save a trip.");
      return;
    }
    final dataToSave = {
      'user_id': _userId,
      'name': newItinerary['name'],
      'start_date': (newItinerary['startDate'] as DateTime).toIso8601String(),
      'end_date': (newItinerary['endDate'] as DateTime).toIso8601String(),
    };
    try {
      await _db.from('itineraries').insert(dataToSave);
    } catch (e) {
      debugPrint("Error saving itinerary: $e");
      Get.snackbar("Error", "Could not save itinerary. $e");
    }
  }

  Future<void> deleteItinerary(String docId) async {
    if (_userId == 'unknown_user') return;
    try {
      await _db.from('itineraries').delete().eq('id', int.parse(docId));
    } catch (e) {
      debugPrint("Error deleting itinerary: $e");
      Get.snackbar("Error", "Could not delete itinerary.");
    }
  }

  void _loadItineraries() {
    if (_userId == 'unknown_user') return;
    _itinerarySubscription = _db
        .from('itineraries')
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId)
        .listen(
          (data) {
            final List<Map<String, dynamic>> loadedList = [];
            for (var item in data) {
              // ignore: unnecessary_cast
              final mapItem = item as Map<String, dynamic>;
              mapItem['startDate'] = DateTime.parse(mapItem['start_date']);
              mapItem['endDate'] = DateTime.parse(mapItem['end_date']);
              loadedList.add(mapItem);
            }
            itineraryList.value = loadedList;
          },
          onError: (error) {
            debugPrint("Error loading itineraries: $error");
            Get.snackbar("Error", "Could not load trips.");
          },
        );
  }

  Map<String, dynamic>? get activeItinerary {
    if (itineraryList.isEmpty) return null;
    try {
      return itineraryList.firstWhere(
        (trip) => (trip['endDate'] as DateTime).isAfter(DateTime.now()),
      );
    } catch (e) {
      return null;
    }
  }

  double get itineraryProgress {
    if (activeItinerary == null) return 0.0;
    try {
      final startDate = activeItinerary!['startDate'] as DateTime;
      final endDate = activeItinerary!['endDate'] as DateTime;
      final totalDuration = endDate.difference(startDate).inDays;
      final elapsedDuration = DateTime.now().difference(startDate).inDays;
      if (totalDuration <= 0) return 1.0;
      if (elapsedDuration < 0) return 0.0;
      double progress = elapsedDuration / totalDuration;
      return progress.clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  String get itineraryProgressString {
    if (activeItinerary == null) return "";
    try {
      final startDate = activeItinerary!['startDate'] as DateTime;
      final endDate = activeItinerary!['endDate'] as DateTime;
      final totalDays = endDate.difference(startDate).inDays;
      final currentDay = DateTime.now().difference(startDate).inDays + 1;
      if (currentDay < 1) return "Trip hasn't started";
      if (currentDay > totalDays) return "Trip finished";
      return "Day $currentDay of $totalDays";
    } catch (e) {
      return "Error";
    }
  }

  // --- 🌍 LOCATION & DATA LOGIC ---
  Future<void> handleGPSLocation() async {
    isLoading.value = true;
    currentAddress.value = "Getting location...";
    try {
      final Position position = await _locationService.determinePosition();
      await _updateLocationState(position);
    } catch (e) {
      isLoading.value = false;
      currentAddress.value = e.toString();
      Get.snackbar("Location Error", e.toString());
    }
  }

  Future<void> _updateLocationState(
    Position position, {
    String? manualAddress,
  }) async {
    currentPosition.value = position;
    final String address =
        manualAddress ?? await _locationService.getAddressFromLatLng(position);
    final List<Attraction> nearby = _locationService.filterNearbyAttractions(
      position,
      allAttractions,
    );
    currentAddress.value = address;
    nearbyAttractions.value = nearby;
    isLoading.value = false;
  }

  String calculateDistanceString(Attraction attraction) {
    if (currentPosition.value == null) return "-- km";
    return _locationService.getDistanceString(
      currentPosition.value!,
      attraction,
    );
  }

  void showChangeLocationDialog() {
    final TextEditingController textController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text("Change Location"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                labelText: "Enter city or address in India",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              icon: const Icon(Icons.my_location),
              label: const Text("Use Current Location"),
              onPressed: () {
                Get.back();
                handleGPSLocation();
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final String newAddress = textController.text.trim();
              if (newAddress.isEmpty) return;
              Get.back();
              isLoading.value = true;
              try {
                Position newPosition = await _locationService
                    .getPositionFromAddress(newAddress);
                _updateLocationState(newPosition, manualAddress: newAddress);
              } catch (e) {
                Get.snackbar("Error", e.toString());
                isLoading.value = false;
              }
            },
            child: const Text("Go"),
          ),
        ],
      ),
    );
  }

  // --- 🗺️ MAP LOGIC ---
  Future<void> _loadMapStyles() async {
    _mapLightStyle = await rootBundle.loadString(
      'assets/map_styles/light.json',
    );
    _mapDarkStyle = await rootBundle.loadString('assets/map_styles/dark.json');
    setMapStyle();
  }

  void setMapStyle() {
    if (mapController == null) return;
    final isDark = Get.isDarkMode;
    if (isDark) {
      mapController!.setMapStyle(_mapDarkStyle);
    } else {
      mapController!.setMapStyle(
        _mapLightStyle.isEmpty ? null : _mapLightStyle,
      );
    }
  }

  Future<void> searchLocation() async {
    final String address = searchController.text.trim();
    if (address.isEmpty) return;
    try {
      List<Location> locations = await locationFromAddress("$address, India");
      if (locations.isEmpty) {
        Get.snackbar("Error", "Location not found.");
        return;
      }
      final location = locations.first;
      final newPosition = LatLng(location.latitude, location.longitude);
      markers.clear();
      polylines.clear();
      markers.add(
        Marker(
          markerId: const MarkerId('searchedLocation'),
          position: newPosition,
          infoWindow: InfoWindow(title: address),
        ),
      );
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(newPosition, 14));
      FocusScope.of(Get.context!).unfocus();
    } catch (e) {
      debugPrint("Error searching location: $e");
      Get.snackbar("Error", "Failed to find location: $e");
    }
  }

  Future<void> goToCurrentUserLocation() async {
    try {
      final position = await _locationService.determinePosition();
      final userLocation = LatLng(position.latitude, position.longitude);
      markers.clear();
      polylines.clear();
      markers.add(
        Marker(
          markerId: const MarkerId('currentUserLocation'),
          position: userLocation,
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(userLocation, 15),
      );
    } catch (e) {
      Get.snackbar("Location Error", e.toString());
    }
  }

  // --- 🧭 NAVIGATION & UI LOGIC ---
  Future<void> getDirections(Attraction attraction) async {
    if (currentPosition.value == null) {
      Get.snackbar("Error", "Can't get directions without your location.");
      return;
    }
    polylines.clear();
    final LatLng origin = LatLng(
      currentPosition.value!.latitude,
      currentPosition.value!.longitude,
    );
    final LatLng destination = LatLng(
      attraction.latitude,
      attraction.longitude,
    );
    List<LatLng> polylineCoordinates = [];
    try {
      PolylineResult result = await _polylinePoints.getRouteBetweenCoordinates(
        request: PolylineRequest(
          origin: PointLatLng(origin.latitude, origin.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          mode: TravelMode.driving,
        ),
      );
      if (result.points.isNotEmpty) {
        for (var point in result.points) {
          polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        }
      } else {
        Get.snackbar("Error", "No route found.");
        return;
      }
      Polyline polyline = Polyline(
        polylineId: const PolylineId('route'),
        color: Get.theme.primaryColor,
        points: polylineCoordinates,
        width: 5,
      );
      polylines.add(polyline);
    } catch (e) {
      debugPrint("Error getting directions: $e");
      Get.snackbar("Error", "Could not fetch directions. Check API key?");
    }
  }

  void navigateToAttractionInMap(Attraction attraction) {
    if (currentPosition.value == null) {
      Get.snackbar("Error", "Please enable location to get directions.");
      handleGPSLocation();
      return;
    }
    final startPoint = LatLng(
      currentPosition.value!.latitude,
      currentPosition.value!.longitude,
    );
    final endPoint = LatLng(attraction.latitude, attraction.longitude);
    markers.clear();
    polylines.clear();
    markers.add(
      Marker(
        markerId: const MarkerId('currentUserLocation'),
        position: startPoint,
        infoWindow: const InfoWindow(title: 'Your Location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );
    markers.add(
      Marker(
        markerId: MarkerId(attraction.id),
        position: endPoint,
        infoWindow: InfoWindow(
          title: attraction.name,
          snippet: attraction.description.length > 50
              ? "${attraction.description.substring(0, 50)}..."
              : attraction.description,
        ),
      ),
    );
    selectedIndex.value = 1; // Switch to the Map Tab
    mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            startPoint.latitude < endPoint.latitude
                ? startPoint.latitude
                : endPoint.latitude,
            startPoint.longitude < endPoint.longitude
                ? startPoint.longitude
                : endPoint.longitude,
          ),
          northeast: LatLng(
            startPoint.latitude > endPoint.latitude
                ? startPoint.latitude
                : endPoint.latitude,
            startPoint.longitude > endPoint.longitude
                ? startPoint.longitude
                : endPoint.longitude,
          ),
        ),
        100.0,
      ),
    );
    getDirections(attraction);
  }

  void showAttractionDetails(Attraction attraction) {
    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: AttractionDetailCard(
          attraction: attraction,
          distance: calculateDistanceString(attraction),
          onNavigate: (attr) {
            Get.back();
            navigateToAttractionInMap(attr);
          },
        ),
      ),
    );
  }

  void onBottomNavItemTapped(int index) {
    if (index == 2) {
      _showPlusMenu(Get.context!);
    } else {
      selectedIndex.value = index;
      if (index == 1) {
        setMapStyle();
      }
    }
  }

  Future<void> shareCurrentLocation() async {
    if (currentPosition.value == null) {
      Get.snackbar("Error", "Could not get your location to share.");
      handleGPSLocation();
      return;
    }
    final String address = currentAddress.value;
    final double lat = currentPosition.value!.latitude;
    final double lng = currentPosition.value!.longitude;
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    final String shareText =
        "Here's my current location:\n\n$address\n\n$googleMapsUrl";
    await Share.share(shareText);
  }

  // ⭐️ 3. NEW FUNCTION TO OPEN CAMERA
  Future<void> openCamera() async {
    try {
      final XFile? imageFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 80,
      );

      if (imageFile != null) {
        // We have the file!
        debugPrint("Image picked from camera: ${imageFile.path}");
        Get.snackbar("Success", "Image captured! Path: ${imageFile.path}");
      } else {
        debugPrint("User cancelled camera.");
      }
    } catch (e) {
      debugPrint("Error opening camera: $e");
      Get.snackbar("Camera Error", "Could not open camera: $e");
    }
  }

  void _showPlusMenu(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final centerButtonX = screenWidth / 2;
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (BuildContext context) {
        return Stack(
          children: <Widget>[
            Positioned(
              left: centerButtonX - 100,
              right: screenWidth - centerButtonX - 100,
              bottom: kBottomNavigationBarHeight + 10,
              child: Material(
                color: Colors.transparent,
                child: Center(
                  child: SizedBox(
                    width: 200,
                    height: 100,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: List.generate(3, (index) {
                        final angle = pi * (-90 + (index - 1) * 60) / 180;
                        final radius = 60.0;
                        return Transform.translate(
                          offset: Offset(
                            radius * cos(angle),
                            radius * sin(angle),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                              // ⭐️ 4. UPDATE ONTAP LOGIC
                              if (index == 0) {
                                openCamera(); // Call the new camera function
                              } else if (index == 1) {
                                debugPrint(
                                  "Tapped Menu Item 2 (Edit Location)",
                                );
                              } else if (index == 2) {
                                shareCurrentLocation();
                              }
                            },
                            customBorder: const CircleBorder(),
                            child: CircleAvatar(
                              radius: 25,
                              backgroundColor: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.9),
                              child: Icon(
                                [
                                  Icons.camera_alt_outlined,
                                  Icons.edit_location_alt_outlined,
                                  Icons.share_outlined,
                                ][index],
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
