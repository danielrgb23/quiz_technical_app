import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:quiz_flow/quiz_flow.dart';
import 'package:quiz_module/quiz_module.dart';
import 'package:shared/shared.dart' show FakeSoundService, SoundService;

import 'fakes.dart';

/// Router mínimo com as mesmas rotas do app para os deeplinks do quiz.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: 'HomeStub',
      path: AppRoutes.home,
      initial: true,
      builder: (_, _) => const Scaffold(body: Text('HOME')),
    ),
    AutoRoute(page: DailyChallengeRoute.page, path: AppRoutes.daily),
    AutoRoute(page: ReviewRoute.page, path: AppRoutes.review),
  ];
}

void main() {
  late QuizLocalizations l10n;

  setUp(() async {
    l10n = await QuizLocalizations.delegate.load(const Locale('pt'));
    final questions = FakeQuestionRepository([makeQuestion('q1')]);
    final progress = FakeProgressRepository();
    final storage = FakeLocalStorage();
    GetIt.I.registerSingleton<SoundService>(FakeSoundService());
    GetIt.I.registerFactory<QuizSessionCubit>(
      () => QuizSessionCubit(
        StartSessionUseCase(questions, progress),
        AnswerQuestionUseCase(progress, SpacedRepetitionScheduler()),
        CompleteSessionUseCase(
          storage,
          StreakService(),
          FakeStatsSyncGateway(),
        ),
        GetUserStatsUseCase(storage, questions, progress, StreakService()),
        FakeQuestionReportRepository(),
        FakeAnalyticsService(),
        LearningPathService(questions, storage),
      ),
    );
  });

  tearDown(() async => GetIt.I.reset());

  /// Abre o app frio direto em [path], sem a Home por baixo.
  Future<void> openDeepLink(WidgetTester tester, String path) async {
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('pt'),
        supportedLocales: QuizLocalizations.supportedLocales,
        localizationsDelegates: const [
          QuizLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _TestRouter().config(
          deepLinkBuilder: (_) => DeepLink.path(path),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('revisão vazia tem saída, mesmo aberta por deeplink', (
    tester,
  ) async {
    await openDeepLink(tester, AppRoutes.review);
    expect(find.text(l10n.emptyReviewMessage), findsOneWidget);

    await tester.tap(find.text(l10n.summaryFinish));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('desafio diário por deeplink termina na Home', (tester) async {
    await openDeepLink(tester, AppRoutes.daily);

    await tester.tap(find.text('certa'));
    await tester.pump();
    await tester.tap(find.text(l10n.confirmButtonLabel));
    // O CTA do card pulsa para sempre: pumpAndSettle não assenta aqui.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(l10n.understoodButtonLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));

    await tester.tap(find.text(l10n.summaryFinish));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });
}
