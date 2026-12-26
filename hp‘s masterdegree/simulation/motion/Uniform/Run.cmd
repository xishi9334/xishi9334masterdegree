@echo off
setlocal
cd /d "%~dp0"
set "PY=C:\Program Files\Simcenter\2404\Amesim\sys\python\win64\python.exe"
if not exist "%PY%" set "PY=python"
set "CASE=1213"
set "STEP=200"
set /p "CASE=Case ID [1213]: "
set /p "STEP=Maximum step in microseconds [200]: "
"%PY%" -I -B -X utf8 -c "import os,sys,runpy;sys.argv=['Solve.py',os.getenv('CASE'),os.getenv('STEP')];runpy.run_path('Solve.py',run_name='__main__')"
if errorlevel 1 echo Check the case, step, solver log and Python environment.
pause
