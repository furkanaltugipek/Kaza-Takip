/// Diyanet takvimine göre Hicri tarih — tamamen çevrimdışı.
///
/// Ay başlangıçları Diyanet'in resmî "Dini Günler Listesi"nden alınmıştır
/// (vakithesaplama.diyanet.gov.tr, 2025–2035). Diyanet ayı hilalin
/// görülebilirliğine göre başlatır; aritmetik takvim bu dönemde günlerin
/// yarısından fazlasında bir gün sapar. Tablo dışındaki tarihlerde yine de
/// aritmetik hesaba düşülür — 2035'ten önce tabloyu uzatın.
class HijriDate {
  final int year;
  final int month; // 1..12
  final int day;   // 1..30

  const HijriDate(this.year, this.month, this.day);

  /// Türkçe ay adları — Diyanet kullanımına uygun.
  static const List<String> monthNamesTr = [
    'Muharrem',
    'Safer',
    'Rebiülevvel',
    'Rebiülahir',
    'Cemaziyelevvel',
    'Cemaziyelahir',
    'Recep',
    'Şaban',
    'Ramazan',
    'Şevval',
    'Zilkade',
    'Zilhicce',
  ];

  String get monthNameTr => monthNamesTr[month - 1];

  /// "4 Muharrem 1448" gibi biçimlendirilmiş çıktı.
  String formatTr() => '$day $monthNameTr $year';

  /// Tablonun ilk günü: 1 Muharrem 1446.
  static final DateTime _tableStart = DateTime.utc(2024, 7, 7);
  static const int _tableFirstYear = 1446;

  /// Her hicri yılın ay uzunlukları (Muharrem → Zilhicce).
  static const List<List<int>> _monthLengths = [
    [29, 30, 30, 30, 29, 30, 30, 29, 29, 30, 29, 29], // 1446
    [30, 29, 30, 30, 29, 30, 30, 30, 29, 29, 30, 29], // 1447
    [29, 30, 29, 30, 29, 30, 30, 30, 29, 30, 29, 30], // 1448
    [29, 29, 30, 29, 30, 29, 30, 30, 29, 30, 30, 29], // 1449
    [30, 29, 29, 30, 29, 30, 29, 30, 29, 30, 30, 29], // 1450
    [30, 30, 29, 29, 30, 29, 30, 29, 30, 29, 30, 29], // 1451
    [30, 30, 30, 29, 29, 30, 29, 30, 29, 29, 30, 30], // 1452
    [29, 30, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29], // 1453
    [30, 29, 30, 29, 30, 30, 29, 30, 29, 30, 29, 30], // 1454
    [29, 30, 29, 29, 30, 30, 29, 30, 30, 29, 30, 29], // 1455
    [30, 29, 29, 30, 29, 30, 29, 30, 30, 30, 29, 30], // 1456
    [29, 30, 29, 29, 30, 29, 30, 29, 30, 30], // 1457 — Şevval sonuna kadar
  ];

  /// Gregoryen tarihi Hicri'ye çevirir.
  factory HijriDate.fromGregorian(DateTime g) {
    var day =
        DateTime.utc(g.year, g.month, g.day).difference(_tableStart).inDays;
    if (day >= 0) {
      for (var y = 0; y < _monthLengths.length; y++) {
        for (var m = 0; m < _monthLengths[y].length; m++) {
          if (day < _monthLengths[y][m]) {
            return HijriDate(_tableFirstYear + y, m + 1, day + 1);
          }
          day -= _monthLengths[y][m];
        }
      }
    }
    final jd = _gregorianToJD(g.year, g.month, g.day);
    return _jdToHijri(jd);
  }

  static int _gregorianToJD(int year, int month, int day) {
    int y = year;
    int m = month;
    if (m < 3) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return ((365.25 * (y + 4716)).floor()) +
        ((30.6001 * (m + 1)).floor()) +
        day +
        b -
        1524;
  }

  static HijriDate _jdToHijri(int jd) {
    int l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final month = (24 * l) ~/ 709;
    final day = l - ((709 * month) ~/ 24);
    final year = 30 * n + j - 30;
    return HijriDate(year, month, day);
  }
}
