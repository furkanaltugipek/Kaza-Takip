import 'package:flutter_test/flutter_test.dart';
import 'package:kaza_takip/core/utils/streak_calculator.dart';

void main() {
  final now = DateTime(2026, 12, 23, 22, 30);
  ({int current, int longest}) streak(List<int> daysAgo) =>
      StreakCalculator.fromCompletedDays(
        daysAgo.map((n) => DateTime(2026, 12, 23 - n)),
        now: now,
      );

  test('kayıt yoksa sıfır', () => expect(streak([]), (current: 0, longest: 0)));

  test('bugün dahil ardışık günler sayılır',
      () => expect(streak([0, 1, 2]), (current: 3, longest: 3)));

  test('bugün bitmediyse dünkü seri yaşar',
      () => expect(streak([1, 2]), (current: 2, longest: 2)));

  test('bir gün atlanınca seri sıfırlanır, en yüksek kalır',
      () => expect(streak([2, 3, 4, 5]), (current: 0, longest: 4)));

  test('en yüksek, ayrı serilerin en uzunudur',
      () => expect(streak([0, 1, 5, 6, 7, 10]), (current: 2, longest: 3)));

  test('yaz saati geçişi seriyi bölmez', () {
    final r = StreakCalculator.fromCompletedDays(
      [for (var d = 25; d <= 31; d++) DateTime(2015, 3, d)],
      now: DateTime(2015, 3, 31),
    );
    expect(r, (current: 7, longest: 7));
  });
}
