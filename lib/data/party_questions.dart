class PartyQuestion {
  final int id;
  final String question;
  final String hint;
  final String category;

  // If set, the app computes the answer automatically from the
  // recipient's own real data instead of asking them to type one in.
  final String? queryType;
  final String? targetTimeline;
  final String? targetField;
  final List<String> timelineAliases;
  final List<String> targetFieldAliases;

  // Optional extra filters for query types that need them, e.g.
  // "December photos, excluding New York".
  final int? filterMonth;
  final String? excludeValue;

  const PartyQuestion({
    required this.id,
    required this.question,
    required this.hint,
    required this.category,
    this.queryType,
    this.targetTimeline,
    this.targetField,
    this.timelineAliases = const [],
    this.targetFieldAliases = const [],
    this.filterMonth,
    this.excludeValue,
  });
}

const List<PartyQuestion> partyQuestions = [
  PartyQuestion(
    id: 1,
    question:
        'Which city appears most in your Places timeline during December?',
    hint: 'Filled from your most frequent December city',
    category: 'location',
    queryType: 'mostFrequentFieldValueFiltered',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'city',
    filterMonth: 12,
  ),
  PartyQuestion(
    id: 2,
    question: 'How many countries appear in your Places timeline?',
    hint: 'Filled from the countries in your Places timeline',
    category: 'location',
    queryType: 'distinctFieldValueCount',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'country',
  ),
  PartyQuestion(
    id: 3,
    question: 'Which city appears most often in your Places timeline?',
    hint: 'Filled from your most frequent city',
    category: 'location',
    queryType: 'mostFrequentFieldValue',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'city',
  ),
  PartyQuestion(
    id: 4,
    question: 'Which city in your Places timeline is farthest from Potsdam?',
    hint: 'Filled from your most distant recorded coordinates',
    category: 'location',
    queryType: 'farthestFromPotsdam',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'city',
  ),
  PartyQuestion(
    id: 5,
    question: 'What is the earliest city in your Places timeline?',
    hint: 'Filled from your oldest dated Places entry',
    category: 'photos',
    queryType: 'oldestEntryFieldValue',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'city',
  ),
  PartyQuestion(
    id: 6,
    question: 'Which country appears most often in your Places timeline?',
    hint: 'Filled from your most frequent country',
    category: 'location',
    queryType: 'mostFrequentFieldValue',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'country',
  ),
  PartyQuestion(
    id: 7,
    question: 'Which month appears most often in your Places timeline?',
    hint: 'Filled from your most frequent Places month',
    category: 'photos',
    queryType: 'mostFrequentMonth',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'date',
  ),
  PartyQuestion(
    id: 8,
    question: 'Which city appears only once in your Places timeline?',
    hint: 'Filled from a city recorded in exactly one entry',
    category: 'location',
    queryType: 'singleOccurrenceFieldValue',
    targetTimeline: 'Places',
    timelineAliases: ['My Places'],
    targetField: 'city',
  ),

  // --- Books category ---
  PartyQuestion(
    id: 101,
    question:
        'Which book have you logged most recently—and what did you think?',
    hint: 'Filled from your most recent Books entry',
    category: 'books',
    queryType: 'mostRecentEntryFieldValue',
    targetTimeline: 'Books',
    timelineAliases: ['Goodreads Reviews'],
    targetField: 'Book',
  ),
  PartyQuestion(
    id: 102,
    question: 'How many books have you logged this year?',
    hint: 'Filled from the number of Books entries this year',
    category: 'books',
    queryType: 'entryCountForCurrentYear',
    targetTimeline: 'Books',
    timelineAliases: ['Goodreads Reviews'],
  ),
  PartyQuestion(
    id: 103,
    question: 'Which book have you rated highest—and what made it stand out?',
    hint: 'Filled from your highest-rated Books entry',
    category: 'books',
    queryType: 'highestRatedEntryFieldValue',
    targetTimeline: 'Books',
    timelineAliases: ['Goodreads Reviews'],
    targetField: 'Book',
  ),

  // --- Music category ---
  PartyQuestion(
    id: 21,
    question:
        'Which song shows up most often in your listening history—and why do you like it?',
    hint: 'Filled from the most frequent song in Songs',
    category: 'music',
    queryType: 'mostFrequentFieldValue',
    targetTimeline: 'Songs',
    timelineAliases: ['Music', 'Spotify Streaming History'],
    targetField: 'Track',
    targetFieldAliases: ['song', 'track name'],
  ),
  PartyQuestion(
    id: 22,
    question:
        'Which artist appears most often in your listening history—and what do you enjoy about their music?',
    hint: 'Filled from your most frequent artist in Songs',
    category: 'music',
    queryType: 'mostFrequentFieldValue',
    targetTimeline: 'Songs',
    timelineAliases: ['Music', 'Spotify Streaming History'],
    targetField: 'Artist',
  ),
  PartyQuestion(
    id: 23,
    question: 'Which song did you listen to most recently?',
    hint: 'Filled from your most recent Songs entry',
    category: 'music',
    queryType: 'mostRecentEntryFieldValue',
    targetTimeline: 'Songs',
    timelineAliases: ['Music', 'Spotify Streaming History'],
    targetField: 'Track',
    targetFieldAliases: ['song', 'track name'],
  ),

  // --- Restaurants category ---
  PartyQuestion(
    id: 31,
    question:
        'Which restaurant appears most often in your timeline—and what do you like to order?',
    hint: 'Filled from your most frequent restaurant',
    category: 'restaurants',
    queryType: 'mostFrequentFieldValue',
    targetTimeline: 'Favorite Restaurants',
    timelineAliases: ['Restaurants', 'Restaurant Visits'],
    targetField: 'Name',
    targetFieldAliases: ['restaurant', 'place', 'venue'],
  ),
  PartyQuestion(
    id: 32,
    question: 'How many different restaurants are in your timeline?',
    hint: 'Filled from the number of distinct restaurants',
    category: 'restaurants',
    queryType: 'distinctFieldValueCount',
    targetTimeline: 'Favorite Restaurants',
    timelineAliases: ['Restaurants', 'Restaurant Visits'],
    targetField: 'Name',
    targetFieldAliases: ['restaurant', 'place', 'venue'],
  ),
  PartyQuestion(
    id: 33,
    question: 'Which restaurant did you visit most recently—and how was it?',
    hint: 'Filled from your most recent restaurant entry',
    category: 'restaurants',
    queryType: 'mostRecentEntryFieldValue',
    targetTimeline: 'Favorite Restaurants',
    timelineAliases: ['Restaurants', 'Restaurant Visits'],
    targetField: 'Name',
    targetFieldAliases: ['restaurant', 'place', 'venue'],
  ),
  PartyQuestion(
    id: 250,
    question:
        'What is something from your timeline that says a little about you?',
    hint: 'Choose a detail you would enjoy sharing with someone new',
    category: 'custom',
  ),
];

