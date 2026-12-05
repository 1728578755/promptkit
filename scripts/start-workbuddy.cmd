@echo off
rem Auto-launch helper for WorkBuddy (used by deploy.ps1 / patch-asar.py).
rem
rem 5.12.3+ defaults to the in-daemon Harness: no CLI prewarm pool, no local
rem trace files (doctor would stay UNPROVEN). These two variables are read at
rem daemon startup (app.asar/main/server.js) and select the CLI-worker path,
rem which does write ~/.workbuddy/traces/<pid>/trace_*.jsonl.
rem
rem Scope: only the WorkBuddy process launched here; nothing is written to the
rem user's environment or registry.
rem
rem Why an args file: explorer.exe (used to drop back to the desktop user)
rem does not forward extra command-line arguments to a .cmd reliably, so the
rem caller writes the exe path to %PUBLIC%\wb-launch.args first.
setlocal
set "WORKBUDDY_ENABLE_LOCAL_HARNESS_SESSION_TRANSPORT=0"
set "WORKBUDDY_CLI_PREWARM_POOL_SIZE=1"
if not "%~1"=="" (
  set "WBEXE=%~1"
) else (
  if not exist "%PUBLIC%\wb-launch.args" (
    echo usage: start-workbuddy.cmd ^<WorkBuddy-app.exe^> 1>&2
    exit /b 2
  )
  for /f "usebackq delims=" %%I in ("%PUBLIC%\wb-launch.args") do set "WBEXE=%%I"
)
if not exist "%WBEXE%" (
  echo start-workbuddy: exe not found: %WBEXE% 1>&2
  exit /b 3
)
start "" "%WBEXE%"
