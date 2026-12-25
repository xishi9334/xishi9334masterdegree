@echo off
setlocal
chcp 65001 >nul
set "PY=D:\ai\coedx\masterdegree\tools\vlmotion_mcp\.venv\Scripts\python.exe"
if not exist "%PY%" goto missing
"%PY%" -X utf8 "%~dp0locate.py"
if errorlevel 1 pause
exit /b
:missing
echo Motion MCP Python not found. Use START.html for offline lookup.
pause
