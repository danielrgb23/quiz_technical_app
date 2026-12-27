import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:home_flow/home_flow.dart';
import 'package:mocktail/mocktail.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_module/quiz_module.dart';

class _MockQuestionRepository extends Mock implements QuestionRepository {}

class _MockGetUserStats extends Mock implements GetUserStatsUseCase {}

class _MockLearningPath extends Mock implements LearningPathService {}

class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: HomeRoute.page, path: AppRoutes.home, initial: true),
    for (final path in [AppRoutes.daily, AppRoutes.review])
      NamedRouteDef(
        name: path,
        path: path,
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.router.pop(),
            child: const Text('fim da sessão'),
          ),
        ),
      ),
  ];
}

void main() {
  late HomeLocalizations l10n;
  late int xp;

  setUp(() async {
    l10n = await HomeLocalizations.delegate.load(const Locale('pt'));
    xp = 0;
    final questions = _MockQuestionRepository();
    final stats = _MockGetUserStats();
    final path = _MockLearningPath();
    when(
      questions.getTopics,
    ).thenAnswer((_) async => Result.success(['flutter']));
    when(
      () => path.progress(any()),
    ).thenAnswer((_) async => const PathProgress(completed: 0, total: 3));
    when(
      stats.call,
    ).thenAnswer((_) async => Result.success(UserStats(xpTotal: xp)));
    GetIt.I.registerFactory(() => HomeCubit(questions, stats, path));
  });

  tearDown(() async => GetIt.I.reset());

  for (final mode in ['diário', 'revisão']) {
    testWidgets('XP é recarregado ao voltar da sessão ($mode)', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('pt'),
          supportedLocales: HomeLocalizations.supportedLocales,
          localizationsDelegates: const [
            HomeLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _TestRouter().config(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.xpTotalLabel(0)), findsOneWidget);

      await tester.tap(
        find.text(mode == 'diário' ? l10n.dailyChallengeCta : l10n.reviewCta),
      );
      await tester.pumpAndSettle();
      xp = 120; // a sessão rendeu XP
      await tester.tap(find.text('fim da sessão'));
      await tester.pumpAndSettle();

      expect(find.text(l10n.xpTotalLabel(120)), findsOneWidget);
    });
  }
}
