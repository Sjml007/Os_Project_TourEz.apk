import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
// ⭐️ Import url_launcher
import 'package:url_launcher/url_launcher.dart';
import 'package:mohan/utils/attraction_model.dart'; // Ensure path is correct
import 'package:mohan/utils/app_teststyle.dart';
import 'dart:math' show cos, sqrt, asin;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _currentAddress = "Getting location...";
  Position? _currentPosition;
  bool _isLoading = true;
  List<Attraction> _nearbyAttractions =
      []; // This will hold filtered results eventually

  // Mock data remains the same
  final List<Attraction> _allAttractions = [
    // Renamed to clarify it holds all data
    Attraction(
      id: '1',
      name: 'Taj Mahal',
      description: 'An ivory-white marble mausoleum on the Yamuna river.',
      imageUrl: 'https://picsum.photos/id/1018/200/200',
      latitude: 27.1751, // Agra
      longitude: 78.0421,
    ),
    Attraction(
      id: '2',
      name: 'Gateway of India',
      description: 'An arch-monument built in the early 20th century.',
      imageUrl: 'https://picsum.photos/id/1025/200/200',
      latitude: 18.9220, // Mumbai
      longitude: 72.8347,
    ),
    Attraction(
      id: '3',
      name: 'Hawa Mahal',
      description: 'A palace in Jaipur, known for its intricate facade.',
      imageUrl: 'https://picsum.photos/id/1043/200/200',
      latitude: 26.9239, // Jaipur
      longitude: 75.8267,
    ),
    Attraction(
      id: '4',
      name: 'Victoria Memorial',
      description:
          'A large marble building in Kolkata, dedicated to Queen Victoria.',
      imageUrl: 'https://picsum.photos/id/1044/200/200',
      latitude: 22.5448, // Kolkata
      longitude: 88.3426,
    ),
    Attraction(
      id: '5',
      name: 'Marina Beach',
      description: 'A popular beach and a famous landmark in Chennai.',
      imageUrl: 'https://picsum.photos/id/1015/200/200',
      latitude: 13.0478, // Chennai
      longitude: 80.2828,
    ),
    Attraction(
      id: '6',
      name: 'Kapaleeshwarar',
      description:
          'An ancient Hindu temple dedicated to Lord Shiva in Chennai.',
      imageUrl: 'https://picsum.photos/id/1040/200/200',
      latitude: 13.0339, // Chennai
      longitude: 80.2705,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  // Gets GPS location
  Future<void> _determinePosition() async {
    if (mounted) {
      setState(() {
        _isLoading = true; // Show loading indicator
        _currentAddress = "Getting location...";
      });
    }

    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _currentAddress = "Location services are disabled.";
          _isLoading = false;
        });
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _currentAddress = "Location permissions are denied.";
            _isLoading = false;
          });
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _currentAddress = "Location permissions permanently denied.";
          _isLoading = false;
        });
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      // If position is fetched successfully, update the state
      _updateLocationState(position);
    } catch (e) {
      debugPrint("Error getting location: $e");
      if (mounted) {
        setState(() {
          _currentAddress = "Failed to get location.";
          _isLoading = false;
        });
      }
    }
  }

  // Updates state based on a Position object (used by GPS and manual entry)
  Future<void> _updateLocationState(
    Position position, {
    String? manualAddress,
  }) async {
    if (!mounted) return;

    setState(() {
      _currentPosition = position;
      _isLoading = true; // Show loading while processing address/attractions
    });

    // If a manual address was provided, use it directly. Otherwise, get from coordinates.
    if (manualAddress != null) {
      if (mounted) {
        setState(() {
          _currentAddress = manualAddress;
        });
      }
    } else {
      await _getAddressFromLatLng(position); // Fetch address from GPS coords
    }

    _filterNearbyAttractions(
      position,
    ); // Filter attractions based on new position
  }

  // Convert coordinates to a readable address
  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks[0];
      if (mounted) {
        setState(() {
          _currentAddress =
              "${place.locality ?? place.subAdministrativeArea}, ${place.administrativeArea ?? place.country}";
        });
      }
    } catch (e) {
      debugPrint("Error getting address: $e");
      if (mounted) {
        setState(() => _currentAddress = "Could not get address");
      }
    }
  }

  // Filters the main list based on distance (example: show only within 500km)
  void _filterNearbyAttractions(Position position) {
    const double maxDistanceKm = 500.0; // Example distance threshold
    List<Attraction> filteredList = [];

    for (var attraction in _allAttractions) {
      double distance = _calculateDistanceValue(position, attraction);
      if (distance <= maxDistanceKm) {
        filteredList.add(attraction);
      }
    }

    // Sort by distance (optional)
    filteredList.sort(
      (a, b) => _calculateDistanceValue(
        position,
        a,
      ).compareTo(_calculateDistanceValue(position, b)),
    );

    if (mounted) {
      setState(() {
        _nearbyAttractions = filteredList;
        _isLoading = false; // Done loading/filtering
      });
    }
  }

  // Calculate distance value (double)
  double _calculateDistanceValue(Position currentPos, Attraction attraction) {
    var p = 0.017453292519943295;
    var c = cos;
    var a =
        0.5 -
        c((attraction.latitude - currentPos.latitude) * p) / 2 +
        c(currentPos.latitude * p) *
            c(attraction.latitude * p) *
            (1 - c((attraction.longitude - currentPos.longitude) * p)) /
            2;
    return 12742 * asin(sqrt(a)); // Distance in km
  }

  // Calculate distance string (e.g., "123 km")
  String _calculateDistanceString(Attraction attraction) {
    if (_currentPosition == null) return "-- km";
    double distanceInKm = _calculateDistanceValue(
      _currentPosition!,
      attraction,
    );
    return "${distanceInKm.toStringAsFixed(0)} km";
  }

  // Show the pop-up detail dialog
  void _showAttractionDetails(Attraction attraction) {
    // ⭐️ Use showDialog for a centered pop-up
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        // Use AlertDialog for standard dialog appearance
        return AlertDialog(
          contentPadding: EdgeInsets.zero, // Remove default padding
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: AttractionDetailCard(
            // Use your existing card widget
            attraction: attraction,
            distance: _calculateDistanceString(attraction),
          ),
        );
      },
    );
  }

  // Show dialog to change location manually
  void _showChangeLocationDialog() {
    final TextEditingController textController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Change Location"),
          content: Column(
            mainAxisSize: MainAxisSize.min, // Shrink wrap content
            children: [
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  labelText: "Enter city or address",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              // ⭐️ Button to use current GPS location
              OutlinedButton.icon(
                icon: const Icon(Icons.my_location),
                label: const Text("Use Current Location"),
                onPressed: () {
                  Navigator.of(dialogContext).pop(); // Close dialog first
                  _determinePosition(); // Re-fetch GPS location
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40), // Make button wider
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final String newAddress = textController.text.trim();
                if (newAddress.isEmpty) return;

                Navigator.of(dialogContext).pop(); // Close dialog immediately

                if (mounted) {
                  setState(() => _isLoading = true); // Show loading
                }

                try {
                  List<Location> locations = await locationFromAddress(
                    newAddress,
                  );
                  if (locations.isEmpty) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Could not find location"),
                        ),
                      );
                      setState(() => _isLoading = false);
                    }
                    return;
                  }

                  final location = locations.first;
                  final newPosition = Position(
                    /* ... create Position object ... */
                    latitude: location.latitude,
                    longitude: location.longitude,
                    timestamp: DateTime.now(),
                    accuracy: 100.0,
                    altitude: 0.0,
                    altitudeAccuracy: 1.0,
                    heading: 0.0,
                    headingAccuracy: 1.0,
                    speed: 0.0,
                    speedAccuracy: 0.0,
                  );

                  // Update state using the helper function
                  _updateLocationState(newPosition, manualAddress: newAddress);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Failed to change location."),
                      ),
                    );
                    setState(() => _isLoading = false);
                  }
                  debugPrint(e.toString());
                }
              },
              child: const Text("Go"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor; // Get primary color

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        // Welcome Text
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
                      ),
                      const SizedBox(height: 8),
                      // ⭐️ Location Row - Now pressable
                      InkWell(
                        onTap: _showChangeLocationDialog,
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
                                  _currentAddress,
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

                      // Horizontal List
                      _nearbyAttractions.isEmpty && !_isLoading
                          ? const Center(
                              child: Text("No attractions found nearby."),
                            ) // Show message if list is empty
                          : SizedBox(
                              height: 160,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _nearbyAttractions.length,
                                itemBuilder: (context, index) {
                                  final attraction = _nearbyAttractions[index];
                                  return AttractionStoryItem(
                                    attraction: attraction,
                                    distance: _calculateDistanceString(
                                      attraction,
                                    ),
                                    onTap: () =>
                                        _showAttractionDetails(attraction),
                                  );
                                },
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// Widget for the "story" item
class AttractionStoryItem extends StatelessWidget {
  final Attraction attraction;
  final String distance;
  final VoidCallback onTap;

  const AttractionStoryItem({
    super.key,
    required this.attraction,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage(attraction.imageUrl),
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 8),
            Text(
              attraction.name,
              style: AppTextStyle.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4), // Small spacing
            // ⭐️ Distance with background color
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                distance,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodySmall,
                  Colors.white,
                ), // White text
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget for the pop-up detail card
class AttractionDetailCard extends StatelessWidget {
  final Attraction attraction;
  final String distance;

  const AttractionDetailCard({
    super.key,
    required this.attraction,
    required this.distance,
  });

  // ⭐️ Function to launch maps
  Future<void> _launchMaps(BuildContext context) async {
    // Universal Maps URL - works on iOS and Android
    final query = Uri.encodeComponent(
      '${attraction.latitude},${attraction.longitude}',
    );
    final googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$query",
    );
    final appleMapsUrl = Uri.parse("https://maps.apple.com/?q=$query");

    if (await canLaunchUrl(googleMapsUrl)) {
      // Prefer Google Maps if available
      await launchUrl(googleMapsUrl);
    } else if (await canLaunchUrl(appleMapsUrl)) {
      // Fallback to Apple Maps
      await launchUrl(appleMapsUrl);
    } else {
      // Handle case where no map app can be launched
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open map application.')),
        );
      }
      debugPrint('Could not launch map.');
    }
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ Made the card slightly smaller and scrollable
    return Container(
      padding: const EdgeInsets.all(20), // Reduced padding slightly
      width: MediaQuery.of(context).size.width * 0.8, // Control width
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Fit content vertically
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  attraction.imageUrl,
                  width: 180,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 180,
                    height: 120,
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image, color: Colors.grey[600]),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 180,
                      height: 120,
                      color: Colors.grey[300],
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(attraction.name, style: AppTextStyle.h2),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: Theme.of(context).primaryColor,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(distance, style: AppTextStyle.bodyMedium),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              attraction.description,
              style: AppTextStyle.withColor(
                AppTextStyle.bodyMedium,
                Colors.grey[700]!,
              ), // Darker grey
            ),
            const SizedBox(height: 20), // Spacing before button
            // ⭐️ Navigation Button
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.navigation_outlined),
                label: const Text('Navigate'),
                onPressed: () => _launchMaps(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
