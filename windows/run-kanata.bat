@echo off
setlocal
rem Otomatik baslamaz, Task Scheduler kurmaz. Cift tikla: bir cmd penceresi acilir,
rem icinde kanata calisir. Pencereyi kapatirsan (ya da Ctrl+C) kanata da durur.

set INSTALL_DIR=%LOCALAPPDATA%\kanata-manual

if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

if not exist "%INSTALL_DIR%\kanata.exe" (
  echo kanata indiriliyor...
  curl -sL -o "%INSTALL_DIR%\kanata.zip" "https://github.com/jtroo/kanata/releases/latest/download/windows-binaries-x64.zip"
  if errorlevel 1 (
    echo Indirme basarisiz. Internet baglantisini kontrol et.
    pause
    exit /b 1
  )
  rem tty surumu: konsol penceresine bagli calisir, pencere kapaninca kanata da kapanir.
  rem winIOv2 = surucu kurulumu gerektirmeyen varsayilan mod.
  tar -xf "%INSTALL_DIR%\kanata.zip" -C "%INSTALL_DIR%" kanata_windows_tty_winIOv2_x64.exe
  move /Y "%INSTALL_DIR%\kanata_windows_tty_winIOv2_x64.exe" "%INSTALL_DIR%\kanata.exe" >nul
  del "%INSTALL_DIR%\kanata.zip"
)

copy /Y "%~dp0..\config.kbd" "%INSTALL_DIR%\config.kbd" >nul

echo.
echo kanata calisiyor. Bu pencereyi kapatirsan kanata da duracak.
echo.
"%INSTALL_DIR%\kanata.exe" --cfg "%INSTALL_DIR%\config.kbd" --nodelay
pause
