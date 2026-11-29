# Архітектура AI-агента build-engineer

## 1. Яку проблему вирішує агент

Створення навіть найпростішого кросплатформного проєкту складається з багатьох дрібних кроків:
`.gitignore`, структура каталогів, `pom.xml`, тест, скрипти для двох сімейств ОС, CI. Якщо
просити модель «зроби проєкт», щоразу виходить інший результат, а повторний запуск легко
затирає вже написане. Агент `build-engineer` усуває це трьома способами:

1. **Фіксований процес.** Оркестратор `/init` завжди викликає однакові кроки в однаковому порядку.
2. **Шаблони замість імпровізації.** Вміст файлів лежить у `templates/` кожного skill, а
   копіює його скрипт `apply.sh`, який ніколи не перезаписує відмінні файли.
3. **Незалежна перевірка.** Успіх визначає не модель, а детермінований скрипт `check.sh`.

## 2. Відповідність структури репозиторію ролям

Лабораторна пропонує структуру з CMake-прикладу. Для Java/Maven та формату GitHub Copilot
файли відповідають таким ролям:

| Роль | Файл(и) у репозиторії |
|---|---|
| agent manifest | `.github/agents/build-engineer.agent.md` |
| skills | `.github/skills/{project-scaffold,build-and-test,github-actions}/SKILL.md` |
| шаблони файлів для skills | `.github/skills/<skill>/templates/**` |
| commands (prompt files) | `.github/prompts/{git-init,create-project,create-build,create-actions,check}.prompt.md` |
| orchestrator | `.github/prompts/init.prompt.md` |
| допоміжні скрипти агента | `.github/agent-tools/{apply,git-init,check}.sh` |
| система складання (замість `CMakeLists.txt`) | `pom.xml` |
| CI workflow | `.github/workflows/ci.yml` |
| документація | `README.md`, `docs/architecture.md`, `docs/usage.md` |

## 3. Взаємодія компонентів

```
користувач ──► /init (orchestrator)
                 │
                 ├─ 1. /git-init        ── git-init.sh ─────────────► .gitignore
                 ├─ 2. /create-project  ── skill project-scaffold ──► README, HelloApp, Greeter
                 ├─ 3. /create-build   ── skill build-and-test ────► pom.xml, Arithmetic, тести, ci.sh, ci.bat
                 ├─ 4. /create-actions ── skill github-actions ────► .github/workflows/ci.yml
                 └─ 5. /check          ── check.sh ───────────────► RESULT: PASS | FAIL
```

Усі команди виконуються від імені агента: manifest задає правила й заборони, skill описує
«як», команда - «що саме зараз», а скрипти роблять роботу з файлами детермінованою.

## 4. Дані, що передаються між етапами

| Від кроку | До кроку | Що передається |
|---|---|---|
| `/git-init` | `/create-project` | наявність `.gitignore` з `build/`, стан робочого дерева |
| `/create-project` | `/create-build` | існування `HelloApp.java` (без нього `/create-build` зупиняється) |
| `/create-build` | `/create-actions` | наявність `ci.sh` і `ci.bat`, які викликає workflow |
| `/create-actions` | `/check` | шлях до `ci.yml` для перевірки YAML і матриці ОС |
| кожен крок | оркестратор | рядок статусу: `OK`, `SKIP`, `ERROR`, `CONFLICT` |

## 5. Обробка помилок оркестратором

- Статус `OK` або `SKIP` дозволяє перейти до наступного кроку.
- `ERROR`, `CONFLICT` або `RESULT: FAIL` зупиняють сценарій: оркестратор друкує
  `[init] STOPPED at step <N>` і не виконує решту кроків.
- Конфліктні файли не перезаписуються: користувач бачить різницю й вирішує сам. Заміну одного
  файла дозволяє лише явна згода (`apply.sh <skill> --overwrite <файл>`).
- Команди не видаляють файлів, не роблять `git push --force` і не змінюють налаштувань
  репозиторію (див. «Заборонені дії» в manifest).
- Перевірка `/check` не змінює вихідних файлів; єдиний побічний результат - каталог `build/`,
  який ігнорується Git.

## 6. Ідемпотентність

Повторний `/init` на готовому проєкті дає лише `SKIP`. Це забезпечує порівняння
`cmp` у `apply.sh` і перевірка рядків у `git-init.sh`.

## 7. Обмеження агента

- не встановлює JDK і Maven - лише перевіряє їхню наявність;
- шаблони жорстко прив'язані до варіанта 5 (Java 17, Maven, JUnit 5);
- не виконує `git commit`/`push` та не запускає GitHub Actions - це робить користувач;
- перевірка YAML повноцінна лише за наявності PyYAML (інакше спрощена).
