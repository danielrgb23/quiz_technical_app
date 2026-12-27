# Quiz Technical App

[![CI](https://github.com/danielrgb23/quiz_technical_app/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/danielrgb23/quiz_technical_app/actions/workflows/ci.yml)

> **In short:** an offline-first Flutter app to study for technical interviews the way you learn a
> language: short lessons, spaced repetition and a daily streak. A separate Python pipeline uses an LLM to
> turn open-source interview questions into a versioned, checksummed question bank. The app ships with that
> bank and never calls an AI model at runtime.

Entrevistas técnicas cobram muitos conceitos, e o material costuma estar em listas enormes no GitHub, sem
ordem nem feedback. O app transforma essas listas em trilhas curtas: você pratica, erra, lê a explicação e
revê na hora certa. O conteúdo atual é de **desenvolvimento mobile** (267 questões em 14 tópicos), e nada
no app é específico de mobile.

- **Trilhas por tópico**: lições de 5 questões; a próxima só libera com 80% de acertos.
- **Repetição espaçada**: um erro volta em 1 dia; acertos seguidos espaçam a revisão (1, 3, 7 e 21 dias).
- **Desafio diário, XP e streak**: 10 questões por dia, as mesmas para todo mundo.
- **Offline-first**: o banco vem embarcado e o progresso é gravado primeiro no aparelho.
- **Explicação em toda resposta**, alternativas embaralhadas a cada exibição e botão para reportar questão.
- Convidado, e-mail ou Google; português, inglês e espanhol na interface (as questões são em português).

## Baixe e teste (Android 7.0+)

**[⬇️ Baixar o APK 1.0.0](https://github.com/danielrgb23/quiz_technical_app/releases/latest)**, abrir o
arquivo no celular, permitir a instalação se o Android pedir e tocar em **Continuar como convidado**.

SHA-256: `11f73eea26a4df8faf365d5500490894337d6e5410d268de21d2c685d159415d`

## Arquitetura

O projeto tem duas partes independentes, ligadas só pelo arquivo do banco de questões.

```mermaid
flowchart LR
  subgraph pipeline["pipeline/ (Python, roda à mão)"]
    fontes["Repositórios de<br/>perguntas (markdown)"] --> parse["fetch + parse"]
    parse --> llm["generate<br/>LLM com saída estruturada"]
    llm --> validate["validate<br/>schema e duplicadas"]
    validate --> export["export<br/>JSON + manifest SHA-256"]
  end

  export -->|"asset embarcado"| bank

  subgraph app["app/ (Flutter, monorepo Melos)"]
    shell["quiz_app<br/>rotas, DI, flavors"] --> features["features/*<br/>telas e Cubits"]
    features --> modules["modules/*<br/>casos de uso e regras"]
    modules --> bank[("question_bank<br/>Drift / SQLite")]
  end

  bank <-.->|"fila offline, só stg e prod"| firebase[("Firebase")]
```

- `modules/*` tem domínio e dados, sem telas, e nunca depende de `features/*`; uma feature nunca depende de
  outra. O `quiz_app` compõe tudo.
- Estado com Cubit e Freezed, rotas com auto_route, injeção com get_it e injectable.
- O flavor `dev` troca todo o Firebase por implementações falsas: roda sem conta, chave ou rede.

Guia completo em [`app/docs/02-architecture.md`](app/docs/02-architecture.md).

## Onde entra a IA

Na **produção do conteúdo**, não no app. O pipeline manda cada pergunta a um modelo da Anthropic com um JSON
Schema, valida a resposta, descarta o que falhar e exporta o banco com checksum. Usar o app não gera custo de
IA; gerar questões custa uma chamada por questão, e `generate --dry-run` mostra a contagem antes. O texto pode
ter imprecisões, daí o botão de reportar. Processo e fontes em
[`docs/banco-de-questoes.md`](docs/banco-de-questoes.md).

O repositório também está pronto para agentes de código: [`AGENTS.md`](AGENTS.md), specs em
[`openspec/`](openspec/) e servidores MCP do Dart e do Marionette em [`.mcp.json`](.mcp.json).

## Como rodar

Com o Flutter 3.50.4 (fixado em [`app/.fvmrc`](app/.fvmrc)) e um emulador ou aparelho Android:

```bash
git clone https://github.com/danielrgb23/quiz_technical_app.git && cd quiz_technical_app/app
make setup          # dependências, geração de código e traduções
make run-quiz-dev   # flavor dev, sem backend
```

`make help` lista o resto. Flavors, Firebase e build de produção: [`docs/build-e-release.md`](docs/build-e-release.md).

## Testes e CI

```bash
make ci             # em app/: analyze, strings fixas, formatação e testes
```

A cada PR o CI roda `make ci` a partir de um clone limpo e compila o APK de debug do flavor dev. Os testes
cobrem as regras de estudo (repetição espaçada, streak, trilha, XP), a fila offline, os fluxos de tela, a
integridade do banco embarcado e a subida do app dev completo.

O job do pipeline (38 testes offline e validação do banco) só roda por disparo manual, por
[decisão registrada](openspec/specs/ci-scope-policy/spec.md), e nenhum job chama o LLM.

## Limitações

- O iOS não é verificado no CI.
- Os fluxos de login e sincronização têm testes com implementações falsas; o Firebase real não é exercitado no CI.
- A atualização do banco pela rede está implementada, mas não ligada: banco novo chega com versão nova do app.
- Lições concluídas ficam só no aparelho; XP, streak e progresso por questão são sincronizados.

## Documentação

| Assunto | Onde |
|---|---|
| Banco de questões: fontes, processo, novas áreas | [`docs/banco-de-questoes.md`](docs/banco-de-questoes.md) |
| Dados do usuário e privacidade | [`docs/privacidade.md`](docs/privacidade.md) |
| Flavors, build e publicação | [`docs/build-e-release.md`](docs/build-e-release.md) |
| Specs originais e o que mudou desde então | [`docs/specs/`](docs/specs/README.md) |
| Guias de engenharia do app | [`app/docs/`](app/docs/) |
| Pipeline | [`pipeline/README.md`](pipeline/README.md) |

## Licenças

O app parte do boilerplate [prodevcom/flutter-mono-repo](https://github.com/prodevcom/flutter-mono-repo), MIT,
© 2026 Marcelo Mussi ([`app/LICENSE`](app/LICENSE)). As fontes das questões têm licenças próprias, listadas com
as atribuições em [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). O repositório ainda não define uma licença
geral para o restante do código.
