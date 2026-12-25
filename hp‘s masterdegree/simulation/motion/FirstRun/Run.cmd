@echo off
setlocal
pushd "%~dp0"
set "PY=C:\Program Files\Simcenter\2404\Amesim\sys\python\win64\python.exe"
if not exist "%PY%" set "PY=python.exe"
"%PY%" -I -B "%~dp0Run.py"
set "rc=%errorlevel%"
if not "%rc%"=="0" echo Check solver license, installation and log.
popd
if not "%1"=="--test" pause
exit /b %rc%
