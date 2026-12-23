import 'package:flutter_test/flutter_test.dart';
import 'package:kaza_takip/domain/entities/daily_log.dart';
import 'package:kaza_takip/domain/entities/kaza_metrics.dart';
import 'package:kaza_takip/domain/entities/user_plan.dart';
import 'package:kaza_takip/domain/repositories/kaza_repository.dart';
import 'package:kaza_takip/domain/repositories/user_repository.dart';
import 'package:kaza_takip/presentation/blocs/kaza/kaza_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _KazaRepo extends Mock implements KazaRepository {}

class _UserRepo extends Mock implements UserRepository {}

void main() {
  const metrics = KazaMetrics(
    totalDebts: {'fajr': 10, 'dhuhr': 10},
    completedDebts: {'fajr': 0, 'dhuhr': 0},
  );
  final now = DateTime.now();
  final yesterday = DailyLog.fromCounts(
    date: DateTime(now.year, now.month, now.day - 1),
    completedToday: const {'fajr': 2, 'dhuhr': 1},
    targetCount: 4,
  );

  late _KazaRepo repo;
  late KazaBloc bloc;

  setUpAll(() => registerFallbackValue(yesterday));

  setUp(() {
    repo = _KazaRepo();
    when(() => repo.getMetrics(any())).thenAnswer((_) async => metrics);
    when(() => repo.pendingChanges(any())).thenReturn(0);
    when(() => repo.saveDailyLog(any(), any())).thenAnswer((_) async {});
    when(() => repo.updateKazaProgress(
          userId: any(named: 'userId'),
          vakitKey: any(named: 'vakitKey'),
          delta: any(named: 'delta'),
        )).thenAnswer((_) async => metrics);
    bloc = KazaBloc(kazaRepository: repo, userRepository: _UserRepo());
  });

  tearDown(() => bloc.close());

  test('kayıtlı tempo yeniden açılışta korunur', () async {
    when(() => repo.getDailyLogs(any(), any())).thenAnswer((_) async => []);
    when(() => repo.getUserPlan(any())).thenAnswer(
        (_) async => UserPlan.initial().copyWith(dailyTargetPerVakit: 4));

    bloc.add(const LoadKazaMetrics('u'));
    final loaded = await bloc.stream.firstWhere((s) => s is KazaLoaded);

    expect((loaded as KazaLoaded).planMode, 'HARD');
  });

  test('gün değişince dünkü sayılar bugüne taşınmaz', () async {
    final stale =
        KazaLoaded(userId: 'u', metrics: metrics, todayLog: yesterday);
    expect(stale.completedTodayFor('fajr'), 0);

    bloc.emit(stale);
    bloc.add(const TogglePrayerComplete('dhuhr', amount: 1));
    final after = await bloc.stream.firstWhere(
        (s) => s is KazaLoaded && s.isTodayLogCurrent) as KazaLoaded;

    expect(after.completedTodayFor('fajr'), 0);
    expect(after.completedTodayFor('dhuhr'), 1);
  });
}
