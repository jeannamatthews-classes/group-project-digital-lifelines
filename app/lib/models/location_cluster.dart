import 'photo_location.dart';

class LocationCluster {
  final double latitude;
  final double longitude;
  final List<PhotoLocation> locations;

  const LocationCluster({
    required this.latitude,
    required this.longitude,
    required this.locations,
  });

  int get count => locations.length;

  String get displayName {
    if (locations.isNotEmpty) {
      return locations.first.displayName;
    }

    return 'Location';
  }
}
