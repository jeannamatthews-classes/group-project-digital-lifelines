import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../database/db_helper.dart';
import '../../models/photo_location.dart';
import 'places_timeline_view.dart';

enum PlacesView { map, timeline }

class PlacesMapScreen extends StatefulWidget {
  const PlacesMapScreen({super.key});

  @override
  State<PlacesMapScreen> createState() => _PlacesMapScreenState();
}

class _PlacesMapScreenState extends State<PlacesMapScreen> {
  PlacesView _selectedView = PlacesView.map;

  static const double _clusterRadiusMeters = 500;

  final MapController _mapController = MapController();
  final DBHelper _dbHelper = DBHelper.instance;
  final Distance _distance = Distance();

  List<PhotoLocation> _locations = [];
  List<_LocationCluster> _clusters = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final locations = await _dbHelper.getPhotoLocations();
      final clusters = _clusterLocations(locations);

      if (!mounted) return;

      setState(() {
        _locations = locations;
        _clusters = clusters;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<_LocationCluster> _clusterLocations(List<PhotoLocation> locations) {
    final clusters = <_LocationCluster>[];

    for (final location in locations) {
      _LocationCluster? matchingCluster;

      for (final cluster in clusters) {
        final distanceMeters = _distance.as(
          LengthUnit.Meter,
          LatLng(location.latitude, location.longitude),
          LatLng(cluster.latitude, cluster.longitude),
        );

        if (distanceMeters <= _clusterRadiusMeters) {
          matchingCluster = cluster;
          break;
        }
      }

      if (matchingCluster == null) {
        clusters.add(_LocationCluster(locations: [location]));
      } else {
        matchingCluster.locations.add(location);
      }
    }

    return clusters;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Places'),
        actions: [
          IconButton(
            onPressed: _loadLocations,
            tooltip: 'Refresh locations',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<PlacesView>(
              segments: const [
                ButtonSegment<PlacesView>(
                  value: PlacesView.map,
                  icon: Icon(Icons.map),
                  label: Text('Map'),
                ),
                ButtonSegment<PlacesView>(
                  value: PlacesView.timeline,
                  icon: Icon(Icons.timeline),
                  label: Text('Timeline'),
                ),
              ],
              selected: {_selectedView},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedView = selection.first;
                });
              },
            ),
          ),
          Expanded(
            child: _selectedView == PlacesView.map
                ? _buildBody()
                : PlacesTimelineView(locations: _locations),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          'Could not load places:\n$_errorMessage',
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_locations.isEmpty || _clusters.isEmpty) {
      return const Center(
        child: Text(
          'No location data found.\n'
          'Import a Digital Lifelines JSON file containing '
          'latitude and longitude.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(
              _clusters.first.latitude,
              _clusters.first.longitude,
            ),
            initialZoom: 5,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.digital_lifelines.app',
            ),
            MarkerLayer(
              markers: _clusters.map((cluster) {
                return Marker(
                  point: LatLng(cluster.latitude, cluster.longitude),
                  width: 60,
                  height: 60,
                  child: GestureDetector(
                    onTap: () {
                      _showClusterDetails(cluster);
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.location_pin,
                          size: 50,
                          color: Colors.red,
                        ),
                        if (cluster.count > 1)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 24,
                                minHeight: 24,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${cluster.count}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            SimpleAttributionWidget(
              source: const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        Positioned(
          right: 20,
          top: 20,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'zoomIn',
                onPressed: () {
                  final camera = _mapController.camera;

                  _mapController.move(camera.center, camera.zoom + 1);
                },
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'zoomOut',
                onPressed: () {
                  final camera = _mapController.camera;

                  _mapController.move(camera.center, camera.zoom - 1);
                },
                child: const Icon(Icons.remove),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showClusterDetails(_LocationCluster cluster) {
    final sortedLocations = List<PhotoLocation>.from(cluster.locations);

    sortedLocations.sort((a, b) {
      final dateA = a.dateTaken;
      final dateB = b.dateTaken;

      if (dateA == null && dateB == null) {
        return 0;
      }

      if (dateA == null) {
        return 1;
      }

      if (dateB == null) {
        return -1;
      }

      return dateA.compareTo(dateB);
    });

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            cluster.count == 1
                ? cluster.displayName
                : '${cluster.displayName} • ${cluster.count} photos',
          ),
          content: SizedBox(
            width: 450,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 450),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sortedLocations.length,
                separatorBuilder: (context, index) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  final location = sortedLocations[index];

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(
                      location.dateTaken != null
                          ? _formatDate(location.dateTaken!)
                          : 'Unknown date',
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (location.city != null &&
                            location.city!.trim().isNotEmpty)
                          Text('City: ${location.city}'),
                        if (location.country != null &&
                            location.country!.trim().isNotEmpty)
                          Text('Country: ${location.country}'),
                        Text('Latitude: ${location.latitude}'),
                        Text('Longitude: ${location.longitude}'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _LocationCluster {
  final List<PhotoLocation> locations;

  _LocationCluster({required this.locations});

  int get count => locations.length;

  double get latitude {
    if (locations.isEmpty) {
      return 0;
    }

    final total = locations.fold<double>(
      0,
      (sum, location) => sum + location.latitude,
    );

    return total / locations.length;
  }

  double get longitude {
    if (locations.isEmpty) {
      return 0;
    }

    final total = locations.fold<double>(
      0,
      (sum, location) => sum + location.longitude,
    );

    return total / locations.length;
  }

  String get displayName {
    if (locations.isEmpty) {
      return 'Location';
    }

    for (final location in locations) {
      if (location.city != null && location.city!.trim().isNotEmpty) {
        return location.city!;
      }
    }

    return 'Location';
  }
}
