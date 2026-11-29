#!/usr/bin/env bash
# Застосовує шаблони skill-а до репозиторію без перезапису існуючих файлів.
# Використання: bash .github/agent-tools/apply.sh <skill> [каталог-призначення]
# Код завершення: 0 - немає конфліктів, 1 - є CONFLICT, 2 - помилка виклику.
set -u

skill="${1:-}"
target="${2:-.}"
if [ -z "$skill" ]; then
  echo "[apply] ERROR - не вказано skill (project-scaffold | build-and-test | github-actions)"
  exit 2
fi

src=".github/skills/$skill/templates"
if [ ! -d "$src" ]; then
  echo "[apply] ERROR - немає каталогу шаблонів: $src"
  exit 2
fi

created=0; skipped=0; conflicts=0
while IFS= read -r -d '' f; do
  rel="${f#"$src"/}"
  dst="$target/$rel"
  if [ ! -e "$dst" ]; then
    mkdir -p "$(dirname "$dst")"
    cp "$f" "$dst"
    case "$rel" in *.sh) chmod +x "$dst" ;; esac
    echo "CREATED  $rel"
    created=$((created + 1))
  elif cmp -s "$f" "$dst"; then
    echo "SKIP     $rel"
    skipped=$((skipped + 1))
  else
    echo "CONFLICT $rel (файл існує і відрізняється від шаблону, не перезаписано)"
    conflicts=$((conflicts + 1))
  fi
done < <(find "$src" -type f -print0 | sort -z)

echo "[apply:$skill] created=$created skipped=$skipped conflicts=$conflicts"
[ "$conflicts" -eq 0 ]
