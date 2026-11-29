---
name: build-and-test
description: Створює pom.xml (Maven, JUnit 5), тестовану функцію Arithmetic.add, юніт-тести та скрипти ci.sh / ci.bat. Застосовуй, коли потрібні складання й автоматичне тестування.
---

# build-and-test

## Призначення

Налаштовує складання й тестування Java-проєкту: `pom.xml` (результат у `build/hello.jar`),
тестовану функцію `Arithmetic.add`, юніт-тести JUnit 5 (серед них обов'язковий
`BasicAddition`) та скрипти `ci.sh` / `ci.bat`, які однаково запускаються локально й у CI.

## Коли застосовувати

- немає `pom.xml`, тестів або скриптів `ci.sh` / `ci.bat`;
- користувач запускає `/create-build` або `/init`.

## Вхід

| Параметр | Значення | Примітка |
|---|---|---|
| попередній skill | `project-scaffold` виконано | потрібен `HelloApp.java` |
| JDK / Maven | 17+ / 3.9+ | перевіряється командами `java -version`, `mvn -v` |
| тест-фреймворк | JUnit 5 (`junit-jupiter`) | фіксовано варіантом 5 |

Приклад виклику: `/create-build`.

## Кроки

1. Перевірити наявність `HelloApp.java`; якщо його немає - `ERROR`, запропонувати `/create-project`.
2. Виконати `bash .github/agent-tools/apply.sh build-and-test`.
3. Переглянути `CREATED` / `SKIP` / `CONFLICT`.
4. Запустити `bash ci.sh` і переконатися, що тести проходять (на Windows - `ci.bat`).

## Вихід

```
pom.xml
ci.sh
ci.bat
src/main/java/ua/lpnu/apks/hello/Arithmetic.java
src/test/java/ua/lpnu/apks/hello/ArithmeticTest.java   (містить BasicAddition)
src/test/java/ua/lpnu/apks/hello/GreeterTest.java
src/test/java/ua/lpnu/apks/hello/HelloAppTest.java
```

Під час складання створюється `build/hello.jar` і `build/surefire-reports/`
(каталог `build/` у Git не потрапляє).

## Перевірки

- `bash ci.sh` завершується кодом 0 і друкує `[ci] PASS`;
- існує `build/hello.jar`, а `java -jar build/hello.jar` друкує `Hello, World!`;
- у `build/surefire-reports/TEST-*.xml` є `testcase name="BasicAddition"` без `failure`/`error`;
- `ci.bat` має CRLF-переноси, `ci.sh` - LF і право виконання.

## Типова помилка

**`mvn: command not found` або `release version 17 not supported`** - не встановлено Maven
чи JDK 17+. Агент не намагається встановлювати програми сам: він повідомляє, чого не вистачає,
і зупиняється зі статусом `ERROR`. Інша типова помилка - зламаний тест: тоді `ci.sh` завершується
з кодом 1, а `/check` дає `RESULT: FAIL`.
