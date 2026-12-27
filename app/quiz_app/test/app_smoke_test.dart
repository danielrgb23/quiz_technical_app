import 'package:auth_flow/auth_flow.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/home_flow.dart';
import 'package:material_ui/material_ui.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_app/app.dart';
import 'package:quiz_app/di/injection.dart';
import 'package:quiz_flow/quiz_flow.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sobe o app do flavor dev de verdade (DI completa, router, banco embarcado),
/// trocando só o que depende de plataforma: SQLite em memória e som.
void main() {
  /// Alterna tempo real (I/O do banco e dos assets) e frames.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  tearDown(() async => getIt.reset());

  testWidgets('convidado entra e abre a trilha de um tópico', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await tester.runAsync(() async {
      await configureDependencies('dev');
      getIt.allowReassignment = true;
      getIt.registerSingleton<QuestionBankDb>(
        QuestionBankDb(NativeDatabase.memory()),
      );
      getIt.registerSingleton<SoundService>(FakeSoundService());
      await bootstrapQuestionBank();
    });

    await tester.pumpWidget(const App());
    await settle(tester);

    // Sem sessão, o AuthGuard leva ao login.
    final login = tester.element(find.byType(LoginPage));
    await tester.tap(find.text(AuthLocalizations.of(login)!.continueAsGuest));
    await settle(tester);

    // Home com os tópicos vindos do banco embarcado.
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('android'), findsOneWidget);

    await tester.tap(find.text('android'));
    await settle(tester);

    expect(find.byType(TopicPathPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => getIt<QuestionBankDb>().close());
  });
}
