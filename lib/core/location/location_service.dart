import 'package:geolocator/geolocator.dart';
import '../constants/api_constants.dart';

class LocationService {
  Future<String> getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return ApiConstants.fallbackLocation;
      }
      final position = await Geolocator.getCurrentPosition();
      return '${position.latitude},${position.longitude}';
    } catch (_) {
      return ApiConstants.fallbackLocation;
    }
  }
}
