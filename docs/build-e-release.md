# Flavors, build e publicação

| Flavor | Entry point | Backend |
|---|---|---|
| **dev** | `lib/main_dev.dart` | Nenhum: dados fake e offline |
| **stg** | `lib/main_stg.dart` | Firebase |
| **prod** | `lib/main_prod.dart` | Firebase |

A configuração de cada um está em `app/quiz_app/env/*.json`, passada por `--dart-define-from-file`.

```bash
cd app
make run-quiz-dev          # Android, dev
make run-quiz-stg          # Android, stg
make run-quiz-prod         # Android, prod
make run-quiz-dev-ios      # iOS, dev (ainda sem scheme por flavor)

make build-quiz-apk-debug  # APK dev de debug, o mesmo do CI
make build-quiz-apk-dev    # APK dev de release
make build-quiz-apk-prod   # APK prod assinado e ofuscado
make build-quiz-ios-dev    # iOS dev (--no-codesign)
make build-quiz-ios-prod   # iOS prod (--no-codesign)
```

## Firebase (só stg e prod)

`google-services.json` e `lib/firebase_options.dart` são gitignored. Em um clone limpo, `make setup` cria
um `firebase_options.dart` de exemplo para o projeto analisar e compilar; ele lança um erro claro se
stg/prod forem abertos sem configuração. Gere os arquivos reais com `flutterfire configure` em
`app/quiz_app`.

## Release Android

`make build-quiz-apk-prod` equivale a `flutter build apk --release --flavor prod -t lib/main_prod.dart
--dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols`. O APK sai em
`app/quiz_app/build/app/outputs/flutter-apk/app-prod-release.apk`. Guarde `build/symbols` de cada versão
para ler as stack traces do Crashlytics.

A assinatura usa o keystore apontado por `app/quiz_app/android/key.properties` (gitignored, com
`storeFile`, `storePassword`, `keyAlias` e `keyPassword`; o `.jks` fica fora do repositório). Sem esse
arquivo o release cai na chave de debug: serve para testar, **não** para publicar. No iOS é preciso
assinar pelo Xcode.

Para publicar:

```bash
gh release create v1.0.0 app/quiz_app/build/app/outputs/flutter-apk/app-prod-release.apk \
  --title "Quiz Mobile 1.0.0"
```

Depois, atualize a versão e o SHA-256 no [README](../README.md).
