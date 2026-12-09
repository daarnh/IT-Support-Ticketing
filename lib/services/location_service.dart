import 'package:geolocator/geolocator.dart';

class LocationCaptureResult {
  const LocationCaptureResult({
    this.latitude,
    this.longitude,
    this.errorMessage,
  });

  final double? latitude;
  final double? longitude;
  final String? errorMessage;

  bool get isSuccess => latitude != null && longitude != null && errorMessage == null;
}

abstract class LocationProvider {
  Future<LocationCaptureResult> captureCurrentLocation();
}

class GeolocatorLocationProvider implements LocationProvider {
  @override
  Future<LocationCaptureResult> captureCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationCaptureResult(
          errorMessage: 'Location services are disabled on this device.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationCaptureResult(
            errorMessage: 'Location permission was denied.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationCaptureResult(
          errorMessage: 'Location permission is permanently denied in system settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      return LocationCaptureResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      return LocationCaptureResult(
        errorMessage: 'Failed to capture GPS coordinates: $e',
      );
    }
  }
}
