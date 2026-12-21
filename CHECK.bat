@echo off
cd /d "%~dp0"
call flutter pub get || goto fail
call flutter analyze || goto fail
call flutter test || goto fail
echo All checks passed. Run flutter devices to find your Android device.
pause
exit /b 0
:fail
echo Check failed. Save the first error above.
pause
exit /b 1
