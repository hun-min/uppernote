@echo off
chcp 65001 >nul

echo Flutter Install Script
echo.

echo 1. Downloading Flutter SDK...
powershell -Command "Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip' -OutFile '%TEMP%\flutter.zip'"

echo 2. Extracting...
powershell -Command "Expand-Archive -Path '%TEMP%\flutter.zip' -DestinationPath 'C:\' -Force"

echo 3. Setting PATH...
setx PATH "%PATH%;C:\flutter\bin"

echo.
echo Done! Open new command prompt and run: flutter doctor
pause
