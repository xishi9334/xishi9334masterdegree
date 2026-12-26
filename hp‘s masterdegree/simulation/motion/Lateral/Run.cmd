@echo off
setlocal
cd /d "%~dp0"
set "PY=C:\Program Files\Simcenter\2404\Amesim\sys\python\win64\python.exe"
if not exist "%PY%" set "PY=python"
set "CASE=3313"
set "STEP=100"
set /p "CASE=Case ID [3313]: "
set /p "STEP=Maximum step in microseconds [100]: "
"%PY%" -I -B -X utf8 -c "import os,sys,runpy;sys.argv=['Control.py',os.getenv('CASE'),os.getenv('STEP')];runpy.run_path('Control.py',run_name='__main__')"
if errorlevel 1 echo Check the case, step, solver log and Python environment.
pause
