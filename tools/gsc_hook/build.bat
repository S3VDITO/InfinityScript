@echo off
call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars32.bat" >nul 2>&1
cl /nologo /LD /O2 /W3 gsc_hook.c /link kernel32.lib /OUT:gsc_hook.dll
