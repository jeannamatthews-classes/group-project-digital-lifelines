import 'dart:convert';

Map<String, dynamic> spotifyJsonToImportPayload(
  String spotifyJsonText, {
  DateTime? startFromDate,
}) {
  final decoded = jsonDecode(spotifyJsonText);

  if (decoded is List) {
    return _historyToImportPayload(decoded, startFromDate: startFromDate);
  }
  if (decoded is! Map) {
    throw const FormatException('Spotify JSON must contain a song list');
  }

  if (decoded['playlists'] is List) {
    return _playlistsToImportPayload(
      decoded['playlists'] as List,
      startFromDate: startFromDate,
    );
  }
  if (decoded['tracks'] is List) {
    return _libraryToImportPayload(decoded['tracks'] as List);
  }
  if (decoded['stats'] is List) {
    return _soundCapsuleToImportPayload(
      decoded['stats'] as List,
      startFromDate: startFromDate,
    );
  }
  if (decoded['topTracks'] is Map) {
    return _wrappedToImportPayload(
      Map<String, dynamic>.from(decoded['topTracks'] as Map),
    );
  }

  for (final key in ['plays', 'streaming_history', 'items']) {
    final candidate = decoded[key];
    if (candidate is List) {
      return _historyToImportPayload(candidate, startFromDate: startFromDate);
    }
  }

  throw const FormatException(
    'No supported songs found. Choose a listening history, playlist, '
    'library, or Wrapped JSON file.',
  );
}

Map<String, dynamic> spotifyJsonFilesToImportPayload(
  Iterable<String> spotifyJsonFiles, {
  DateTime? startFromDate,
}) {
  final payloads = spotifyJsonFiles
      .map(
        (text) =>
            spotifyJsonToImportPayload(text, startFromDate: startFromDate),
      )
      .toList();
  if (payloads.isEmpty) {
    throw const FormatException('Select at least one Spotify JSON file');
  }

  final timelines = payloads
      .map((payload) => (payload['timelines'] as List).single as Map)
      .toList();
  final fieldsByName = <String, Map<String, dynamic>>{};
  final entries = <Map<String, dynamic>>[];
  for (final timeline in timelines) {
    for (final field in timeline['fields'] as List) {
      final fieldMap = Map<String, dynamic>.from(field as Map);
      fieldsByName.putIfAbsent(
        fieldMap['name'].toString().toLowerCase(),
        () => fieldMap,
      );
    }
    entries.addAll(
      (timeline['entries'] as List).map(
        (entry) => Map<String, dynamic>.from(entry as Map),
      ),
    );
  }

  entries.sort(
    (a, b) => (a['created_at'] as int).compareTo(b['created_at'] as int),
  );
  return _buildImportPayload(fieldsByName.values.toList(), entries);
}

Map<String, dynamic> _historyToImportPayload(
  List<dynamic> plays, {
  DateTime? startFromDate,
}) {
  final entries = <Map<String, dynamic>>[];
  final startDateEpochMs = startFromDate?.millisecondsSinceEpoch;

  for (final play in plays) {
    if (play is! Map) continue;

    final endTime = (play['endTime'] ?? play['ts'] ?? '').toString().trim();
    final trackName =
        (play['trackName'] ?? play['master_metadata_track_name'] ?? '')
            .toString()
            .trim();
    final artistName =
        (play['artistName'] ?? play['master_metadata_album_artist_name'] ?? '')
            .toString()
            .trim();
    final msPlayed = _parseMsPlayed(play['msPlayed'] ?? play['ms_played']);
    final createdAt = _parseEndTime(endTime);

    if (createdAt == null || (trackName.isEmpty && artistName.isEmpty)) {
      continue;
    }
    if (startDateEpochMs != null && createdAt < startDateEpochMs) continue;

    entries.add({
      'created_at': createdAt,
      'is_favorite': false,
      'values': {
        'Track': trackName,
        'Artist': artistName,
        'End_Time': endTime,
        'Ms_Played': msPlayed.toString(),
      },
    });
  }

  if (entries.isEmpty) {
    throw const FormatException('No valid Spotify music plays found');
  }

  entries.sort(
    (a, b) => (a['created_at'] as int).compareTo(b['created_at'] as int),
  );
  return _buildImportPayload([
    {'name': 'Track', 'type': 'text'},
    {'name': 'Artist', 'type': 'text'},
    {'name': 'End_Time', 'type': 'text'},
    {'name': 'Ms_Played', 'type': 'number'},
  ], entries);
}

