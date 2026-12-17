@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not exist "Gallicus.exe" (
  echo Estrai tutto lo ZIP di CP-03 e avvia questo file accanto a Gallicus.exe.
  pause
  exit /b 1
)
echo GALLICUS    CP-03    Prova da 2-3 minuti
echo.
echo Per una prima partita scegli un profilo nuovo. Per riprendere usa lo stesso numero.
for %%N in (1 2 3) do (
  if exist "Profili\Prova-%%N" (echo %%N   gia' usato) else (echo %%N   nuovo)
)
choice /c 123Q /n /m "Profilo 1, 2, 3 oppure Q per uscire > "
set "slot=%errorlevel%"
if "%slot%"=="4" exit /b 0
if %slot% GTR 3 exit /b 1
if %slot% LSS 1 exit /b 1
set "profile=%~dp0Profili\Prova-%slot%"
if not exist "%profile%" mkdir "%profile%"
if not exist "%profile%" goto :unwritable
set "APPDATA=%profile%"
set "LOCALAPPDATA=%profile%"
set "XDG_DATA_HOME=%profile%"
>>"%profile%\sessioni.txt" echo Avvio %date% %time%
if errorlevel 1 goto :unwritable
start "" /wait "%~dp0Gallicus.exe"
set "result=%errorlevel%"
>>"%profile%\sessioni.txt" echo Uscita %date% %time% - codice %result%
if "%result%"=="0" exit /b 0
echo Il gioco si e' chiuso con codice %result%.
pause
exit /b %result%

:unwritable
echo Estrai la cartella in una posizione scrivibile prima della prova.
pause
exit /b 1
