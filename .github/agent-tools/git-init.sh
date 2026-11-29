#!/usr/bin/env bash
# /git-init: перевіряє репозиторій, доповнює .gitignore відсутніми рядками, показує стан Git.
# Нічого не видаляє і не комітить.
set -u

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[git-init] ERROR - поточний каталог не є Git-репозиторієм (виконайте git init)"
  exit 1
fi

required=(
  "build/"
  "target/"
  "*.class"
  "*.log"
  ".idea/"
  ".vscode/"
  "*.iml"
  ".DS_Store"
  "Thumbs.db"
  ".env"
  "*.pem"
  "*.key"
)

touch .gitignore
added=0
for line in "${required[@]}"; do
  if ! grep -qxF -- "$line" .gitignore; then
    # гарантуємо перенос рядка в кінці файлу перед додаванням
    if [ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ]; then echo >> .gitignore; fi
    echo "$line" >> .gitignore
    echo "CREATED  .gitignore: +$line"
    added=$((added + 1))
  fi
done
[ "$added" -eq 0 ] && echo "SKIP     .gitignore (усі потрібні рядки вже є)"

echo "--- гілка: $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo '<без комітів>')"
git status --short
echo "[git-init] OK - додано рядків у .gitignore: $added"
