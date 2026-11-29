#!/usr/bin/env bash
# /check: детермінована перевірка проєкту. Нічого не змінює у вихідних файлах
# (під час запуску ci.sh з'являється лише каталог build/, який ігнорується Git).
# Використання: bash .github/agent-tools/check.sh [--no-build]
# Код завершення: 0 - PASS, 1 - FAIL.
set -u
NO_BUILD=0; [ "${1:-}" = "--no-build" ] && NO_BUILD=1

fails=0
ok()   { echo "  ok    $1"; }
bad()  { echo "  FAIL  $1"; fails=$((fails + 1)); }
need() { # need <опис> <команда...>
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi
}
has_heading() { grep -qE "^## +$2" "$1"; }

echo "== 1. Агент: manifest =="
M=.github/agents/build-engineer.agent.md
need "manifest існує" test -f "$M"
if [ -f "$M" ]; then
  for h in "Роль" "Область відповідальності" "Правила роботи з файлами" "Заборонені дії" "Критерії завершення"; do
    has_heading "$M" "$h" && ok "manifest: розділ «$h»" || bad "manifest: немає розділу «$h»"
  done
fi

echo "== 2. Агент: skills =="
skills=$(find .github/skills -name SKILL.md 2>/dev/null | wc -l)
[ "$skills" -ge 3 ] && ok "skills: $skills (потрібно >= 3)" || bad "skills: $skills (потрібно >= 3)"
for s in project-scaffold build-and-test github-actions; do
  F=.github/skills/$s/SKILL.md
  if [ ! -f "$F" ]; then bad "skill $s: немає SKILL.md"; continue; fi
  miss=""
  for h in "Призначення" "Вхід" "Вихід" "Перевірки" "Типова помилка"; do
    has_heading "$F" "$h" || miss="$miss «$h»"
  done
  [ -z "$miss" ] && ok "skill $s: усі обов'язкові розділи" || bad "skill $s: немає розділів:$miss"
  need "skill $s: є каталог templates" test -d ".github/skills/$s/templates"
done

echo "== 3. Агент: commands =="
cmds=$(find .github/prompts -name '*.prompt.md' ! -name 'init.prompt.md' 2>/dev/null | wc -l)
[ "$cmds" -ge 5 ] && ok "commands (без init): $cmds (потрібно >= 5)" || bad "commands (без init): $cmds (потрібно >= 5)"
for c in git-init create-project create-build create-actions check init; do
  need "command $c існує" test -f ".github/prompts/$c.prompt.md"
done
if [ -f .github/prompts/init.prompt.md ]; then
  prev=0; order_ok=1
  for c in git-init create-project create-build create-actions check; do
    n=$(grep -n "^[0-9]\+\. \`/$c\`" .github/prompts/init.prompt.md | head -1 | cut -d: -f1)
    if [ -z "$n" ] || [ "$n" -le "$prev" ]; then order_ok=0; fi
    prev=${n:-0}
  done
  [ "$order_ok" -eq 1 ] && ok "init викликає команди в порядку git-init → create-project → create-build → create-actions → check" \
                        || bad "init: неправильний або неповний порядок викликів"
fi

echo "== 4. Проєкт =="
for f in pom.xml ci.sh ci.bat README.md .gitignore \
         src/main/java/ua/lpnu/apks/hello/HelloApp.java \
         src/main/java/ua/lpnu/apks/hello/Greeter.java \
         src/main/java/ua/lpnu/apks/hello/Arithmetic.java \
         src/test/java/ua/lpnu/apks/hello/ArithmeticTest.java; do
  need "файл $f" test -f "$f"
done
grep -q "BasicAddition" src/test/java/ua/lpnu/apks/hello/ArithmeticTest.java 2>/dev/null \
  && ok "тест BasicAddition описано" || bad "тест BasicAddition не знайдено"

echo "== 5. GitHub Actions =="
W=.github/workflows/ci.yml
need "workflow існує" test -f "$W"
if [ -f "$W" ]; then
  for os in ubuntu-latest windows-latest macos-latest; do
    grep -q "$os" "$W" && ok "matrix: $os" || bad "matrix: немає $os"
  done
  if python3 -c "import yaml" >/dev/null 2>&1; then
    python3 - "$W" <<'PY' && ok "YAML валідний, є jobs" || bad "YAML невалідний або без jobs"
import sys, yaml
d = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
sys.exit(0 if isinstance(d, dict) and d.get("jobs") else 1)
PY
  else
    grep -q "^jobs:" "$W" && ok "є розділ jobs (PyYAML недоступний, перевірка спрощена)" || bad "немає розділу jobs"
  fi
  # у кроках run дозволено лише запуск скриптів збірки
  runs=$(grep -E "^\s+run:" "$W" | sed -E 's/^\s+run:\s*//')
  badrun=$(echo "$runs" | grep -vE '^(bash \./ci\.sh|ci\.bat)$' | grep -v '^$' || true)
  [ -z "$badrun" ] && ok "кроки run лише запускають ci.sh / ci.bat" || bad "у workflow є сторонні команди run: $badrun"
fi

echo "== 6. Git: без build-каталогів і секретів =="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  tracked=$(git ls-files | grep -E '^(build|target)/|\.class$|\.log$' || true)
  [ -z "$tracked" ] && ok "build/, target/, *.class, *.log не під контролем Git" || bad "у Git потрапили артефакти: $tracked"
  secrets=$(git ls-files -z | xargs -0 grep -InE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY' -- 2>/dev/null \
            | grep -v '^.github/agent-tools/check.sh' || true)
  [ -z "$secrets" ] && ok "підозрілих секретів не знайдено" || bad "знайдено схожі на секрет рядки: $secrets"
  grep -qxF "build/" .gitignore 2>/dev/null && ok ".gitignore містить build/" || bad ".gitignore не містить build/"
else
  bad "це не Git-репозиторій"
fi

echo "== 7. Складання, тести, запуск =="
if [ "$NO_BUILD" -eq 1 ]; then
  echo "  --    пропущено (--no-build)"
elif [ -f ci.sh ]; then
  if bash ci.sh > /tmp/check-ci.log 2>&1; then ok "ci.sh завершився кодом 0"; else bad "ci.sh завершився з помилкою (див. /tmp/check-ci.log)"; tail -15 /tmp/check-ci.log | sed 's/^/        /'; fi
  need "створено build/hello.jar" test -f build/hello.jar
  out=$(java -jar build/hello.jar 2>/dev/null || true)
  [ "$out" = "Hello, World!" ] && ok "hello.jar друкує «Hello, World!»" || bad "hello.jar надрукував: «$out»"
  rep=$(ls build/surefire-reports/TEST-*.xml 2>/dev/null | head -20)
  if [ -n "$rep" ] && grep -hq 'testcase name="BasicAddition"' $rep && ! grep -hA2 'testcase name="BasicAddition"' $rep | grep -qE '<(failure|error|skipped)'; then
    ok "BasicAddition виконано і пройдено (surefire)"
  else
    bad "у звіті surefire немає успішного BasicAddition"
  fi
else
  bad "немає ci.sh"
fi

echo
if [ "$fails" -eq 0 ]; then echo "[check] RESULT: PASS"; exit 0; else echo "[check] RESULT: FAIL ($fails помилок)"; exit 1; fi
