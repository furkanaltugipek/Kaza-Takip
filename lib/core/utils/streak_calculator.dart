/// Günlük hedefi tamamen dolan ardışık günlerden seriyi hesaplar.
///
/// Seri saklanmaz, her seferinde günlük kayıtlardan türetilir; böylece geri
/// alınan bir işaret veya atlanan bir gün kendiliğinden yansır.
class StreakCalculator {
  StreakCalculator._();

  static ({int current, int longest}) fromCompletedDays(
    Iterable<DateTime> days, {
    DateTime? now,
  }) {
    // UTC gün numarası: yaz saati geçişlerinden etkilenmez.
    int number(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;

    final done = days.map(number).toSet();

    var longest = 0;
    for (final day in done) {
      if (done.contains(day - 1)) continue; // serinin ilk günü değil
      var length = 1;
      while (done.contains(day + length)) {
        length++;
      }
      if (length > longest) longest = length;
    }

    // Bugün henüz bitmediyse dünden gelen seri yaşamaya devam eder.
    var day = number(now ?? DateTime.now());
    if (!done.contains(day)) day--;
    var current = 0;
    while (done.contains(day - current)) {
      current++;
    }
    return (current: current, longest: longest);
  }
}