Map<String, dynamic> _playlistsToImportPayload(
  List<dynamic> playlists, {
  DateTime? startFromDate,
}) {
  final entries = <Map<String, dynamic>>[];
  final startDateEpochMs = startFromDate?.millisecondsSinceEpoch;

  for (final playlist in playlists) {
    if (playlist is! Map || playlist['items'] is! List) continue;
    final playlistName = (playlist['name'] ?? '').toString().trim();
    for (final item in playlist['items'] as List) {
      if (item is! Map || item['track'] is! Map) continue;
      final track = item['track'] as Map;
      final trackName = (track['trackName'] ?? '').toString().trim();
      if (trackName.isEmpty) continue;

      final addedDate = (item['addedDate'] ?? '').toString().trim();
      final createdAt = _parseEndTime(addedDate);
      if (startDateEpochMs != null &&
          createdAt != null &&
          createdAt < startDateEpochMs) {
        continue;
      }

      entries.add({
        'created_at': createdAt ?? DateTime.now().millisecondsSinceEpoch,
        'is_favorite': false,
        'values': {
          'Track': trackName,
          'Artist': (track['artistName'] ?? '').toString().trim(),
          'Album': (track['albumName'] ?? '').toString().trim(),
          'Playlist': playlistName,
          'Added_Date': addedDate,
          'Spotify_URI': (track['trackUri'] ?? '').toString().trim(),
        },
      });
    }
  }

  if (entries.isEmpty) {
    throw const FormatException('No songs found in Spotify playlists');
  }

  return _buildImportPayload([
    {'name': 'Track', 'type': 'text'},
    {'name': 'Artist', 'type': 'text'},
    {'name': 'Album', 'type': 'text'},
    {'name': 'Playlist', 'type': 'text'},
    {'name': 'Added_Date', 'type': 'text'},
    {'name': 'Spotify_URI', 'type': 'text'},
  ], entries);
}

Map<String, dynamic> _libraryToImportPayload(List<dynamic> tracks) {
  final entries = <Map<String, dynamic>>[];
  for (final track in tracks) {
    if (track is! Map) continue;
    final trackName = (track['track'] ?? '').toString().trim();
    if (trackName.isEmpty) continue;
    entries.add({
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'is_favorite': false,
      'values': {
        'Track': trackName,
        'Artist': (track['artist'] ?? '').toString().trim(),
        'Album': (track['album'] ?? '').toString().trim(),
        'Spotify_URI': (track['uri'] ?? '').toString().trim(),
      },
    });
  }
  if (entries.isEmpty) {
    throw const FormatException('No songs found in Spotify library');
  }
  return _buildImportPayload([
    {'name': 'Track', 'type': 'text'},
    {'name': 'Artist', 'type': 'text'},
    {'name': 'Album', 'type': 'text'},
    {'name': 'Spotify_URI', 'type': 'text'},
  ], entries);
}

Map<String, dynamic> _soundCapsuleToImportPayload(
  List<dynamic> stats, {
  DateTime? startFromDate,
}) {
  final entries = <Map<String, dynamic>>[];
  final startDateEpochMs = startFromDate?.millisecondsSinceEpoch;

  for (final stat in stats) {
    if (stat is! Map || stat['topTracks'] is! List) continue;
    final date = (stat['date'] ?? '').toString().trim();
    final createdAt = _parseEndTime(date);
    if (startDateEpochMs != null &&
        createdAt != null &&
        createdAt < startDateEpochMs) {
      continue;
    }
    for (final track in stat['topTracks'] as List) {
      if (track is! Map) continue;
      final trackName = (track['name'] ?? '').toString().trim();
      if (trackName.isEmpty) continue;
      final secondsPlayed = _parseMsPlayed(track['secondsPlayed']);
      entries.add({
        'created_at': createdAt ?? DateTime.now().millisecondsSinceEpoch,
        'is_favorite': false,
        'values': {
          'Track': trackName,
          'Date': date,
          'Play_Count': _parseMsPlayed(track['streamCount']).toString(),
          'Seconds_Played': secondsPlayed.toString(),
        },
      });
    }
  }

  if (entries.isEmpty) {
    throw const FormatException('No songs found in Spotify listening summary');
  }
  return _buildImportPayload([
    {'name': 'Track', 'type': 'text'},
    {'name': 'Date', 'type': 'text'},
    {'name': 'Play_Count', 'type': 'number'},
    {'name': 'Seconds_Played', 'type': 'number'},
  ], entries);
}

Map<String, dynamic> _wrappedToImportPayload(Map<String, dynamic> topTracks) {
  final tracks = topTracks['topTracks'];
  if (tracks is! List) {
    throw const FormatException('No top tracks found in Spotify Wrapped');
  }

  final entries = <Map<String, dynamic>>[];
  for (final track in tracks) {
    if (track is! Map) continue;
    final trackUri = (track['trackUri'] ?? '').toString().trim();
    if (trackUri.isEmpty) continue;
    entries.add({
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'is_favorite': false,
      'values': {
        'Track': trackUri,
        'Spotify_URI': trackUri,
        'Play_Count': _parseMsPlayed(track['count']).toString(),
        'Ms_Played': _parseMsPlayed(track['msPlayed']).toString(),
      },
    });
  }
  if (entries.isEmpty) {
    throw const FormatException('No top tracks found in Spotify Wrapped');
  }
  return _buildImportPayload([
    {'name': 'Track', 'type': 'text'},
    {'name': 'Spotify_URI', 'type': 'text'},
    {'name': 'Play_Count', 'type': 'number'},
    {'name': 'Ms_Played', 'type': 'number'},
  ], entries);
}

Map<String, dynamic> _buildImportPayload(
  List<Map<String, dynamic>> fields,
  List<Map<String, dynamic>> entries,
) => {
  'schema_version': 1,
  'app': 'Digital Lifelines',
  'type': 'spotify_import',
  'timelines': [
    {'name': 'Songs', 'fields': fields, 'entries': entries},
  ],
};

int _parseMsPlayed(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse((raw ?? '').toString()) ?? 0;
}

int? _parseEndTime(String endTime) {
  if (endTime.isEmpty) return null;
  final normalized = endTime.contains('T')
      ? endTime
      : endTime.replaceFirst(' ', 'T');
  return DateTime.tryParse(normalized)?.millisecondsSinceEpoch;
}
