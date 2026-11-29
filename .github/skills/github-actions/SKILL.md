---
name: github-actions
description: Створює .github/workflows/ci.yml з однією job і матрицею ubuntu-latest, windows-latest, macos-latest, яка запускає ci.sh або ci.bat і зберігає hello.jar як артефакт.
---

# github-actions

## Призначення

Створює workflow GitHub Actions, який на трьох операційних системах виконує checkout,
готує JDK 17, запускає скрипт складання (`ci.sh` або `ci.bat`) і зберігає `hello.jar`
та звіти тестів як артефакти. Сам workflow не містить команд складання - уся логіка в
скриптах, тому локальний і CI-результат збігаються.

## Коли застосовувати

- немає `.github/workflows/ci.yml`;
- користувач запускає `/create-actions` або `/init`.

## Вхід

| Параметр | Значення |
|---|---|
| гілки | push: `develop`, `master`, `main`, `feature/**`; pull request: `develop`, `master`, `main` |
| ОС | `ubuntu-latest`, `windows-latest`, `macos-latest` |
| скрипти | `ci.sh` (Linux, macOS), `ci.bat` (Windows) - створює `build-and-test` |

Приклад виклику: `/create-actions`.

## Кроки

1. Перевірити, що існують `ci.sh` і `ci.bat`; інакше - `ERROR`, запропонувати `/create-build`.
2. Виконати `bash .github/agent-tools/apply.sh github-actions`.
3. Перевірити YAML (`python3 -c "import yaml; yaml.safe_load(open('.github/workflows/ci.yml'))"`).
4. Нагадати користувачу, що фактичний запуск Actions відбудеться після `git push`.

## Вихід

```
.github/workflows/ci.yml
```

## Перевірки

- файл є коректним YAML і містить розділ `jobs`;
- у `matrix.os` є всі три ОС;
- кожен крок `run:` лише запускає `bash ./ci.sh` або `ci.bat`;
- у файлі немає токенів чи паролів (використовуються тільки стандартні `uses:` дії).

## Типова помилка

**`Process completed with exit code 1` лише на Windows** - зазвичай шлях або перенос рядка.
Тому `.gitattributes` вимагає CRLF для `*.bat`, а workflow викликає `ci.bat` через `shell: cmd`.
Якщо workflow потрапив у `CONFLICT`, агент не затирає чужі зміни, а показує різницю.
