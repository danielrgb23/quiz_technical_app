# Guia para agentes

Monorepo com duas partes independentes: `app/` (Flutter, workspace Melos) e `pipeline/` (Python 3.11+, gera o
banco de questões com LLM). Visão geral em [README.md](README.md).

## Comandos

```bash
# app/ (Flutter 3.50.4, ver app/.fvmrc)
make setup                 # clone limpo: dependências, código gerado e l10n
make gen && make l10n      # depois de mexer em Freezed, injectable, Drift, rotas ou .arb
make ci                    # analyze, strings fixas, formatação e testes; rode antes de commitar
make build-quiz-apk-debug  # APK dev, sem segredos

# pipeline/
python3 -m venv .venv && .venv/bin/pip install -e ".[dev]"
.venv/bin/python -m pytest && .venv/bin/python -m pipeline validate   # offline, sem chave
```

Testes de um pacote só: `cd app/packages/<pacote> && flutter test`.

## Estrutura

- `app/quiz_app/`: casca do app (flavors, DI, rotas, `RealAccountMergeService`).
- `app/packages/modules/*`: domínio e dados, sem UI. `question_bank` (Drift, fila de sync) e `quiz` (regras de
  estudo) concentram a lógica.
- `app/packages/features/*`: telas, Cubits, rotas e `.arb` de cada fluxo.
- `app/packages/{core,design_system,shared}`: base, componentes visuais e serviços transversais.
- `pipeline/pipeline/`: etapas `fetch`, `parse`, `generate`, `validate` e `export`.

## Regras

- `modules` nunca importa `features`; uma feature nunca importa outra. Só `shared`, `auth`, `user_profile` e
  `quiz_app` conhecem o Firebase.
- O flavor `dev` nunca chama o Firebase: serviço novo com Firebase precisa de um fake registrado em
  `quiz_app/lib/di/injection.dart`.
- Importe `package:material_ui/material_ui.dart`: `package:flutter/material.dart` está depreciado no Flutter 3.50.
- Texto de tela vai nos `.arb` (en, es, pt). `scripts/check_hardcoded_strings.sh` barra literais.
- Erros de domínio voltam como `Result`/`Failure`, não como exceção.
- Bug corrigido leva teste. Prefira os fakes de `test/fakes.dart`; mocktail quando não houver fake.
- Mudança de comportamento passa pelo OpenSpec: `/opsx:propose`, `/opsx:apply`, `/opsx:archive` (em
  `.claude/`). `openspec/specs/` descreve o comportamento atual; `docs/specs/` é histórico.
- Commits em português, no formato conventional commits.

## Não faça

- Editar ou versionar código gerado: `*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`,
  `*.module.dart`, `l10n/generated/`.
- Editar `assets/question_bank/` à mão: o checksum do manifest e um teste conferem o arquivo.
- Rodar `pipeline generate` ou `pipeline run` sem pedido explícito: cada questão custa uma chamada paga. Nenhum
  job de CI pode chamá-los, e o job do pipeline só roda por disparo manual
  (`openspec/specs/ci-scope-policy`).
- Versionar `google-services.json`, `firebase_options.dart`, `key.properties`, `.env` ou keystores.

## MCP

`.mcp.json` traz o servidor do Dart (`dart mcp-server`: análise, testes, pub) e o Marionette, que dirige o app
dev em debug (`dart pub global activate marionette_mcp`).
