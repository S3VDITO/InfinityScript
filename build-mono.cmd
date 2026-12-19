@echo off
REM ============================================================
REM Builds InfinityScript.dll compatible with TeknoMW3 bundled
REM Mono runtimes (mono-2.10.9 = 4.0 profile, mono-5.0.1.1 = 4.5).
REM
REM Modern Roslyn + reference assemblies 4.5+ produce two
REM incompatibilities with the bundled Mono:
REM  1. ExtensionAttribute resolves from mscorlib, but Mono
REM     2.10.9 (4.0 profile) only has it in System.Core.
REM  2. Roslyn lowers empty params calls to Array.Empty<T>
REM     (.NET 4.6+ only) -> MissingMethodException at runtime.
REM
REM Fix: compile against the RUNTIME OWN framework assemblies
REM (mono-2.10.9 that ships with the server).
REM
REM Usage: build-mono.cmd [server-folder]
REM Requires tools\roslyn311\net472\csc.exe
REM (Microsoft.Net.Compilers.Toolset 3.11.0 nupkg extracted).
REM Output: tools\bin\mono\InfinityScript.dll
REM ============================================================
setlocal
set SERVERDIR=%~1
if "%SERVERDIR%"=="" set SERVERDIR=C:\Games\Call of Duty - Modern Warfare 3

set HERE=%~dp0
set CSC=%HERE%tools\roslyn311\net472\csc.exe
if not exist "%CSC%" (
    echo [!] %CSC% not found
    echo     Extract Microsoft.Net.Compilers.Toolset 3.11.0 nupkg
    echo     tasks\net472 into tools\roslyn311
    exit /b 1
)

set MONOREF=%SERVERDIR%\mono-2.10.9\lib\mono\4.0
set MONOLIB=%SERVERDIR%\mono-2.10.9\lib
if not exist "%MONOREF%\mscorlib.dll" (
    echo [!] %MONOREF%\mscorlib.dll not found
    exit /b 1
)

set OUTDIR=%HERE%tools\bin\mono
if not exist "%OUTDIR%" mkdir "%OUTDIR%"

setlocal enabledelayedexpansion
set PROJ=%HERE%InfinityScript
set SRCS="%PROJ%\Properties\AssemblyInfo.cs" "%PROJ%\Scripts\GameLogger.cs"
for %%d in (Base "Base\Logging" Classes ScriptProcessor) do (
    for %%f in ("%PROJ%\%%~d\*.cs") do set "SRCS=!SRCS! "%%~ff""
)
"%CSC%" -nologo -noconfig -target:library -platform:anycpu -unsafe -langversion:7.3 -out:"%OUTDIR%\InfinityScript.dll" -r:"%MONOREF%\mscorlib.dll" -r:"%MONOLIB%\System.dll" -r:"%MONOLIB%\System.Core.dll" -r:"%MONOLIB%\System.Xml.dll" !SRCS!
if errorlevel 1 (
    echo [!] compile failed
    exit /b 1
)
echo [OK] %OUTDIR%\InfinityScript.dll
echo      Copy it into the server folder as InfinityScript.dll.
endlocal
