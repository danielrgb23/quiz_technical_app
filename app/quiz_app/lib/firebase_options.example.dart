import 'package:firebase_core/firebase_core.dart';

/// Modelo de `firebase_options.dart` (gitignored), só para o projeto analisar
/// e compilar em um clone limpo. `make setup` copia este arquivo quando o real
/// não existe; o flavor dev nunca o usa. Para rodar stg/prod, gere o verdadeiro
/// com `flutterfire configure`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase não configurado: rode `flutterfire configure` em app/quiz_app '
    'antes de usar os flavors stg/prod.',
  );
}
