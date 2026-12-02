import 'package:flutter/material.dart';

import '../../models/combined_analytics.dart';
import '../../models/soundtrack.dart';
import '../../models/spotify_listening_data.dart';
import '../../services/combined_analytics_service.dart';
import '../../theme/app_theme.dart';

enum SoundtrackView { time, place }

class CombinedAnalyticsScreen extends StatefulWidget {
  const CombinedAnalyticsScreen({super.key});

  @override
  State<CombinedAnalyticsScreen> createState() =>
      _CombinedAnalyticsScreenState();
}

class _CombinedAnalyticsScreenState extends State<CombinedAnalyticsScreen> {
  final CombinedAnalyticsService _service = CombinedAnalyticsService();

  CombinedAnalytics? _data;
  bool _isLoading = true;
  String? _errorMessage;
  SoundtrackView _selectedView = SoundtrackView.time;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _service.loadData();

      if (!mounted) return;

      setState(() {
        _data = data;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Soundtrack',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.appBarText,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to load combined analytics.\n\n$_errorMessage',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final data = _data;

    if (data == null) {
      return const SizedBox();
    }

    if (data.listeningRecords.isEmpty || data.placesByDay.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Combined analytics needs both Spotify listening data and My Places data.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<SoundtrackView>(
              segments: const [
                ButtonSegment(
                  value: SoundtrackView.time,
                  icon: Icon(Icons.calendar_month_outlined),
                  label: Text('By Time'),
                ),
                ButtonSegment(
                  value: SoundtrackView.place,
                  icon: Icon(Icons.location_on_outlined),
                  label: Text('By Place'),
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
        ),
        Expanded(
          child: _selectedView == SoundtrackView.time
              ? _buildByTime(data)
              : _buildByPlace(data),
        ),
      ],
    );
  }

  Widget _buildByTime(CombinedAnalytics data) {
    final groups = <String, _MonthGroup>{};

    for (final record in data.listeningRecords) {
      final playedAt = record.playedAt;
      if (playedAt == null) continue;

      final key =
          '${playedAt.year}-${playedAt.month.toString().padLeft(2, '0')}';

      groups.putIfAbsent(
        key,
        () => _MonthGroup(
          year: playedAt.year,
          month: playedAt.month,
          records: [],
        ),
      );

      groups[key]!.records.add(record);
    }

    final months = groups.values.toList()
      ..sort(
        (a, b) =>
            DateTime(b.year, b.month).compareTo(DateTime(a.year, a.month)),
      );

    if (months.isEmpty) {
      return const Center(
        child: Text('No dated Spotify listening records found.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: months.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final group = months[index];
        final places = <Soundtrack>{};

        for (final record in group.records) {
          final playedAt = record.playedAt;
          if (playedAt == null) continue;

          final dayPlaces =
              data.placesByDay[CombinedAnalyticsService.dayKey(playedAt)];

          if (dayPlaces != null) {
            places.addAll(dayPlaces);
          }
        }

        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.calendar_month_outlined),
            ),
            title: Text(
              '${_monthName(group.month)} ${group.year}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${group.records.length} listens • '
              '${_formatDuration(_totalMilliseconds(group.records))}'
              '${places.isEmpty ? '' : ' • ${places.length} places'}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _SoundtrackDetailScreen(
                    title: 'Your Soundtrack',
                    subtitle: '${_monthName(group.month)} ${group.year}',
                    records: group.records,
                    places: places.toList(),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildByPlace(CombinedAnalytics data) {
    final places = <String, Soundtrack>{};

    for (final dayPlaces in data.placesByDay.values) {
      for (final place in dayPlaces) {
        places[place.key] = place;
      }
    }

    final sortedPlaces = places.values.toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sortedPlaces.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final place = sortedPlaces[index];
        final records = _recordsForPlace(data, place);

        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.location_on_outlined),
            ),
            title: Text(
              place.displayName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${records.length} listens • '
              '${_formatDuration(_totalMilliseconds(records))}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _SoundtrackDetailScreen(
                    title: 'Your ${place.city} Soundtrack',
                    subtitle: place.displayName,
                    records: records,
                    places: const [],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  List<SpotifyListeningData> _recordsForPlace(
    CombinedAnalytics data,
    Soundtrack place,
  ) {
    final results = <SpotifyListeningData>[];

    for (final record in data.listeningRecords) {
      final playedAt = record.playedAt;
      if (playedAt == null) continue;

      final placesForDay =
          data.placesByDay[CombinedAnalyticsService.dayKey(playedAt)];

      if (placesForDay?.contains(place) == true) {
        results.add(record);
      }
    }

    return results;
  }

  static int _totalMilliseconds(List<SpotifyListeningData> records) {
    return records.fold<int>(0, (sum, record) => sum + record.msPlayed);
  }

  static String _formatDuration(int milliseconds) {
    final minutes = milliseconds / 60000;

    if (minutes < 60) {
      return '${minutes.round()} min';
    }

    return '${(minutes / 60).toStringAsFixed(1)} hrs';
  }

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }
}

class _MonthGroup {
  final int year;
  final int month;
  final List<SpotifyListeningData> records;

  _MonthGroup({required this.year, required this.month, required this.records});
}

class _SoundtrackDetailScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<SpotifyListeningData> records;
  final List<Soundtrack> places;

  const _SoundtrackDetailScreen({
    required this.title,
    required this.subtitle,
    required this.records,
    required this.places,
  });

  @override
  Widget build(BuildContext context) {
    final artistTotals = <String, int>{};
    final songTotals = <String, int>{};

    for (final record in records) {
      final artist = record.artist.trim().isEmpty
          ? 'Unknown Artist'
          : record.artist.trim();
      final track = record.track.trim().isEmpty
          ? 'Unknown Track'
          : record.track.trim();

      artistTotals.update(
        artist,
        (value) => value + record.msPlayed,
        ifAbsent: () => record.msPlayed,
      );

      final key = '$track|||$artist';

      songTotals.update(
        key,
        (value) => value + record.msPlayed,
        ifAbsent: () => record.msPlayed,
      );
    }

    final artists = artistTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final songs = songTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.appBarText,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.headphones_outlined, size: 18),
                label: Text('${records.length} listens'),
              ),
              Chip(
                avatar: const Icon(Icons.schedule_outlined, size: 18),
                label: Text(
                  _CombinedAnalyticsScreenState._formatDuration(
                    _CombinedAnalyticsScreenState._totalMilliseconds(records),
                  ),
                ),
              ),
              Chip(
                avatar: const Icon(Icons.person_outline_rounded, size: 18),
                label: Text('${artistTotals.length} artists'),
              ),
            ],
          ),
          if (places.isNotEmpty) ...[
            const SizedBox(height: 28),
            const Text(
              'Places',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: places
                  .map(
                    (place) => Chip(
                      avatar: const Icon(Icons.location_on_outlined, size: 18),
                      label: Text(place.displayName),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 28),
          const Text(
            'Top Artists',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...artists
              .take(5)
              .toList()
              .asMap()
              .entries
              .map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text('${entry.key + 1}')),
                  title: Text(entry.value.key),
                  trailing: Text(
                    _CombinedAnalyticsScreenState._formatDuration(
                      entry.value.value,
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 22),
          const Text(
            'Top Songs',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...songs.take(5).toList().asMap().entries.map((entry) {
            final parts = entry.value.key.split('|||');

            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${entry.key + 1}')),
              title: Text(parts[0]),
              subtitle: Text(parts.length > 1 ? parts[1] : ''),
              trailing: Text(
                _CombinedAnalyticsScreenState._formatDuration(
                  entry.value.value,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
