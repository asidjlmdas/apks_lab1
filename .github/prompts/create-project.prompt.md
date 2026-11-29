---
agent: build-engineer
description: Створює початковий Java-проєкт Hello World (skill project-scaffold)
---

# /create-project

Використовує skill `project-scaffold`.

## Передумови
- виконано `/git-init` (є `.gitignore` із `build/`).

## Дії
1. Прочитай `.github/skills/project-scaffold/SKILL.md`.
2. Виконай `bash .github/agent-tools/apply.sh project-scaffold`.
3. Покажи статуси файлів `CREATED` / `SKIP` / `CONFLICT`.
4. Якщо є `CONFLICT` (наприклад, `README.md` - заглушка з нового репозиторію): покажи `diff` і запитай користувача, чи замінити файл. Після явного «так» виконай `bash .github/agent-tools/apply.sh project-scaffold --overwrite <файл>`.

## Очікувані файли
`README.md`, `.gitattributes`, `src/main/java/ua/lpnu/apks/hello/HelloApp.java`, `src/main/java/ua/lpnu/apks/hello/Greeter.java`.

## Перевірка
- `test -f src/main/java/ua/lpnu/apks/hello/HelloApp.java`;
- `grep -q "java -jar build/hello.jar" README.md`.

## Повідомлення про помилку
- `CONFLICT` без згоди користувача на заміну: `[create-project] ERROR - CONFLICT <файл>`, файл не змінювати.

## Кінцевий рядок
`[create-project] OK` (були `CREATED` або `REPLACED`) або `[create-project] SKIP` (усе вже відповідає шаблонам).
