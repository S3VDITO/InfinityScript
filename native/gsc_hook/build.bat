@echo off
rem Build TeknoGSC's d3d9.dll: the loader (C) + the in-process GSC compiler (xensik gsc-tool, C++).
rem Requirements: Visual Studio 2022 or 2026 with the "Desktop development with C++" workload (x86 tools).
rem First run only: builds third_party\gsc-tool with premake5 (downloaded automatically) into static libs.
setlocal
cd /d "%~dp0.."
set "XSK=%CD%\third_party\gsc-tool"
set "LIBDIR=%XSK%\build\bin\x86\release"

where premake5 >nul 2>&1
if errorlevel 1 (
    if not exist "%XSK%\premake5.exe" (
        echo downloading premake5...
        powershell -NoProfile -Command "Invoke-WebRequest -UseBasicParsing -OutFile '%XSK%\premake5.zip' 'https://github.com/premake/premake-core/releases/download/v5.0.0/premake-5.0.0-windows.zip'"
        powershell -NoProfile -Command "Expand-Archive -Force -DestinationPath '%XSK%' '%XSK%\premake5.zip'"
        del "%XSK%\premake5.zip"
    )
    set "PREMAKE=%XSK%\premake5.exe"
) else (
    set "PREMAKE=premake5"
)

if not exist "%LIBDIR%\xsk-gsc.lib" (
    echo building third_party\gsc-tool ...
    pushd "%XSK%"
    "%PREMAKE%" vs2026 || (echo premake failed & exit /b 1)
    popd
)

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (echo vswhere.exe not found: install Visual Studio with C++ tools & exit /b 1)
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSPATH=%%i"
if not defined VSPATH (echo no Visual Studio with x86 C++ tools found & exit /b 1)
call "%VSPATH%\VC\Auxiliary\Build\vcvars32.bat" >nul 2>&1

echo building xsk libs ...
msbuild "%XSK%\build\xsk.slnx" -p:Configuration=release -p:Platform=Win32 -m -v:minimal -nologo || (echo msbuild failed & exit /b 1)

cd loader
cl /nologo /c /EHsc /std:c++20 /MT /O2 /DNDEBUG /D_CRT_SECURE_NO_WARNINGS /I"%XSK%\include" hotload.cpp /Fo:hotload.obj || exit /b 1
cl /nologo /c /O2 /DWIN32_LEAN_AND_MEAN d3d9.c addtestclient.c memdiag.c crashcatch.c botcmd.c conlog.c stockdump.c farlog.c fixupfix.c caselog.c canonlog.c stackdump.c exitlog.c entryhook.c objdump.c || exit /b 1
link /nologo /DLL /DEF:d3d9.def /OUT:..\dist\d3d9.dll d3d9.obj addtestclient.obj memdiag.obj crashcatch.obj botcmd.obj conlog.obj stockdump.obj farlog.obj fixupfix.obj caselog.obj canonlog.obj stackdump.obj exitlog.obj entryhook.obj objdump.obj hotload.obj "%LIBDIR%\xsk-gsc.lib" "%LIBDIR%\xsk-utils.lib" "%LIBDIR%\zlib.lib" kernel32.lib user32.lib advapi32.lib || exit /b 1
del *.obj 2>nul
del ..\dist\d3d9.lib ..\dist\d3d9.exp 2>nul
echo done: dist\d3d9.dll
