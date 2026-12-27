# Banco de questões: origem, processo e como ampliar

O conteúdo do app é gerado pelo [`pipeline/`](../pipeline/) a partir de repositórios públicos de
perguntas de entrevista. O pipeline roda à mão, nunca em runtime do app.

## O que é coletado

Só o **markdown público** (`README.md`) dos repositórios listados em
[`pipeline/sources.yaml`](../pipeline/sources.yaml): nada de issues, pull requests, contribuidores ou
dados de usuários. Cada fonte declara repositório, arquivos, tópico padrão e licença.

| Fonte | Tópico | Licença | Questões no banco atual |
|---|---|---|---|
| [MindorksOpenSource/android-interview-questions](https://github.com/MindorksOpenSource/android-interview-questions) | Android | Apache-2.0 | 107 |
| [thecodexhub/flutter-interview-questions](https://github.com/thecodexhub/flutter-interview-questions) | Flutter | MIT | 88 |
| [onthecodepath/iOS-Interview-Questions](https://github.com/onthecodepath/iOS-Interview-Questions) | iOS | a confirmar | 41 |
| [weeeBox/mobile-system-design](https://github.com/weeeBox/mobile-system-design) | System Design | a confirmar | 1 |
| Geradas internamente com revisão manual (Dart, Kotlin, performance etc.) | vários | — | 30 |

Atribuições e situação das licenças: [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).

O banco embarcado (versão 3) tem **267 questões** em 14 tópicos: Android, Flutter, iOS, Dart,
performance, storage, concorrência, arquitetura, system design, Kotlin, state management, Swift,
networking e testes.

## Como é processado

1. **`fetch`** baixa cada arquivo e guarda o SHA-256; se o conteúdo não mudou, nada é refeito.
2. **`parse`** transforma títulos e listas em pares pergunta/resposta. Cada fonte tem um mínimo
   esperado (`min_expected_pairs`); se uma mudança no repositório derrubar a extração, o resultado
   anterior é preservado.
3. **`generate`** pede a um LLM (Anthropic) uma questão de múltipla escolha por par: 5 alternativas
   plausíveis e uma explicação, em saída estruturada (JSON Schema). Quando a fonte só tem a pergunta, o
   LLM também escreve a resposta e a questão recebe `generated_answer: true`. São 137 das 267 atuais,
   contando as 30 geradas internamente.
4. **`validate`** aplica o schema estrito e descarta falhas e repetidas; o que é rejeitado vai para
   `data/review/` com o motivo.
5. **`export`** grava `questions_v<N>.json` e `manifest.json` com versão, contagem, fontes, licenças e
   o checksum SHA-256.

Os ids são determinísticos, então reexecutar não duplica nem gasta chamadas. Como parte do texto vem de
um LLM, **pode haver imprecisões**: o app tem o botão **Reportar questão**, que registra o id em uma
coleção protegida do Firestore (flavors stg/prod).

Se você é autor de uma das fontes e quer ajustar ou remover o uso do seu conteúdo, abra uma issue.

## Rodar o pipeline

Só é preciso para adicionar fontes ou regenerar questões; o app já vem com o banco embarcado.

```bash
cd pipeline
python3 -m venv .venv
.venv/bin/pip install -e ".[dev]"
.venv/bin/python -m pytest             # offline, sem chave
.venv/bin/python -m pipeline validate  # offline, sem chave
```

Para gerar, copie `.env.example` para `.env`, preencha `ANTHROPIC_API_KEY` e estime o custo antes (1
chamada ao modelo por questão):

```bash
.venv/bin/python -m pipeline generate --dry-run
.venv/bin/python -m pipeline run --bump
```

Todos os comandos estão em [`pipeline/README.md`](../pipeline/README.md).

## Abrir uma nova área (backend, dados, DevOps…)

A lista de trilhas da Home vem dos `topic` presentes no banco, e cada tópico ganha sozinho a sua trilha,
o seu progresso e a sua entrada na revisão e nas estatísticas.

1. **Adicione uma fonte** em `pipeline/sources.yaml` (confira a licença no repositório de origem) ou
   escreva as questões direto no formato do banco.
2. **Inclua o tópico na taxonomia** (`TOPICS` em
   [`pipeline/pipeline/schema.py`](../pipeline/pipeline/schema.py)): o `validate` rejeita tópicos fora dela.
3. **Gere e exporte** com `pipeline run --bump`.
4. **Embarque** o JSON e o manifest em `app/quiz_app/assets/question_bank/` e publique uma versão do app.
5. *(Opcional)* Dê um ícone ao tópico em
   [`home_page.dart`](../app/packages/features/home_flow/lib/src/presentation/pages/home_page.dart).

## Limitações conhecidas

- As 30 questões internas existem só no asset do app, não em `pipeline/data/`. Um `export` feito hoje
  sairia com 237 questões e com o número 3, o mesmo da versão já embarcada. Antes do próximo export é
  preciso levar essas questões para o pipeline.
- A atualização do banco pela rede está implementada e testada (`BankSyncService`, com checksum), mas
  ainda não ligada: o app registra um remoto falso em todos os flavors. Hoje, banco novo chega com versão
  nova do app.
