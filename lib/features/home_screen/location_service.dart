// lib/features/location_service.dart
import 'package:flutter/foundation.dart'; // ⭐️ ADD THIS IMPORT
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mohan/utils/attraction_model.dart';
import 'dart:math' show cos, sqrt, asin;

class LocationService {
  /// Fetches the user's current GPS position.
  /// Throws an exception if permissions are denied or services are disabled.
  Future<Position> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    // When permissions are granted, get the position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Converts a [Position] object into a formatted address string.
  /// Prioritizes Indian locations.
  Future<String> getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark? indiaPlace;
      for (var place in placemarks) {
        if (place.country == 'India' || place.isoCountryCode == 'IN') {
          indiaPlace = place;
          break;
        }
      }

      Placemark place =
          indiaPlace ?? (placemarks.isNotEmpty ? placemarks[0] : Placemark());

      String address =
          "${place.locality ?? place.subAdministrativeArea ?? place.administrativeArea ?? 'Unknown City'}, ${place.administrativeArea ?? 'India'}";

      if (place.country != null &&
          place.country != 'India' &&
          place.isoCountryCode != 'IN') {
        address += " (Outside India)";
      }
      return address;
    } catch (e) {
      debugPrint("Error getting address: $e"); // ⭐️ Now this will work
      return "Could not get address";
    }
  }

  /// Converts a text address into a [Position] object.
  /// Forces search within India.
  Future<Position> getPositionFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress("$address, India");
      if (locations.isEmpty) {
        throw Exception("Could not find location in India.");
      }

      final location = locations.first;
      return Position(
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
    } catch (e) {
      debugPrint(
        "Error getting position from address: $e",
      ); // ⭐️ Now this will work
      throw Exception("Failed to change location.");
    }
  }

  /// Calculates the distance in KM between two points.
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
    return 12742 * asin(sqrt(a));
  }

  /// Returns a formatted distance string (e.g., "123 km").
  String getDistanceString(Position currentPosition, Attraction attraction) {
    double distanceInKm = _calculateDistanceValue(currentPosition, attraction);
    return "${distanceInKm.toStringAsFixed(0)} km";
  }

  /// Filters a list of attractions to find those within [maxDistanceKm].
  List<Attraction> filterNearbyAttractions(
    Position position,
    List<Attraction> allAttractions, {
    double maxDistanceKm = 150.0,
  }) {
    List<Attraction> filteredList = [];

    for (var attraction in allAttractions) {
      double distance = _calculateDistanceValue(position, attraction);
      if (distance <= maxDistanceKm) {
        filteredList.add(attraction);
      }
    }

    filteredList.sort(
      (a, b) => _calculateDistanceValue(
        position,
        a,
      ).compareTo(_calculateDistanceValue(position, b)),
    );

    return filteredList;
  }
}
