import 'soundtrack.dart';
import 'spotify_listening_data.dart';

class CombinedAnalytics {
  final List<SpotifyListeningData> listeningRecords;
  final Map<String, Set<Soundtrack>> placesByDay;

  const CombinedAnalytics({
    required this.listeningRecords,
    required this.placesByDay,
  });
}
