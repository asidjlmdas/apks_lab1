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
