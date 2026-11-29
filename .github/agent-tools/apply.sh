#!/usr/bin/env bash
# Застосовує шаблони skill-а до репозиторію без перезапису існуючих файлів.
# Використання: bash .github/agent-tools/apply.sh <skill> [--overwrite <файл>]
# --overwrite дозволяє замінити ОДИН названий файл і застосовується лише після
# явної згоди користувача на заміну (інакше існуючі файли ніколи не змінюються).
# Код завершення: 0 - немає конфліктів, 1 - є CONFLICT, 2 - помилка виклику.
set -u

skill="${1:-}"
target="."
overwrite=""
if [ "${2:-}" = "--overwrite" ]; then
  overwrite="${3:-}"
  if [ -z "$overwrite" ]; then
    echo "[apply] ERROR - після --overwrite потрібно вказати файл"
    exit 2
  fi
fi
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
  elif [ "$rel" = "$overwrite" ]; then
    cp "$f" "$dst"
    echo "REPLACED $rel (замінено за явною згодою користувача)"
    created=$((created + 1))
  else
    echo "CONFLICT $rel (файл існує і відрізняється від шаблону, не перезаписано)"
    conflicts=$((conflicts + 1))
  fi
done < <(find "$src" -type f -print0 | sort -z)

echo "[apply:$skill] created=$created skipped=$skipped conflicts=$conflicts"
[ "$conflicts" -eq 0 ]
