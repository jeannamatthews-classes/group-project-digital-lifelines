import 'package:flutter/material.dart';

import '../../database/db_helper.dart';
import '../../models/timeline.dart';
import '../../theme/app_theme.dart';
import 'party_game_welcome_screen.dart';

class DataDiscoveryConsentScreen extends StatefulWidget {
  const DataDiscoveryConsentScreen({super.key});

  @override
  State<DataDiscoveryConsentScreen> createState() =>
      _DataDiscoveryConsentScreenState();
}

class _DataDiscoveryConsentScreenState
    extends State<DataDiscoveryConsentScreen> {
  late final Future<List<Timeline>> _timelinesFuture = DBHelper.instance
      .getTimelines();
  final Set<String> _selectedTimelines = {};

  void _submit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PartyGameWelcomeScreen(selectedCategories: _selectedTimelines),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0.5,
        title: const Text(
          'Data Discovery Mode',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.appBarText,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Here is the list of timelines',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.appBarText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose which of your timelines can be used to answer questions',
                    style: TextStyle(fontSize: 14, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            FutureBuilder<List<Timeline>>(
              future: _timelinesFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Could not load your timelines: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final timelines = snapshot.data!;
                if (timelines.isEmpty) {
                  return const Text('Create a timeline before continuing.');
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Choose at least one timeline to share questions about',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.appBarText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...timelines.map((timeline) {
                      final key = _timelineKey(timeline.name);
                      return CheckboxListTile(
                        value: _selectedTimelines.contains(key),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedTimelines.add(key);
                            } else {
                              _selectedTimelines.remove(key);
                            }
                          });
                        },
                        title: Text(timeline.name),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                      );
                    }),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _selectedTimelines.isNotEmpty
                            ? _submit
                            : null,
                        child: const Text('Submit'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _timelineKey(String name) => name.trim().toLowerCase();
}
