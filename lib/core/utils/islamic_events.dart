import 'hijri_converter.dart';

/// Önemli dini gün ve geceler — Diyanet'in resmî listesiyle aynı günlerde.
///
/// Anahtar "ay-gün" biçimindedir. Kandiller, gecenin başladığı günle yazılır:
/// Miraç 27 Recep gecesidir, yani 26 Recep akşamı.
class IslamicEvents {
  IslamicEvents._();

  /// Hicri (ay, gün) → etkinlik adı eşlemesi.
  static const Map<String, String> _events = {
    // Muharrem
    '1-1': 'Hicri Yılbaşı',
    '1-10': 'Aşure Günü',

    // Rebiülevvel
    '3-11': 'Mevlid Kandili',

    // Recep
    '7-1': 'Üç Ayların Başlangıcı',
    '7-26': 'Miraç Kandili',

    // Şaban
    '8-14': 'Berat Kandili',

    // Ramazan
    '9-1': 'Ramazan Ayının İlk Günü',
    '9-26': 'Kadir Gecesi',

    // Şevval
    '10-1': 'Ramazan Bayramı (1. Gün)',
    '10-2': 'Ramazan Bayramı (2. Gün)',
    '10-3': 'Ramazan Bayramı (3. Gün)',

    // Zilhicce
    '12-9': 'Arefe Günü',
    '12-10': 'Kurban Bayramı (1. Gün)',
    '12-11': 'Kurban Bayramı (2. Gün)',
    '12-12': 'Kurban Bayramı (3. Gün)',
    '12-13': 'Kurban Bayramı (4. Gün)',
  };

  /// Verilen günün etkinliği (yoksa null). Aynı güne iki etkinlik düşebilir.
  static String? eventFor(DateTime date) {
    final hijri = HijriDate.fromGregorian(date);
    final names = [
      if (_events['${hijri.month}-${hijri.day}'] case final name?) name,
      if (_isRegaib(date)) 'Regaib Kandili',
    ];
    return names.isEmpty ? null : names.join(' ve ');
  }

  /// Regaib, Recep'in ilk cuma gecesidir: ilk cumadan önceki perşembe akşamı.
  /// Recep cuma başlarsa bu perşembe henüz bir önceki aydadır.
  static bool _isRegaib(DateTime date) {
    if (date.weekday != DateTime.thursday) return false;
    final friday = HijriDate.fromGregorian(
        DateTime(date.year, date.month, date.day + 1));
    return friday.month == 7 && friday.day <= 7;
  }
}
