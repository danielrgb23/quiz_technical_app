#!/bin/bash
# Falha se encontrar strings de UI hardcoded (Text() e props de texto de
# widgets como title/label/hint/tooltip) fora dos arquivos gerados de l10n.
#
# Escopo: apenas texto de UI. Mensagens de domínio/exceção (message:,
# Failure) e dados de seed/fake não são cobertos — não são texto exibido
# diretamente sem passar por uma camada de apresentação localizável.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Locale fixo: com a faixa "À-ÿ" o grep do Linux abortava com "Invalid collation
# character" e a checagem aprovava tudo. Em C, um caractere que não é
# pontuação, dígito nem espaço é uma letra, acentuada ou não.
export LC_ALL=C
QUOTE="['\"]"
LETTER='[^[:punct:][:digit:][:space:]]'
PATTERN="Text\(\s*${QUOTE}${LETTER}|\b\w*(Label|Title|Hint|Tooltip):\s*${QUOTE}${LETTER}"

# grep devolve 1 quando não acha nada; 2 é erro e precisa derrubar a checagem.
STATUS=0
FOUND=$(grep -arnE "$PATTERN" quiz_app/lib packages --include="*.dart") || STATUS=$?
if [ "$STATUS" -gt 1 ]; then
  echo "grep falhou (código $STATUS)" >&2
  exit "$STATUS"
fi

MATCHES=$(echo "$FOUND" \
  | grep -a -v -E '\.g\.dart:|\.freezed\.dart:|\.config\.dart:|\.gr\.dart:' \
  | grep -a -v -E '/l10n/generated/|/generated/|/test/' \
  || true)

if [ -n "$MATCHES" ]; then
  echo "Strings de UI hardcoded encontradas (mova para os arquivos .arb):"
  echo "$MATCHES"
  exit 1
fi

echo "Nenhuma string de UI hardcoded encontrada."
