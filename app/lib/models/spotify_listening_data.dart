class SpotifyListeningData {
  final String track;
  final String artist;
  final String endTime;
  final int msPlayed;
  final DateTime? playedAt;

  const SpotifyListeningData({
    required this.track,
    required this.artist,
    required this.endTime,
    required this.msPlayed,
    this.playedAt,
  });

  double get minutesPlayed {
    return msPlayed / 60000;
  }
}
