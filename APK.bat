@echo off
cd /d "%~dp0"
call flutter build apk --release
if errorlevel 1 goto fail
explorer "build\app\outputs\flutter-apk"
exit /b 0
:fail
echo Build failed. Save the first error above.
pause
exit /b 1
