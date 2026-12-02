import 'package:flutter/material.dart';

import '../../models/photo_location.dart';

class PlacesTimelineView extends StatefulWidget {
  final List<PhotoLocation> locations;

  const PlacesTimelineView({super.key, required this.locations});

  @override
  State<PlacesTimelineView> createState() => _PlacesTimelineViewState();
}

class _PlacesTimelineViewState extends State<PlacesTimelineView> {
  int? _selectedYear;
  int? _selectedMonth;
  int? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final validLocations = widget.locations
        .where((location) => location.dateTaken != null)
        .toList();

    validLocations.sort((a, b) => a.dateTaken!.compareTo(b.dateTaken!));

    if (validLocations.isEmpty) {
      return const Center(
        child: Text(
          'No dated location data found.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        _buildBreadcrumbs(),

        const Divider(height: 1),

        Expanded(child: _buildCurrentLevel(validLocations)),
      ],
    );
  }

  Widget _buildCurrentLevel(List<PhotoLocation> locations) {
    if (_selectedYear == null) {
      return _buildYearView(locations);
    }

    if (_selectedMonth == null) {
      return _buildMonthView(locations);
    }

    if (_selectedDay == null) {
      return _buildDayView(locations);
    }

    return _buildLocationDetailView(locations);
  }

  // Year

  Widget _buildYearView(List<PhotoLocation> locations) {
    final Map<int, List<PhotoLocation>> byYear = {};

    for (final location in locations) {
      final date = location.dateTaken;

      if (date == null) continue;

      byYear.putIfAbsent(date.year, () => []);

      byYear[date.year]!.add(location);
    }

    final years = byYear.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];

        final yearLocations = byYear[year]!;

        final cities = _getUniqueCities(yearLocations);

        final countries = _getUniqueCountries(yearLocations);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: const CircleAvatar(child: Icon(Icons.calendar_today)),
            title: Text(
              '$year',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${yearLocations.length} records\n'
                '${cities.length} cities • '
                '${countries.length} countries\n'
                '${_formatPlaceSummary(yearLocations)}',
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _selectedYear = year;
                _selectedMonth = null;
                _selectedDay = null;
              });
            },
          ),
        );
      },
    );
  }

  // Month view

  Widget _buildMonthView(List<PhotoLocation> locations) {
    final yearLocations = locations.where((location) {
      return location.dateTaken?.year == _selectedYear;
    }).toList();

    final Map<int, List<PhotoLocation>> byMonth = {};

    for (final location in yearLocations) {
      final date = location.dateTaken;

      if (date == null) continue;

      byMonth.putIfAbsent(date.month, () => []);

      byMonth[date.month]!.add(location);
    }

    final months = byMonth.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: months.length,
      itemBuilder: (context, index) {
        final month = months[index];

        final monthLocations = byMonth[month]!;

        final cities = _getUniqueCities(monthLocations);

        final countries = _getUniqueCountries(monthLocations);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: CircleAvatar(child: Text('$month')),
            title: Text(
              _monthName(month),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${monthLocations.length} records\n'
                '${cities.length} cities • '
                '${countries.length} countries\n'
                '${_formatPlaceSummary(monthLocations)}',
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _selectedMonth = month;
                _selectedDay = null;
              });
            },
          ),
        );
      },
    );
  }

  // Day view
  Widget _buildDayView(List<PhotoLocation> locations) {
    final monthLocations = locations.where((location) {
      final date = location.dateTaken;

      if (date == null) {
        return false;
      }

      return date.year == _selectedYear && date.month == _selectedMonth;
    }).toList();

    final Map<int, List<PhotoLocation>> byDay = {};

    for (final location in monthLocations) {
      final date = location.dateTaken;

      if (date == null) continue;

      byDay.putIfAbsent(date.day, () => []);

      byDay[date.day]!.add(location);
    }

    final days = byDay.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];

        final dayLocations = byDay[day]!;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: CircleAvatar(child: Text('$day')),
            title: Text(
              '${_monthName(_selectedMonth!)} '
              '$day, $_selectedYear',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${dayLocations.length} records\n'
                '${_formatPlaceSummary(dayLocations)}',
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _selectedDay = day;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildLocationDetailView(List<PhotoLocation> locations) {
    final dayLocations = locations.where((location) {
      final date = location.dateTaken;

      if (date == null) {
        return false;
      }

      return date.year == _selectedYear &&
          date.month == _selectedMonth &&
          date.day == _selectedDay;
    }).toList();

    dayLocations.sort((a, b) => a.dateTaken!.compareTo(b.dateTaken!));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dayLocations.length,
      itemBuilder: (context, index) {
        final location = dayLocations[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(
              location.displayName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (location.country != null &&
                      location.country!.trim().isNotEmpty)
                    Text(location.country!),

                  const SizedBox(height: 4),

                  Text('Date: ${_formatDate(location.dateTaken!)}'),

                  Text('Latitude: ${location.latitude}'),

                  Text('Longitude: ${location.longitude}'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Navigation

  Widget _buildBreadcrumbs() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedYear = null;
                _selectedMonth = null;
                _selectedDay = null;
              });
            },
            child: const Text('Years'),
          ),

          if (_selectedYear != null) ...[
            const Icon(Icons.chevron_right, size: 18),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedMonth = null;
                  _selectedDay = null;
                });
              },
              child: Text('$_selectedYear'),
            ),
          ],

          if (_selectedMonth != null) ...[
            const Icon(Icons.chevron_right, size: 18),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDay = null;
                });
              },
              child: Text(_monthName(_selectedMonth!)),
            ),
          ],

          if (_selectedDay != null) ...[
            const Icon(Icons.chevron_right, size: 18),
            Text(
              '$_selectedDay',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }

  // Helpers

  Set<String> _getUniqueCities(List<PhotoLocation> locations) {
    return locations
        .where(
          (location) =>
              location.city != null && location.city!.trim().isNotEmpty,
        )
        .map((location) => location.city!)
        .toSet();
  }

  Set<String> _getUniqueCountries(List<PhotoLocation> locations) {
    return locations
        .where(
          (location) =>
              location.country != null && location.country!.trim().isNotEmpty,
        )
        .map((location) => location.country!)
        .toSet();
  }

  String _formatPlaceSummary(List<PhotoLocation> locations) {
    final places = <String>{};

    for (final location in locations) {
      final city = location.city;
      final country = location.country;

      if (city != null && city.trim().isNotEmpty) {
        if (country != null && country.trim().isNotEmpty) {
          places.add('$city, $country');
        } else {
          places.add(city);
        }
      } else if (country != null && country.trim().isNotEmpty) {
        places.add(country);
      }
    }

    final sortedPlaces = places.toList()..sort();

    if (sortedPlaces.isEmpty) {
      return 'Unknown location';
    }

    if (sortedPlaces.length <= 3) {
      return sortedPlaces.join(' • ');
    }

    final firstThree = sortedPlaces.take(3).join(' • ');

    final remaining = sortedPlaces.length - 3;

    return '$firstThree • +$remaining more';
  }

  String _monthName(int month) {
    const months = [
      '',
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

    if (month < 1 || month > 12) {
      return 'Unknown';
    }

    return months[month];
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}
