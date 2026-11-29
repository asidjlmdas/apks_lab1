@echo off
rem Local and CI build for Windows: builds, tests and runs hello.jar.
rem Extra Maven arguments can be passed via the MVN_ARGS variable.
setlocal
cd /d "%~dp0"

echo [ci] OS: Windows
java -version 2>&1 | findstr /i "version"
call mvn -B -ntp %MVN_ARGS% clean verify
if errorlevel 1 (
  echo [ci] FAIL: mvn verify failed
  exit /b 1
)

if not exist build\hello.jar (
  echo [ci] FAIL: build\hello.jar was not created
  exit /b 1
)

set "OUT="
for /f "delims=" %%i in ('java -jar build\hello.jar') do set "OUT=%%i"
echo [ci] hello.jar: %OUT%
if not "%OUT%"=="Hello, World!" (
  echo [ci] FAIL: expected "Hello, World!"
  exit /b 1
)

echo [ci] PASS: hello.jar works

if defined GITHUB_STEP_SUMMARY (
  echo ### Build result: Windows>>"%GITHUB_STEP_SUMMARY%"
  echo.>>"%GITHUB_STEP_SUMMARY%"
  echo ^| Check ^| Result ^|>>"%GITHUB_STEP_SUMMARY%"
  echo ^|---^|---^|>>"%GITHUB_STEP_SUMMARY%"
  echo ^| Build with mvn verify ^| OK ^|>>"%GITHUB_STEP_SUMMARY%"
  echo ^| hello.jar output ^| %OUT% ^|>>"%GITHUB_STEP_SUMMARY%"
)
endlocal
exit /b 0
