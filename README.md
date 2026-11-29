# apks_lab1 - AI-агент для Java Hello World

Лабораторна робота №1 з дисципліни «Автоматизоване проектування комп'ютерних систем».

| | |
|---|---|
| Студент | Шевчук Дмитро Олегович |
| Група | КІ-408 |
| Номер у списку | 23 |
| Варіант | 5 (Java, Maven, JUnit 5) |
| Перевірив | Чапля О.Ю. |

## Що це

Репозиторій містить AI-агента `build-engineer` (формат GitHub Copilot для VS Code) і проєкт
Hello World на Java, який агент створює командою `/init`.

- гілка `develop` - лише агент та інструкції до нього;
- гілка `feature/lab1-java-agent` - результат запуску `/init`: код, тести, CI, документація.

## Швидкий старт

Потрібні JDK 17+ і Maven 3.9+.

```bash
bash ci.sh          # Linux / macOS
ci.bat              # Windows
java -jar build/hello.jar
```

Очікуваний вивід застосунку: `Hello, World!`

Докладніше: [docs/usage.md](docs/usage.md), [docs/architecture.md](docs/architecture.md).