PartyQuestion? findPartyQuestionById(int id) {
  for (final q in partyQuestions) {
    if (q.id == id) return q;
  }
  return null;
}

/// Matches either legacy category keys or exact selected timeline names.
List<PartyQuestion> findQuestionsByCategories(Set<String> categories) {
  if (categories.isEmpty) return [];
  final selected = categories
      .map((value) => value.trim().toLowerCase())
      .toSet();
  final matching = partyQuestions.where((question) {
    if (question.category == 'custom') return false;
    if (selected.contains(question.category.toLowerCase())) return true;
    final timelineNames = [
      question.targetTimeline,
      ...question.timelineAliases,
    ];
    return timelineNames.any(
      (name) => name != null && selected.contains(name.trim().toLowerCase()),
    );
  }).toList();
  const legacyCategories = {
    'photos',
    'location',
    'books',
    'movies',
    'music',
    'restaurants',
  };
  final hasUnconfiguredTimeline = selected.any(
    (name) =>
        !legacyCategories.contains(name) &&
        !hasDiscoveryQuestionsForTimeline(name),
  );
  if (hasUnconfiguredTimeline) {
    matching.add(partyQuestions.firstWhere((question) => question.id == 250));
  }
  return matching;
}

bool hasDiscoveryQuestionsForTimeline(String timelineName) {
  final selected = timelineName.trim().toLowerCase();
  return partyQuestions.any((question) {
    final names = [question.targetTimeline, ...question.timelineAliases];
    return names.any(
      (name) => name != null && name.trim().toLowerCase() == selected,
    );
  });
}
