# Запуск AI-агента

## Вимоги

- Visual Studio Code з розширеннями GitHub Copilot і GitHub Copilot Chat;
- активний план Copilot (наприклад, Copilot Free або Student) для облікового запису GitHub;
- JDK 17+, Maven 3.9+, Git, Bash, Python 3 (для перевірки YAML).

## Як запустити

1. Клонувати репозиторій і відкрити його в VS Code:

   ```bash
   git clone https://github.com/asidjlmdas/apks_lab1.git
   cd apks_lab1
   git checkout develop
   git checkout -b feature/lab1-java-agent
   ```

2. Відкрити Copilot Chat, увімкнути режим **Agent** і вибрати агента **build-engineer**.
3. Увести команду:

   ```
   /init
   ```

4. Дочекатися рядка `[init] DONE` і `[check] RESULT: PASS`. Окремі кроки можна запускати
   по одному: `/git-init`, `/create-project`, `/create-build`, `/create-actions`, `/check`.

## Очікуваний результат

Після `/init` у робочому каталозі з'являються: `.gitignore`, `.gitattributes`, `README.md`,
`pom.xml`, `ci.sh`, `ci.bat`, `src/main/**`, `src/test/**`, `.github/workflows/ci.yml`.

## Перевірка без Copilot

Ті самі кроки виконують скрипти агента. Їх можна запустити вручну:

```bash
bash .github/agent-tools/git-init.sh
bash .github/agent-tools/apply.sh project-scaffold
bash .github/agent-tools/apply.sh build-and-test
bash .github/agent-tools/apply.sh github-actions
bash .github/agent-tools/check.sh
```

Повторний запуск кожного з цих скриптів дає тільки `SKIP`.

---

# Запуск зібраного проєкту

## Вимоги

JDK 17+ і Maven 3.9+ (`java -version`, `mvn -v`).

## Складання і тести

```bash
bash ci.sh      # Linux / macOS
ci.bat          # Windows (cmd або PowerShell)
```

Скрипт виконує `mvn clean verify`, перевіряє, що створено `build/hello.jar`, запускає його й
порівнює вивід із `Hello, World!`. Усе створене лежить у каталозі `build/` (він у `.gitignore`).

## Запуск застосунку

```bash
java -jar build/hello.jar            # Hello, World!
java -jar build/hello.jar Lviv       # Hello, Lviv!
```

## Лише тести

```bash
mvn -B -ntp test
```

Звіти surefire: `build/surefire-reports/`. Обов'язковий тест із завдання - `BasicAddition`
у `ArithmeticTest`.

## GitHub Actions

Workflow `.github/workflows/ci.yml` запускається при push у `develop`, `master`, `main`,
`feature/**` та при pull request у `develop`, `master`, `main`. Одна job із матрицею
`ubuntu-latest`, `windows-latest`, `macos-latest` виконує `ci.sh` або `ci.bat` і зберігає
`hello.jar` та звіти тестів як артефакти запуску.

## Перевірка проєкту

```bash
bash .github/agent-tools/check.sh
```

Очікуваний результат: `[check] RESULT: PASS`.
