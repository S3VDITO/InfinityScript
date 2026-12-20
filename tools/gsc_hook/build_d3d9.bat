@echo off

call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars32.bat" >nul 2>&1

cd /d "%~dp0"

cl /nologo /LD /O2 /DWIN32_LEAN_AND_MEAN d3d9.c addtestclient.c memdiag.c crashcatch.c botcmd.c conlog.c stockdump.c farlog.c fixupfix.c caselog.c canonlog.c stackdump.c exitlog.c /link kernel32.lib /DEF:d3d9.def /OUT:d3d9.dll

