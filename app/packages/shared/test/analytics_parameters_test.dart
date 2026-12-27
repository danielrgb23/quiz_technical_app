import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test(
    'booleanos viram 1/0 e nulos somem (Analytics só aceita texto/número)',
    () {
      expect(
        toAnalyticsParameters({
          'topic': 'flutter',
          'level': 2,
          'correct': true,
          'skipped': false,
          'source': null,
        }),
        {'topic': 'flutter', 'level': 2, 'correct': 1, 'skipped': 0},
      );
      expect(toAnalyticsParameters(null), isNull);
    },
  );
}
