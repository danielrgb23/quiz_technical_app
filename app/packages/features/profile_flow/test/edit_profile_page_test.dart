import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile_flow/profile_flow.dart';
import 'package:user_profile_module/user_profile_module.dart';

class _MockUpdateAvatar extends Mock implements UpdateAvatarUseCase {}

class _InMemoryProfileRepository implements ProfileRepository {
  Profile profile = const Profile(
    id: 'u1',
    name: 'Ana',
    email: 'ana@example.com',
    bio: 'antiga',
  );

  @override
  Future<Result<Profile>> getProfile() async => Result.success(profile);

  @override
  Future<Result<Profile>> updateProfile(Profile updated) async =>
      Result.success(profile = updated);
}

class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: 'ProfileStub',
      path: AppRoutes.profile,
      initial: true,
      builder: (context, _) => Scaffold(
        body: TextButton(
          onPressed: () => context.router.pushPath(AppRoutes.editProfile),
          child: const Text('editar'),
        ),
      ),
    ),
    AutoRoute(page: EditProfileRoute.page, path: AppRoutes.editProfile),
  ];
}

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('salvar grava telefone e bio e volta ao perfil', (tester) async {
    final repository = _InMemoryProfileRepository();
    GetIt.I.registerFactory(
      () => ProfileCubit(
        GetProfileUseCase(repository),
        UpdateProfileUseCase(repository),
        _MockUpdateAvatar(),
      ),
    );
    final l10n = await ProfileLocalizations.delegate.load(const Locale('pt'));

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('pt'),
        supportedLocales: ProfileLocalizations.supportedLocales,
        localizationsDelegates: const [
          ProfileLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _TestRouter().config(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('editar'));
    await tester.pumpAndSettle();

    // O formulário abre preenchido com o que já existe.
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('antiga'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.phone),
      '81 99999-0000',
    );
    await tester.enterText(find.widgetWithText(TextFormField, l10n.bio), 'nova');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(repository.profile.phone, '81 99999-0000');
    expect(repository.profile.bio, 'nova');
    expect(find.text('editar'), findsOneWidget);
  });
}
