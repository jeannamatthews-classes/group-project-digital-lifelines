import 'package:digital_lifelines/data/party_questions.dart';
import 'package:digital_lifelines/database/db_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default timeline questions can be auto-answered and fit BLE IDs', () {
    const defaultTimelines = {
      'Places',
      'Books',
      'Songs',
      'Favorite Restaurants',
    };
    final questions = partyQuestions
        .where((question) => defaultTimelines.contains(question.targetTimeline))
        .toList();

    expect(questions, isNotEmpty);
    expect(questions.every((question) => question.queryType != null), isTrue);
    expect(
      partyQuestions.every(
        (question) => question.id >= 0 && question.id <= 255,
      ),
      isTrue,
    );
    expect(
      partyQuestions.map((question) => question.id).toSet(),
      hasLength(partyQuestions.length),
    );

    final fieldsByTimeline = {
      for (final timeline in DBHelper.defaultTimelineTemplates)
        timeline['name'] as String: (timeline['fields'] as List)
            .map((field) => (field as Map)['name'].toString().toLowerCase())
            .toSet(),
    };
    for (final question in questions.where(
      (question) => question.targetField != null,
    )) {
      expect(
        fieldsByTimeline[question.targetTimeline],
        contains(question.targetField!.toLowerCase()),
        reason: question.question,
      );
    }
  });

  test('selected timeline names only show their own discovery questions', () {
    expect(
      findQuestionsByCategories({
        'Books',
      }).every((question) => question.targetTimeline == 'Books'),
      isTrue,
    );
    expect(
      findQuestionsByCategories({
        'Songs',
      }).every((question) => question.targetTimeline == 'Songs'),
      isTrue,
    );
    expect(
      findQuestionsByCategories({
        'Favorite Restaurants',
      }).every((question) => question.targetTimeline == 'Favorite Restaurants'),
      isTrue,
    );
    expect(
      findQuestionsByCategories({
        'Places',
      }).every((question) => question.targetTimeline == 'Places'),
      isTrue,
    );
    final customQuestions = findQuestionsByCategories({'Unknown Timeline'});
    expect(customQuestions, hasLength(1));
    expect(customQuestions.single.queryType, isNull);
  });
}
