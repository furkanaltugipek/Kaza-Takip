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

  setUpAll(() {
    registerFallbackValue(yesterday);
    registerFallbackValue(metrics);
    registerFallbackValue(UserPlan.initial());
    registerFallbackValue(now);
  });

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

  test('yeniden hesaplamada kılınan kazalar ve tempo korunur', () async {
    final user = _UserRepo();
    when(user.getOrCreateAnonymousUserId).thenAnswer((_) async => 'u');
    when(() => repo.getMetrics(any())).thenAnswer((_) async => const KazaMetrics(
          totalDebts: {'fajr': 5000},
          completedDebts: {'fajr': 120, 'dhuhr': 9999},
        ));
    when(() => repo.getUserPlan(any())).thenAnswer(
        (_) async => UserPlan.initial().copyWith(dailyTargetPerVakit: 4));
    when(() => repo.getDailyLogs(any(), any())).thenAnswer((_) async => []);
    when(() => repo.saveMetrics(any(), any())).thenAnswer((_) async {});
    when(() => repo.saveUserPlan(any(), any())).thenAnswer((_) async {});
    final b = KazaBloc(kazaRepository: repo, userRepository: user);
    addTearDown(b.close);

    b.add(CalculateInitialDebt(
      birthDate: DateTime(1990, 5, 15),
      pubertyAge: 12,
      startDate: DateTime(2015),
      hayzDaysPerMonth: 7,
    ));
    await b.stream.firstWhere((s) => s is KazaCalculated);
    b.add(const SaveCalculatedDebt());
    await b.stream.firstWhere((s) => s is KazaLoaded);

    final saved = verify(() => repo.saveMetrics('u', captureAny()))
        .captured
        .single as KazaMetrics;
    expect(saved.totalDebts['fajr'], 4614 - 1061);
    expect(saved.completedDebts['fajr'], 120);
    expect(saved.completedDebts['dhuhr'], 4614 - 1061); // toplamı aşamaz
    final plan = verify(() => repo.saveUserPlan('u', captureAny()))
        .captured
        .single as UserPlan;
    expect(plan.dailyTargetPerVakit, 4);
  });

  test('yarıda bırakılan hesap kayıtlı duruma döner', () async {
    final user = _UserRepo();
    when(user.getOrCreateAnonymousUserId).thenAnswer((_) async => 'u');
    when(() => repo.getUserPlan(any())).thenAnswer((_) async => null);
    when(() => repo.getDailyLogs(any(), any())).thenAnswer((_) async => []);
    final b = KazaBloc(kazaRepository: repo, userRepository: user);
    addTearDown(b.close);

    b.add(CalculateInitialDebt(
        birthDate: DateTime(1990), startDate: DateTime(2015)));
    await b.stream.firstWhere((s) => s is KazaCalculated);
    b.add(const DiscardCalculation());
    final s = await b.stream.firstWhere((s) => s is KazaLoaded) as KazaLoaded;
    expect(s.metrics, metrics);
  });

  test('bulut kurulu değilken bekleyen değişiklik sıfırlanmaz', () async {
    when(() => repo.syncWithCloud(any())).thenAnswer((_) async => false);
    const loaded = KazaLoaded(userId: 'u', metrics: metrics, pendingChanges: 7);
    bloc.emit(loaded);
    bloc.add(const SyncDataWithCloud());
    await untilCalled(() => repo.syncWithCloud('u'));
    await pumpEventQueue();
    expect(bloc.state, loaded);
  });
}
