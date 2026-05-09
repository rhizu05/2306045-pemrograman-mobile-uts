import 'package:flutter_test/flutter_test.dart';

import 'package:uts_pemrograman_mobile/utils/bubble_sort.dart';
import 'package:uts_pemrograman_mobile/utils/linear_search.dart';

void main() {
  group('Bubble Sort', () {
    test('sorts numbers ascending', () {
      final result = bubbleSort([9, 4, 7, 1, 10, 3, 8, 2, 6, 5]);

      expect(result, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    });
  });

  group('Linear Search', () {
    test('returns index when value exists', () {
      final index = linearSearch([12, 8, 19, 25, 7], 19);

      expect(index, 2);
    });

    test('returns -1 when value is not found', () {
      final index = linearSearch([12, 8, 19, 25, 7], 99);

      expect(index, -1);
    });
  });
}
