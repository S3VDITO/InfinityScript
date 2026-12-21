@echo off
rem OUR d3d9.dll: the loader (all C TUs) + the ported bot machinery (addtestclient.c, botcmd.c).
rem NO embedded compiler: hotload.cpp and third_party\xsk-gsc are NOT part of this build.
rem Script pairs must exist in custom_scripts\.cache (built offline with gsc-tool.exe + pack_gsc.py).
setlocal
cd /d "%~dp0"
call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars32.bat" >nul 2>&1
cl /nologo /c /O2 /MT /DNDEBUG /DWIN32_LEAN_AND_MEAN /D_CRT_SECURE_NO_WARNINGS ^
   d3d9.c addtestclient.c botcmd.c memdiag.c crashcatch.c conlog.c stockdump.c ^
   farlog.c fixupfix.c caselog.c canonlog.c stackdump.c exitlog.c entryhook.c objdump.c ^
   || (echo compile failed & exit /b 1)
link /nologo /DLL /DEF:d3d9.def /OUT:d3d9.dll ^
   d3d9.obj addtestclient.obj botcmd.obj memdiag.obj crashcatch.obj conlog.obj stockdump.obj ^
   farlog.obj fixupfix.obj caselog.obj canonlog.obj stackdump.obj exitlog.obj entryhook.obj objdump.obj ^
   kernel32.lib user32.lib advapi32.lib || (echo link failed & exit /b 1)
del *.obj 2>nul
del d3d9.lib d3d9.exp 2>nul
echo done: d3d9.dll (ours, no embedded compiler)
