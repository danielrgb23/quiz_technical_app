# Avisos de terceiros

Este arquivo reúne as atribuições do material de terceiros usado neste repositório e no app. Os
textos integrais das licenças estão em [`third_party/licenses/`](third_party/licenses/) e em
[`app/LICENSE`](app/LICENSE).

## Código

| Material | Onde é usado | Licença | Copyright |
|---|---|---|---|
| [prodevcom/flutter-mono-repo](https://github.com/prodevcom/flutter-mono-repo) | Base do workspace em `app/` (estrutura, `core`, `design_system`, guias), depois modificada | MIT, em [`app/LICENSE`](app/LICENSE) | © 2026 Marcelo Mussi |

As dependências Dart e Python não são copiadas para o repositório e seguem as próprias licenças.

## Banco de questões

As questões em `pipeline/data/` e `app/quiz_app/assets/question_bank/` são **obras modificadas**: as
perguntas dos repositórios abaixo foram traduzidas para o português, reescritas como múltipla escolha
e receberam alternativas e explicações geradas por LLM. O campo `source` de cada questão indica a origem.

| Fonte (`source`) | Questões | Licença | Copyright |
|---|---|---|---|
| [MindorksOpenSource/android-interview-questions](https://github.com/MindorksOpenSource/android-interview-questions) (`mindorks_android`) | 107 | Apache-2.0, em [`android-interview-questions-Apache-2.0.txt`](third_party/licenses/android-interview-questions-Apache-2.0.txt) | © 2025 Amit Shekhar |
| [thecodexhub/flutter-interview-questions](https://github.com/thecodexhub/flutter-interview-questions) (`codexhub_flutter`) | 88 | MIT, em [`flutter-interview-questions-MIT.txt`](third_party/licenses/flutter-interview-questions-MIT.txt) | © 2024 Sandip Pramanik |
| [onthecodepath/iOS-Interview-Questions](https://github.com/onthecodepath/iOS-Interview-Questions) (`onthecodepath_ios`) | 41 | **A confirmar** | Autores do repositório |
| [weeeBox/mobile-system-design](https://github.com/weeeBox/mobile-system-design) (`weeebox_system_design`) | 1 | **A confirmar** | © 2021-present Alex Lementuev |

O repositório do Mindorks não tem arquivo `NOTICE` a reproduzir.

### Licenças a confirmar

`pipeline/sources.yaml` e o `manifest.json` declaram MIT para as duas últimas fontes, mas a conferência
feita em 27/12/2026 não encontrou essa licença nos repositórios de origem: `iOS-Interview-Questions` não
publica arquivo de licença e `mobile-system-design` publica um `LICENSE.md` próprio, que não é MIT.
A situação dessas 42 questões está pendente de decisão do mantenedor.
