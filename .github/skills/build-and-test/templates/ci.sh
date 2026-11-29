#!/usr/bin/env bash
# Локальна та CI-збірка для Linux і macOS: збирає, тестує, запускає hello.jar.
# Додаткові аргументи Maven можна передати через змінну MVN_ARGS.
set -euo pipefail
cd "$(dirname "$0")"

echo "[ci] ОС: $(uname -s)"
echo "[ci] $(java -version 2>&1 | head -1)"
echo "[ci] $(mvn -v | head -1)"

# shellcheck disable=SC2086
mvn -B -ntp ${MVN_ARGS:-} clean verify

if [ ! -f build/hello.jar ]; then
  echo "[ci] FAIL: build/hello.jar не створено"
  exit 1
fi

out="$(java -jar build/hello.jar)"
echo "[ci] hello.jar: $out"
if [ "$out" != "Hello, World!" ]; then
  echo "[ci] FAIL: очікувалось «Hello, World!»"
  exit 1
fi

tests=$(cat build/surefire-reports/TEST-*.xml | grep -o '<testcase ' | wc -l | tr -d ' ')
echo "[ci] PASS: тестів виконано $tests, hello.jar працює"

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### Результат збірки: ${RUNNER_OS:-$(uname -s)}"
    echo ""
    echo "| Перевірка | Результат |"
    echo "|---|---|"
    echo "| Складання (mvn verify) | OK |"
    echo "| Юніт-тестів виконано | $tests |"
    echo "| Вивід hello.jar | \`$out\` |"
  } >> "$GITHUB_STEP_SUMMARY"
fi
