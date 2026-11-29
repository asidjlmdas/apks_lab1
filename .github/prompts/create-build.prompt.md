---
agent: build-engineer
description: Створює pom.xml, тестовану функцію, юніт-тести JUnit 5 і скрипти ci.sh / ci.bat (skill build-and-test)
---

# /create-build

Використовує skill `build-and-test`.

## Передумови
- існує `src/main/java/ua/lpnu/apks/hello/HelloApp.java` (результат `/create-project`);
- доступні `java` (17+) і `mvn` (3.9+).

## Дії
1. Прочитай `.github/skills/build-and-test/SKILL.md`.
2. Виконай `bash .github/agent-tools/apply.sh build-and-test`.
3. Виконай `bash ci.sh` і покажи останні рядки виводу.

## Очікувані файли
`pom.xml`, `ci.sh`, `ci.bat`, `Arithmetic.java`, `ArithmeticTest.java` (з тестом `BasicAddition`), `GreeterTest.java`, `HelloAppTest.java`.

## Перевірка
- `bash ci.sh` завершується кодом 0 і друкує `[ci] PASS`;
- існує `build/hello.jar`;
- `git status --short` не показує `build/`.

## Повідомлення про помилку
- немає `HelloApp.java`: `[create-build] ERROR - спочатку виконайте /create-project`;
- немає `java` або `mvn`: `[create-build] ERROR - не знайдено <програма>`; встановлення не виконувати;
- тест не пройшов: `[create-build] ERROR - ci.sh завершився з помилкою`, показати вивід.

## Кінцевий рядок
`[create-build] OK` або `[create-build] SKIP`.
