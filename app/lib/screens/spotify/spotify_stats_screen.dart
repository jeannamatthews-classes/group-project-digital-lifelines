import 'package:flutter/material.dart';

import '../../database/db_helper.dart';
import '../../models/spotify_listening_data.dart';

class SpotifyStatsScreen extends StatefulWidget {
  const SpotifyStatsScreen({super.key});

  @override
  State<SpotifyStatsScreen> createState() => _SpotifyStatsScreenState();
}

class _SpotifyStatsScreenState extends State<SpotifyStatsScreen> {
  final DBHelper _dbHelper = DBHelper.instance;

  List<SpotifyListeningData> _records = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSpotifyData();
  }

  Future<void> _loadSpotifyData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final records = await _dbHelper.getSpotifyListeningRecords();

      if (!mounted) {
        return;
      }

      setState(() {
        _records = records;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spotify Stats'),
        actions: [
          IconButton(
            onPressed: _loadSpotifyData,
            tooltip: 'Refresh Spotify stats',
            icon: const Icon(Icons.refresh),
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
            'Could not load Spotify data:\n'
            '$_errorMessage',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_records.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.headphones, size: 70),
              SizedBox(height: 20),
              Text(
                'No Spotify listening data found.',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Use the existing Spotify importer '
                'in the About tab, then return here '
                'and press refresh.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final totalMs = _records.fold<int>(0, (sum, data) => sum + data.msPlayed);

    final artistTimes = <String, int>{};
    final songTimes = <String, int>{};

    for (final data in _records) {
      if (data.artist.trim().isNotEmpty) {
        artistTimes.update(
          data.artist,
          (current) => current + data.msPlayed,
          ifAbsent: () => data.msPlayed,
        );
      }

      if (data.track.trim().isNotEmpty) {
        final songKey = '${data.track} — ${data.artist}';

        songTimes.update(
          songKey,
          (current) => current + data.msPlayed,
          ifAbsent: () => data.msPlayed,
        );
      }
    }

    final topArtists = artistTimes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topSongs = songTimes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final uniqueTracks = _records
        .map((data) => '${data.track}|${data.artist}')
        .toSet()
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildStatCard(
                icon: Icons.schedule,
                title: 'Listening Time',
                value: _formatMilliseconds(totalMs),
              ),
              _buildStatCard(
                icon: Icons.person,
                title: 'Unique Artists',
                value: '${artistTimes.length}',
              ),
              _buildStatCard(
                icon: Icons.music_note,
                title: 'Unique Songs',
                value: '$uniqueTracks',
              ),
              _buildStatCard(
                icon: Icons.play_arrow,
                title: 'Listening Records',
                value: '${_records.length}',
              ),
            ],
          ),

          const SizedBox(height: 30),

          Text(
            'Top Artists',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          _buildRankingList(topArtists.take(5).toList()),

          const SizedBox(height: 30),

          Text(
            'Top Songs',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          _buildRankingList(topSongs.take(5).toList()),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return SizedBox(
      width: 220,
      height: 130,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28),

              const Spacer(),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankingList(List<MapEntry<String, int>> entries) {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: entries.length,
        separatorBuilder: (context, index) {
          return const Divider(height: 1);
        },
        itemBuilder: (context, index) {
          final entry = entries[index];

          return ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(entry.key),
            trailing: Text(_formatMilliseconds(entry.value)),
          );
        },
      ),
    );
  }

  String _formatMilliseconds(int milliseconds) {
    final minutes = milliseconds / 60000;

    if (minutes >= 60) {
      final hours = minutes / 60;

      return '${hours.toStringAsFixed(1)} hrs';
    }

    return '${minutes.toStringAsFixed(0)} min';
  }
}
