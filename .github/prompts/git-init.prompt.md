---
agent: build-engineer
description: Перевіряє Git-репозиторій, доповнює .gitignore, показує стан Git
---

# /git-init

## Передумови
- поточний каталог - корінь Git-репозиторію (є `.git`).

## Дії
1. Виконай `bash .github/agent-tools/git-init.sh`.
2. Покажи користувачу вивід: гілка, `git status --short`, які рядки додано до `.gitignore`.

## Очікувані файли
- `.gitignore` (містить щонайменше `build/`, `target/`, `*.class`, `*.log`, `.env`).

## Перевірка
- `grep -x "build/" .gitignore` знаходить рядок;
- повторний запуск дає `SKIP .gitignore` і `додано рядків: 0`.

## Повідомлення про помилку
- не Git-репозиторій: `[git-init] ERROR - поточний каталог не є Git-репозиторієм`. Запропонуй `git init`, але сам не виконуй.

## Кінцевий рядок
`[git-init] OK - додано рядків у .gitignore: <n>`
