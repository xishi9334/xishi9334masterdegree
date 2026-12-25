@echo off
setlocal
cd /d "%~dp0"
set "PY=C:\Program Files\Simcenter\2404\Amesim\sys\python\win64\python.exe"
if not exist "%PY%" set "PY=python"
"%PY%" -I -B -X utf8 Recheck.py 1111 100 ITERATIVE
if errorlevel 1 echo Check the log and Python environment.
pause

