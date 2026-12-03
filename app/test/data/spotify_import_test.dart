import 'dart:convert';

import 'package:digital_lifelines/data/spotify_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('spotifyJsonToImportPayload', () {
    test('converts Spotify streaming-history rows', () {
      final payload = spotifyJsonToImportPayload(
        jsonEncode([
          {
            'endTime': '2025-03-11 16:04',
            'artistName': 'The Weeknd',
            'trackName': 'The Abyss (feat. Lana Del Rey)',
            'msPlayed': 21486,
          },
        ]),
      );
      final timeline = (payload['timelines'] as List).single as Map;
      final entry = (timeline['entries'] as List).single as Map;

      expect(timeline['name'], 'Songs');
      expect(
        (entry['values'] as Map)['Track'],
        'The Abyss (feat. Lana Del Rey)',
      );
      expect((entry['values'] as Map)['Artist'], 'The Weeknd');
      expect((entry['values'] as Map)['Ms_Played'], '21486');
    });

    test('supports current extended-history keys and start-date filtering', () {
      final payload = spotifyJsonToImportPayload(
        jsonEncode([
          {
            'ts': '2024-12-31T23:59:00Z',
            'master_metadata_album_artist_name': 'Old Artist',
            'master_metadata_track_name': 'Old Track',
            'ms_played': 123,
          },
          {
            'ts': '2025-01-01T00:01:00Z',
            'master_metadata_album_artist_name': 'New Artist',
            'master_metadata_track_name': 'New Track',
            'ms_played': 456,
          },
        ]),
        startFromDate: DateTime.utc(2025),
      );
      final timeline = (payload['timelines'] as List).single as Map;
      final entries = timeline['entries'] as List;

      expect(entries, hasLength(1));
      expect(((entries.single as Map)['values'] as Map)['Track'], 'New Track');
    });

    test('imports playlist tracks with their playlist and album details', () {
      final payload = spotifyJsonToImportPayload(
        jsonEncode({
          'playlists': [
            {
              'name': 'Beast Mode',
              'items': [
                {
                  'track': {
                    'trackName': 'Family Matters',
                    'artistName': 'Drake',
                    'albumName': 'Family Matters',
                    'trackUri': 'spotify:track:example',
                  },
                  'addedDate': '2024-09-01',
                },
              ],
            },
          ],
        }),
      );
      final entry =
          (((payload['timelines'] as List).single as Map)['entries'] as List)
                  .single
              as Map;
      final values = entry['values'] as Map;

      expect(values['Track'], 'Family Matters');
      expect(values['Artist'], 'Drake');
      expect(values['Album'], 'Family Matters');
      expect(values['Playlist'], 'Beast Mode');
      expect(values['Spotify_URI'], 'spotify:track:example');
    });

    test('imports saved tracks from YourLibrary.json', () {
      final payload = spotifyJsonToImportPayload(
        jsonEncode({
          'tracks': [
            {
              'artist': 'Drake',
              'album': 'For All The Dogs',
              'track': 'Slime You Out (feat. SZA)',
              'uri': 'spotify:track:example',
            },
          ],
          'albums': [],
        }),
      );
      final entry =
          (((payload['timelines'] as List).single as Map)['entries'] as List)
                  .single
              as Map;

      expect((entry['values'] as Map)['Track'], 'Slime You Out (feat. SZA)');
      expect((entry['values'] as Map)['Album'], 'For All The Dogs');
    });

    test('imports song summaries from Sound Capsule and Wrapped', () {
      final capsule = spotifyJsonToImportPayload(
        jsonEncode({
          'stats': [
            {
              'date': '2026-03-02',
              'topTracks': [
                {
                  'name': 'House Money',
                  'streamCount': 6,
                  'secondsPlayed': 1146,
                },
              ],
            },
          ],
        }),
      );
      final capsuleEntry =
          (((capsule['timelines'] as List).single as Map)['entries'] as List)
                  .single
              as Map;
      expect((capsuleEntry['values'] as Map)['Track'], 'House Money');
      expect((capsuleEntry['values'] as Map)['Play_Count'], '6');

      final wrapped = spotifyJsonToImportPayload(
        jsonEncode({
          'topTracks': {
            'topTracks': [
              {
                'trackUri': 'spotify:track:wrapped-track',
                'count': 143,
                'msPlayed': 33316256,
              },
            ],
          },
        }),
      );
      final wrappedEntry =
          (((wrapped['timelines'] as List).single as Map)['entries'] as List)
                  .single
              as Map;
      expect(
        (wrappedEntry['values'] as Map)['Spotify_URI'],
        'spotify:track:wrapped-track',
      );
    });

    test('rejects JSON without supported songs', () {
      expect(
        () => spotifyJsonToImportPayload(
          jsonEncode([
            {
              'platform': 'ANDROID',
              'searchQuery': 'song search',
              'searchInteractionURIs': ['spotify:track:example'],
            },
          ]),
        ),
        throwsFormatException,
      );
    });
  });

  test('combines multiple history chunks into one Songs import', () {
    final payload = spotifyJsonFilesToImportPayload([
      jsonEncode([
        {
          'endTime': '2025-01-01 10:00',
          'artistName': 'First Artist',
          'trackName': 'First Track',
          'msPlayed': 100,
        },
      ]),
      jsonEncode([
        {
          'endTime': '2025-01-02 10:00',
          'artistName': 'Second Artist',
          'trackName': 'Second Track',
          'msPlayed': 200,
        },
      ]),
    ]);
    final timeline = (payload['timelines'] as List).single as Map;
    final entries = timeline['entries'] as List;

    expect(entries, hasLength(2));
    expect(entries.map((entry) => ((entry as Map)['values'] as Map)['Track']), [
      'First Track',
      'Second Track',
    ]);
  });
}
