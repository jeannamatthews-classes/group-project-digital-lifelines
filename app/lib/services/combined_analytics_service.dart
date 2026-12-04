import '../database/db_helper.dart';
import '../models/combined_analytics.dart';
import '../models/soundtrack.dart';

class CombinedAnalyticsService {
  final DBHelper _dbHelper = DBHelper.instance;

  Future<CombinedAnalytics> loadData() async {
    final photoLocations = await _dbHelper.getPhotoLocations();
    final listeningRecords = await _dbHelper.getSpotifyListeningRecords();

    final placesByDay = <String, Set<Soundtrack>>{};

    for (final location in photoLocations) {
      final date = location.dateTaken;
      if (date == null) continue;

      final city = location.city?.trim() ?? '';
      final country = location.country?.trim() ?? '';

      if (city.isEmpty && country.isEmpty) continue;

      final key = dayKey(date);

      placesByDay.putIfAbsent(key, () => <Soundtrack>{});

      placesByDay[key]!.add(
        Soundtrack(city: city.isEmpty ? 'Unknown' : city, country: country),
      );
    }

    return CombinedAnalytics(
      listeningRecords: listeningRecords,
      placesByDay: placesByDay,
    );
  }

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
