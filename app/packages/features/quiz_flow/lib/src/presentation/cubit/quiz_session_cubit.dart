import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_module/quiz_module.dart';
import 'package:shared/shared.dart';

import 'option_order.dart';
import 'quiz_session_state.dart';

/// ViewModel da sessão de quiz (MVVM: estado imutável + métodos de intenção;
/// a View só conhece este Cubit).
@injectable
class QuizSessionCubit extends Cubit<QuizSessionState> {
  QuizSessionCubit(
    this._startSessionUseCase,
    this._answerQuestionUseCase,
    this._completeSessionUseCase,
    this._getUserStatsUseCase,
    this._questionReportRepository,
    this._analyticsService,
    this._learningPathService,
  ) : super(const QuizSessionState.loading());

  final StartSessionUseCase _startSessionUseCase;
  final AnswerQuestionUseCase _answerQuestionUseCase;
  final CompleteSessionUseCase _completeSessionUseCase;
  final GetUserStatsUseCase _getUserStatsUseCase;
  final QuestionReportRepository _questionReportRepository;
  final AnalyticsService _analyticsService;
  final LearningPathService _learningPathService;

  QuizSession? _session;
  int? _lesson;
  int _streakDays = 0;
  DateTime? _questionStartedAt;

  /// Há uma intenção assíncrona em andamento. Sem isso, um toque duplo em
  /// "Confirmar" gravava a resposta duas vezes (e avançava a repetição
  /// espaçada) e um toque duplo no último "Entendi" somava o XP em dobro.
  bool _busy = false;

  QuizSession? get session => _session;

  Future<void> start({
    required SessionMode mode,
    String? topic,
    int size = 10,
    int? lesson,
  }) async {
    emit(const QuizSessionState.loading());
    _lesson = lesson;

    final statsResult = await _getUserStatsUseCase();
    _streakDays = statsResult.dataOrNull?.streakDays ?? 0;

    final result = await _startSessionUseCase.call(
      mode: mode,
      topic: topic,
      size: size,
      lesson: lesson,
    );
    if (result.isFailure) {
      emit(QuizSessionState.error(result.failureOrNull!.message));
      return;
    }

    _session = result.dataOrNull!;
    if (_session!.questions.isEmpty) {
      emit(const QuizSessionState.empty());
      return;
    }

    unawaited(
      _analyticsService.logEvent(
        'session_started',
        parameters: {'mode': mode.name, if (topic != null) 'topic': topic},
      ),
    );
    _emitCurrentQuestion();
  }

  void selectOption(int index) {
    final current = state;
    if (current is! QuizSessionQuestion) return;
    emit(current.copyWith(selectedIndex: index));
  }

  Future<void> confirm() => _exclusive(_confirm);

  Future<void> _confirm() async {
    final current = state;
    final session = _session;
    if (current is! QuizSessionQuestion ||
        current.selectedIndex == null ||
        session == null) {
      return;
    }

    final elapsedMs = _questionStartedAt == null
        ? 0
        : DateTime.now().difference(_questionStartedAt!).inMilliseconds;

    final result = await _answerQuestionUseCase.call(
      question: current.current,
      selectedIndex: current.selectedIndex!,
      elapsedMs: elapsedMs,
    );
    if (result.isFailure) {
      emit(QuizSessionState.error(result.failureOrNull!.message));
      return;
    }

    final answer = result.dataOrNull!;
    _session = session.copyWith(answers: [...session.answers, answer]);

    unawaited(
      _analyticsService.logEvent(
        'question_answered',
        parameters: {
          'topic': current.current.topic,
          'level': current.current.level,
          'correct': answer.isCorrect,
          'elapsedMs': elapsedMs,
        },
      ),
    );

    emit(
      QuizSessionState.feedback(
        current: current.current,
        answer: answer,
        index: current.index,
        total: current.total,
        optionOrder: current.optionOrder,
      ),
    );
  }

  /// Chamado pelo botão "entendi" (erro) ou automaticamente após acerto.
  Future<void> acknowledgeFeedback() => _exclusive(_acknowledgeFeedback);

  Future<void> _acknowledgeFeedback() async {
    final session = _session;
    if (session == null || state is! QuizSessionFeedback) return;

    final nextSession = session.copyWith(
      currentIndex: session.currentIndex + 1,
    );
    _session = nextSession;

    if (nextSession.isFinished) {
      final result = await _completeSessionUseCase.call(nextSession);
      if (result.isFailure) {
        emit(QuizSessionState.error(result.failureOrNull!.message));
        return;
      }
      final sessionResult = result.dataOrNull!;
      unawaited(
        _analyticsService.logEvent(
          'session_completed',
          parameters: {
            'mode': nextSession.mode.name,
            'score': sessionResult.correctCount,
          },
        ),
      );
      if (sessionResult.streakDays > _streakDays) {
        unawaited(
          _analyticsService.logEvent(
            'streak_incremented',
            parameters: {'days': sessionResult.streakDays},
          ),
        );
      }
      final outcome = await _recordLesson(nextSession, sessionResult);
      final wrongIds = {
        for (final a in sessionResult.wrongAnswers) a.questionId,
      };
      emit(
        QuizSessionState.summary(
          sessionResult,
          lesson: outcome,
          wrongQuestions: [
            for (final q in nextSession.questions)
              if (wrongIds.contains(q.id)) q,
          ],
        ),
      );
      return;
    }

    _emitCurrentQuestion();
  }

  Future<LessonOutcome?> _recordLesson(
    QuizSession session,
    SessionResult result,
  ) async {
    final lesson = _lesson;
    final topic = session.topic;
    if (lesson == null || topic == null || session.mode != SessionMode.topic) {
      return null;
    }
    final passed = LearningPathService.passed(
      correct: result.correctCount,
      total: result.totalQuestions,
    );
    final unlocked = await _learningPathService.recordLessonResult(
      topic: topic,
      lesson: lesson,
      correct: result.correctCount,
      total: result.totalQuestions,
    );
    return LessonOutcome(
      lesson: lesson,
      passed: passed,
      ratio: result.totalQuestions == 0
          ? 0
          : result.correctCount / result.totalQuestions,
      newlyUnlocked: unlocked,
    );
  }

  /// Report de questão (botão discreto na tela de feedback).
  Future<void> reportCurrentQuestion() async {
    final current = state;
    if (current is! QuizSessionFeedback) return;

    await _questionReportRepository.reportQuestion(current.current.id);
    unawaited(
      _analyticsService.logEvent(
        'question_flagged',
        parameters: {'id': current.current.id},
      ),
    );
  }

  Future<void> _exclusive(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  void _emitCurrentQuestion() {
    final session = _session!;
    _questionStartedAt = DateTime.now();
    final current = session.currentQuestion!;
    emit(
      QuizSessionState.question(
        current: current,
        index: session.currentIndex,
        total: session.questions.length,
        streakDays: _streakDays,
        optionOrder: shuffledOptionOrder(current.options.length),
      ),
    );
  }
}
