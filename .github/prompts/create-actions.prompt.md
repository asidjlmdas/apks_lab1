---
agent: build-engineer
description: Створює .github/workflows/ci.yml з матрицею Windows / Linux / macOS (skill github-actions)
---

# /create-actions

Використовує skill `github-actions`.

## Передумови
- існують `ci.sh` і `ci.bat` (результат `/create-build`).

## Дії
1. Прочитай `.github/skills/github-actions/SKILL.md`.
2. Виконай `bash .github/agent-tools/apply.sh github-actions`.
3. Перевір YAML: `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/ci.yml'))"`.

## Очікувані файли
`.github/workflows/ci.yml`.

## Перевірка
- у файлі є `ubuntu-latest`, `windows-latest`, `macos-latest`;
- кожен крок `run:` запускає лише `bash ./ci.sh` або `ci.bat`;
- YAML парситься без помилок.

## Повідомлення про помилку
- немає скриптів: `[create-actions] ERROR - спочатку виконайте /create-build`;
- `CONFLICT .github/workflows/ci.yml`: не перезаписувати, показати різницю.

## Кінцевий рядок
`[create-actions] OK` або `[create-actions] SKIP`.
