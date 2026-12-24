import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaza_takip/core/utils/hijri_converter.dart';
import 'package:kaza_takip/core/utils/islamic_events.dart';

void main() {
  final rows = File('test/fixtures/diyanet_dini_gunler.csv')
      .readAsLinesSync()
      .where((l) => !l.startsWith('#'))
      .map((l) => l.split(','))
      .toList();

  test("Hicri tarih Diyanet'in resmî listesindeki her günle aynı", () {
    expect(rows.length, greaterThan(290));
    for (final r in rows) {
      final h = HijriDate.fromGregorian(DateTime.parse(r[0]));
      expect('${h.year},${h.month},${h.day}', '${r[1]},${r[2]},${r[3]}',
          reason: r[0]);
    }
  });

  test('dini günler yalnızca resmî günlerinde, eksiksiz gösterilir', () {
    final expected = <String, Set<String>>{};
    for (final r in rows.where((r) => r[4].isNotEmpty)) {
      expected.putIfAbsent(r[0], () => {}).add(r[4]);
    }
    for (var d = DateTime(2025); d.year < 2036;
        d = DateTime(d.year, d.month, d.day + 1)) {
      final key = d.toIso8601String().substring(0, 10);
      final actual = IslamicEvents.eventFor(d)?.split(' ve ').toSet();
      expect(actual, expected[key], reason: key);
    }
  });

  test('kullanıcının örneği: 19 Haziran 2026 = 4 Muharrem 1448', () {
    expect(HijriDate.fromGregorian(DateTime(2026, 6, 19, 23, 59)).formatTr(),
        '4 Muharrem 1448');
  });

  test('tablo bittikten sonra da kesintisiz devam eder', () {
    final h = HijriDate.fromGregorian(DateTime(2036, 6, 1));
    expect(h.year, 1458);
    expect(h.day, inInclusiveRange(1, 30));
  });
}
