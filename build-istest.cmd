@echo off
REM Builds ISTest.dll against tools\bin\mono\InfinityScript.dll with the same compiler and
REM references as build-mono.cmd (TeknoMW3's bundled Mono needs this profile).
REM Usage: build-istest.cmd [serverdir]
setlocal enableextensions enabledelayedexpansion
set "HERE=%~dp0"
set "SERVERDIR=%~1"
if "%SERVERDIR%"=="" set SERVERDIR=C:\Games\Call of Duty - Modern Warfare 3
set "CSC=%HERE%tools\roslyn311\net472\csc.exe"
set "MONOREF=%SERVERDIR%\mono-2.10.9\lib\mono\4.0"
set "MONOLIB=%SERVERDIR%\mono-2.10.9\lib"
set "OUTDIR=%HERE%tools\bin\mono"
if not exist "%MONOREF%\mscorlib.dll" ( echo [!] %MONOREF%\mscorlib.dll not found & exit /b 1 )
if not exist "%OUTDIR%\InfinityScript.dll" ( echo [!] build InfinityScript.dll first: build-mono.cmd & exit /b 1 )
set SRCS=
for %%f in ("%HERE%ISTest\*.cs") do set SRCS=!SRCS! "%%~ff"
for %%f in ("%HERE%ISTest\Properties\*.cs") do set SRCS=!SRCS! "%%~ff"
"%CSC%" -nologo -noconfig -target:library -platform:anycpu -langversion:7.3 -out:"%OUTDIR%\ISTest.dll" -r:"%MONOREF%\mscorlib.dll" -r:"%MONOLIB%\System.dll" -r:"%MONOLIB%\System.Core.dll" -r:"%MONOLIB%\System.Xml.dll" -r:"%OUTDIR%\InfinityScript.dll" !SRCS!
if errorlevel 1 exit /b 1
echo [OK] %OUTDIR%\ISTest.dll
