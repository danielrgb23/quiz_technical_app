import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_flow/quiz_flow.dart';
import 'package:quiz_module/quiz_module.dart';

import 'fakes.dart';

class _CountingProgressRepository extends FakeProgressRepository {
  int saves = 0;

  @override
  Future<Result<void>> save(QuestionProgress progress) {
    saves++;
    return super.save(progress);
  }
}

class _CountingStatsGateway extends FakeStatsSyncGateway {
  final List<int> xpTotals = [];

  @override
  Future<void> enqueueStats({
    required int xpTotal,
    required int streakDays,
    DateTime? streakLastCompletedAt,
  }) async => xpTotals.add(xpTotal);
}

void main() {
  late _CountingProgressRepository progress;
  late _CountingStatsGateway stats;
  late FakeQuestionRepository questions;

  setUp(() {
    progress = _CountingProgressRepository();
    stats = _CountingStatsGateway();
    questions = FakeQuestionRepository([makeQuestion('q1')]);
  });

  QuizSessionCubit buildCubit() {
    final storage = FakeLocalStorage();
    return QuizSessionCubit(
      StartSessionUseCase(questions, progress),
      AnswerQuestionUseCase(progress, SpacedRepetitionScheduler()),
      CompleteSessionUseCase(storage, StreakService(), stats),
      GetUserStatsUseCase(storage, questions, progress, StreakService()),
      FakeQuestionReportRepository(),
      FakeAnalyticsService(),
      LearningPathService(questions, storage),
    );
  }

  test('toque duplo em confirmar grava a resposta uma vez só', () async {
    final cubit = buildCubit();
    await cubit.start(mode: SessionMode.topic, topic: 'flutter', size: 1);
    cubit.selectOption(0);

    await Future.wait([cubit.confirm(), cubit.confirm()]);

    expect(cubit.state, isA<QuizSessionFeedback>());
    expect(progress.saves, 1);
  });

  test('toque duplo no último "entendi" conclui a sessão uma vez só', () async {
    final cubit = buildCubit();
    await cubit.start(mode: SessionMode.topic, topic: 'flutter', size: 1);
    cubit.selectOption(0);
    await cubit.confirm();

    await Future.wait([
      cubit.acknowledgeFeedback(),
      cubit.acknowledgeFeedback(),
    ]);

    expect(cubit.state, isA<QuizSessionSummary>());
    expect(stats.xpTotals, [30]); // 10 do acerto + 20 de bônus, uma vez
  });

  test('questão única: toque duplo em confirmar grava uma vez só', () async {
    final cubit = SingleQuestionCubit(
      questions,
      AnswerQuestionUseCase(progress, SpacedRepetitionScheduler()),
    );
    await cubit.load('q1');
    cubit.selectOption(1);

    await Future.wait([cubit.confirm(), cubit.confirm()]);

    expect((cubit.state as SingleQuestionLoaded).answer?.isCorrect, isFalse);
    expect(progress.saves, 1);
  });
}
