@echo off
call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars32.bat" >nul 2>&1
cd /d "%~dp0"
cl /nologo /LD /O2 /DWIN32_LEAN_AND_MEAN d3d9.c /link kernel32.lib /DEF:d3d9.def /OUT:d3d9.dll
