import 'package:auth_module/auth_module.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_app/services/real_account_merge_service.dart';
import 'package:quiz_module/quiz_module.dart';
import 'package:shared/shared.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockProgressRepository extends Mock implements ProgressRepository {}

class _MockGetStats extends Mock implements GetRawLocalStatsUseCase {}

class _MockSetStats extends Mock implements SetRawLocalStatsUseCase {}

class _MockReader extends Mock implements FirestoreProgressReader {}

void main() {
  const user = User(id: 'u1', email: 'a@b.dev', name: 'Ana');
  final yesterday = DateTime(2026, 12, 26);

  late _MockAuthRepository auth;
  late _MockProgressRepository progress;
  late _MockGetStats getStats;
  late _MockSetStats setStats;
  late RealAccountMergeService service;

  setUpAll(() {
    registerFallbackValue(const QuestionProgress(questionId: '_'));
    registerFallbackValue(const RawLocalStats(xpTotal: 0, streakDays: 0));
  });

  setUp(() {
    auth = _MockAuthRepository();
    progress = _MockProgressRepository();
    getStats = _MockGetStats();
    setStats = _MockSetStats();
    final reader = _MockReader();
    service = RealAccountMergeService(
      auth,
      progress,
      getStats,
      setStats,
      reader,
    );

    when(() => auth.currentUid).thenReturn('u1');
    when(
      () => auth.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Result.success(user));
    when(progress.getAll).thenAnswer((_) async => Result.success([]));
    when(
      () => progress.save(any()),
    ).thenAnswer((_) async => Result.success(null));
    when(() => setStats(any())).thenAnswer((_) async {});
    when(() => reader.fetchAll('u1')).thenAnswer(
      (_) async => RemoteProgressSnapshot(
        perQuestion: const [QuestionProgress(questionId: 'q1')],
        xpTotal: 500,
        streakDays: 7,
        streakLastCompletedAt: yesterday,
      ),
    );
  });

  void localXp(int xp) => when(
    getStats.call,
  ).thenAnswer((_) async => RawLocalStats(xpTotal: xp, streakDays: 0));

  RawLocalStats savedStats() =>
      verify(() => setStats(captureAny())).captured.single as RawLocalStats;

  test('instalação nova: login traz o progresso remoto da conta', () async {
    localXp(0);

    await service.loginAndRestore(() async => Result.success(user));

    final saved = savedStats();
    expect(saved.xpTotal, 500);
    expect(saved.streakDays, 7);
    final question =
        verify(() => progress.save(captureAny())).captured.single
            as QuestionProgress;
    expect(question.questionId, 'q1');
  });

  test('sair e entrar na mesma conta não dobra o XP', () async {
    localXp(500);

    await service.loginAndRestore(() async => Result.success(user));

    expect(savedStats().xpTotal, 500);
  });

  test('sem convidado, respostas locais não são regravadas na conta', () async {
    localXp(0);
    when(progress.getAll).thenAnswer(
      (_) async => Result.success([
        QuestionProgress(questionId: 'q1', lastSeenAt: yesterday),
        QuestionProgress(questionId: 'só-local', lastSeenAt: yesterday),
      ]),
    );

    await service.loginAndRestore(() async => Result.success(user));

    // q1 local é mais recente que a remota; nada precisa ser gravado.
    verifyNever(() => progress.save(any()));
  });

  test('convidado que entra em conta existente soma os XPs', () async {
    localXp(30);

    await service.loginAndMerge(email: 'a@b.dev', password: 'x');

    expect(savedStats().xpTotal, 530);
  });

  test('login que falha não toca no progresso local', () async {
    localXp(30);

    final result = await service.loginAndRestore(
      () async => Result.failure(const NetworkFailure()),
    );

    expect(result.isFailure, isTrue);
    verifyNever(() => setStats(any()));
    verifyNever(() => progress.save(any()));
  });
}
