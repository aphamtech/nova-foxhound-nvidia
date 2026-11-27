@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem
rem Launches your own copy of the title on foxhound with DLSS Super Resolution (NVIDIA Streamline).
rem It drives the tested launcher (scripts\play-foxhound.ps1): Series X profile, 2560x1440 output,
rem DLSS Quality, all fixes on, and the shaders translated plus the pipelines compiled before the
rem game window opens. Your paths are passed in through the environment (victory.toml gives the rest).
rem
rem   launchDLSS.bat                          DLSS Quality (Super Resolution)
rem   launchDLSS.bat framegen                 DLSS Quality + DLSS Frame Generation (RTX 40 or later)
rem   launchDLSS.bat balanced                 another DLSS mode: dlaa, quality, balanced, performance
rem   launchDLSS.bat framegen performance     both
rem   launchDLSS.bat prepare                  translate the shaders and compile the pipelines, do not start
rem
rem Logs: %LOCALAPPDATA%\victory\logs. Saves: %LOCALAPPDATA%\victory\data.
rem For borderless full screen, start the game and run scripts\fullscreen.ps1 in another window.
rem

set "REPO=%~dp0"
set "GAME_DIR=K:\GAME OFFLINE\Rockstar\GTA VI\game"
set "STREAMLINE_DIR=K:\GAME OFFLINE\Rockstar\GTA VI\streamline-sdk-v2.14.16\bin\x64"
set "GAME_EXE=%GAME_DIR%\game_scarlett_master.exe"
set "MODE=performance"
set "FRAMEGEN=-FrameGen"
set "PREPARE_ONLY="
set "NO_PRECOMPILE="

:args
if "%~1"=="" goto args_done
if /i "%~1"=="framegen" ( set "FRAMEGEN=-FrameGen" & shift & goto args )
if /i "%~1"=="prepare" ( set "PREPARE_ONLY=-PrepareOnly" & shift & goto args )
if /i "%~1"=="--no-precompile" ( set "NO_PRECOMPILE=-NoPrecompile" & shift & goto args )
if /i "%~1"=="-NoPrecompile" ( set "NO_PRECOMPILE=-NoPrecompile" & shift & goto args )
if /i "%~1"=="dlaa" ( set "MODE=dlaa" & shift & goto args )
if /i "%~1"=="quality" ( set "MODE=quality" & shift & goto args )
if /i "%~1"=="balanced" ( set "MODE=balanced" & shift & goto args )
if /i "%~1"=="performance" ( set "MODE=performance" & shift & goto args )
if /i "%~1"=="help" goto usage
if /i "%~1"=="--help" goto usage
if /i "%~1"=="/?" goto usage
echo Unknown option: %~1 1>&2
goto usage

:usage
echo.
echo Usage: launchDLSS.bat [framegen] [prepare] [dlaa^|quality^|balanced^|performance]
echo   no option       DLSS Quality, Series X profile, 2560x1440
echo   framegen        add DLSS Frame Generation (RTX 40 or later, HAGS on)
echo   prepare         only translate shaders and compile pipelines
echo   mode            dlaa, quality (default), balanced, performance
exit /b 2

:args_done

if not exist "%GAME_EXE%" (
    echo No "%GAME_EXE%".
    echo Point GAME_DIR in this script at the folder holding game_scarlett_master.exe.
    goto fail
)
if not exist "%STREAMLINE_DIR%\sl.interposer.dll" (
    echo No "%STREAMLINE_DIR%\sl.interposer.dll".
    echo Point STREAMLINE_DIR in this script at the Streamline SDK's bin\x64 folder.
    goto fail
)
if not exist "%STREAMLINE_DIR%\nvngx_dlss.dll" (
    echo No "%STREAMLINE_DIR%\nvngx_dlss.dll" - DLSS Super Resolution - in the Streamline folder.
    goto fail
)
if not exist "%REPO%target\release\victory.exe" (
    echo No "%REPO%target\release\victory.exe". Build it first:
    echo   cargo build --release --locked -p victory
    goto fail
)
if not exist "%REPO%victory.toml" (
    echo No "%REPO%victory.toml". Copy victory.example.toml to victory.toml and set game_dir.
    goto fail
)

set "VICTORY_GAME_DIR=%GAME_DIR%"
set "VICTORY_STREAMLINE_DIR=%STREAMLINE_DIR%"

echo Game:       %GAME_EXE%
echo Streamline: %STREAMLINE_DIR%
echo DLSS:       %MODE% %FRAMEGEN%
echo.

rem The launcher reads victory.toml from the repository root, clears leftover VICTORY_* switches in this
rem window, sets the tested switch set, translates shaders and warms pipelines, then starts the title.
powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%scripts\play-foxhound.ps1" -Exe "%GAME_EXE%" -SeriesS -Dlss %MODE% %FRAMEGEN% %PREPARE_ONLY% %NO_PRECOMPILE%
set "RC=%errorlevel%"
if not "%RC%"=="0" (
    echo.
    echo The launcher exited with code %RC%. See the log in %LOCALAPPDATA%\victory\logs.
    goto fail
)
exit /b 0

:fail
rem Keep the window open when the script was double-clicked (cmd /c), so the message can be read.
echo %cmdcmdline% | find /i "/c" >nul && pause
exit /b 2
