import 'package:flutter_test/flutter_test.dart';
import 'package:kaza_takip/data/datasources/local/hive_datasource.dart';
import 'package:kaza_takip/data/datasources/remote/firestore_datasource.dart';
import 'package:kaza_takip/data/models/daily_log_model.dart';
import 'package:kaza_takip/data/models/kaza_metrics_model.dart';
import 'package:kaza_takip/data/repositories/kaza_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _Local extends Mock implements HiveLocalDataSource {}

void main() {
  late _Local local;
  late KazaRepositoryImpl repo;

  setUp(() {
    local = _Local();
    repo = KazaRepositoryImpl(local: local, remote: FirestoreDataSource());
  });

  test('seri, tamamlanan günlük kayıtlardan okunur', () async {
    final now = DateTime.now();
    DailyLogModel log(int ago, String status) => DailyLogModel(
          date: DateTime(now.year, now.month, now.day - ago),
          status: status,
          completedToday: {'fajr': 1},
        );
    when(() => local.getMetrics('u')).thenReturn(KazaMetricsModel(
        totalDebts: {'fajr': 10}, completedDebts: {'fajr': 3}));
    when(() => local.getDailyLogsForUser('u')).thenReturn([
      log(0, 'COMPLETED'),
      log(1, 'COMPLETED'),
      log(2, 'PARTIAL'),
      log(3, 'COMPLETED'),
    ]);

    final m = await repo.getMetrics('u');
    expect((m.currentStreak, m.longestStreak), (2, 2));
    expect(m.completedDebts, {'fajr': 3});
  });

  test('Firebase yokken yedekleme yapılmış gibi davranmaz', () async {
    expect(repo.isCloudAvailable, isFalse);
    expect(await repo.syncWithCloud('u'), isFalse);
    verifyNever(() => local.resetPendingSync(any()));
  });
}
