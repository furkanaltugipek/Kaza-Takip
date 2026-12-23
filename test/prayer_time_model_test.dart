import 'package:flutter_test/flutter_test.dart';
import 'package:kaza_takip/data/models/prayer_time_model.dart';

/// Aladhan calendarByCity yanıtından alınmış gerçek İstanbul verisi.
Map<String, dynamic> _day(String date, String fajr, String imsak) => {
      'timings': {
        'Imsak': '$imsak (+03)',
        'Fajr': '$fajr (+03)',
        'Sunrise': '08:19 (+03)',
        'Dhuhr': '13:08 (+03)',
        'Asr': '15:26 (+03)',
        'Maghrib': '17:47 (+03)',
        'Isha': '19:14 (+03)',
      },
      'date': {
        'gregorian': {'date': date},
      },
    };

void main() {
  final today =
      PrayerTimeModel.fromAladhan(_day('23-12-2026', '06:47', '06:37'));
  final next =
      PrayerTimeModel.fromAladhan(_day('24-12-2026', '06:48', '06:38'));
  final times = today.toDailyPrayerTimes(nextDay: next);
  DateTime at(int h, int m) => DateTime(2026, 12, 23, h, m);

  test("imsak Fajr'dan okunur, Aladhan'ın 10 dk erken Imsak'ından değil", () {
    expect(today.imsak, '06:47');
  });

  test('önbelleğe yazılan kayıt aynen geri okunur', () {
    final back = PrayerTimeModel.fromJson(today.toJson());
    expect(back.toJson(), today.toJson());
  });

  test('sabah vakti güneşle çıkar, sonrası sabah sayılmaz', () {
    expect(times.currentVakitKey(at(8, 0)), 'fajr');
    expect(times.currentVakitEnd(at(8, 0)), at(8, 19));
    expect(times.currentVakitKey(at(9, 0)), 'gunes');
    expect(times.currentVakitEnd(at(9, 0)), at(13, 8));
  });

  test('yatsı ertesi günün imsakında çıkar', () {
    expect(times.currentVakitKey(at(23, 0)), 'isha');
    expect(times.currentVakitEnd(at(23, 0)), DateTime(2026, 12, 24, 6, 48));
    expect(times.currentVakitKey(at(5, 0)), 'isha');
    expect(times.currentVakitEnd(at(5, 0)), at(6, 47));
  });
}
