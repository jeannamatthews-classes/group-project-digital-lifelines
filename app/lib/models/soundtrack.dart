class Soundtrack {
  final String city;
  final String country;

  const Soundtrack({required this.city, required this.country});

  String get displayName {
    if (country.trim().isEmpty) {
      return city;
    }
    return '$city, $country';
  }

  String get key =>
      '${city.trim().toLowerCase()}|${country.trim().toLowerCase()}';

  @override
  bool operator ==(Object other) {
    return other is Soundtrack &&
        other.city.trim().toLowerCase() == city.trim().toLowerCase() &&
        other.country.trim().toLowerCase() == country.trim().toLowerCase();
  }

  @override
  int get hashCode =>
      Object.hash(city.trim().toLowerCase(), country.trim().toLowerCase());
}
