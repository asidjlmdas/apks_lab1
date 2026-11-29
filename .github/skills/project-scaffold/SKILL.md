---
name: project-scaffold
description: Створює початковий Java-проєкт Hello World, README, .gitattributes і структуру каталогів. Застосовуй, коли в репозиторії ще немає вихідного коду застосунку.
---

# project-scaffold

## Призначення

Створює мінімальний застосунок Hello World (клас `HelloApp` з main і клас `Greeter` з логікою
привітання), `README.md` із даними студента та інструкцією запуску, `.gitattributes` із
правилами переносу рядків. Skill не торкається системи складання й тестів - це робить
`build-and-test`.

## Коли застосовувати

- у репозиторії немає `src/main/java/ua/lpnu/apks/hello/HelloApp.java`;
- користувач запускає `/create-project` або `/init`.

## Вхід

| Параметр | Значення в цій лабораторній | Звідки |
|---|---|---|
| мова | Java 17 | фіксовано варіантом 5 |
| назва проєкту | `hello` (`ua.lpnu.apks:hello`) | фіксовано шаблонами |
| репозиторій | поточний каталог, ініціалізований Git | перевіряє `/git-init` |

Приклад виклику: `/create-project`.

## Кроки

1. Переконатися, що виконано `/git-init` (існує `.gitignore` із `build/`).
2. Виконати `bash .github/agent-tools/apply.sh project-scaffold`.
3. Переглянути вивід: кожен файл має статус `CREATED`, `SKIP` або `CONFLICT`.
4. Якщо є `CONFLICT` - не перезаписувати. Показати користувачу `diff` між файлом і шаблоном
   і запитати, чи замінити його. Лише після явного «так» виконати
   `bash .github/agent-tools/apply.sh project-scaffold --overwrite <файл>`; після «ні» -
   зупинитися зі статусом `ERROR`.

## Вихід

Файли (відносно кореня репозиторію):

```
.gitattributes
README.md
src/main/java/ua/lpnu/apks/hello/Greeter.java
src/main/java/ua/lpnu/apks/hello/HelloApp.java
```

## Перевірки

- існує `src/main/java/ua/lpnu/apks/hello/HelloApp.java` і в ньому є `public static void main`;
- у `README.md` є команда запуску `java -jar build/hello.jar`;
- повторний запуск дає тільки `SKIP`.

## Типова помилка

**`CONFLICT README.md`** - у новому репозиторії вже є README-заглушка (її створює GitHub або
`git init`) або користувач змінив README. Агент не перезаписує файл, а показує різницю й
питає, чи замінити його (історія Git збереже стару версію). Skill ніколи не використовує
`cp -f` без згоди користувача й не видаляє існуючі файли.
