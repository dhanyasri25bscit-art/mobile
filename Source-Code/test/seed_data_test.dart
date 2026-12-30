import 'package:flutter_test/flutter_test.dart';

import 'package:antora/data/antora_seed_data.dart';

void main() {
  test('AntoraSeedData has 8 topics and 12-15 rich pairs per topic (96+ total)', () {
    expect(AntoraSeedData.topics.length, 8);
    expect(AntoraSeedData.pairs.length, greaterThanOrEqualTo(96));

    final topicIds = AntoraSeedData.topics.map((t) => t.id).toSet();
    expect(topicIds.length, 8);

    final pairIds = <String>{};
    for (final topic in AntoraSeedData.topics) {
      final topicPairs = AntoraSeedData.pairsForTopic(topic.id);
      expect(
        topicPairs.length,
        inInclusiveRange(12, 15),
        reason: 'Topic ${topic.id} should contain 12-15 pairs.',
      );
      expect(AntoraSeedData.topicById(topic.id), equals(topic));
    }

    for (final pair in AntoraSeedData.pairs) {
      expect(pairIds.add(pair.id), isTrue, reason: 'Duplicate pair id: ${pair.id}');
      expect(topicIds.contains(pair.topicId), isTrue, reason: 'Unknown topic: ${pair.topicId}');
      expect(pair.word.trim(), isNotEmpty);
      expect(pair.antonym.trim(), isNotEmpty);
      expect(pair.word.toLowerCase(), isNot(equals(pair.antonym.toLowerCase())));
      expect(pair.simpleExplanation.trim(), isNotEmpty);
      expect(pair.wordExample.trim(), isNotEmpty);
      expect(pair.antonymExample.trim(), isNotEmpty);
      expect(pair.isCustom, isFalse);
    }
  });
}
