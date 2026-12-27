@echo off
setlocal
cd /d "%~dp0"
call flutter pub get || goto failed
call dart tool/check.dart || goto failed
call flutter analyze --no-fatal-infos || goto failed
call flutter test || goto failed
call flutter build apk --release || goto failed
echo APK ready in build\app\outputs\flutter-apk
explorer.exe /select,"%CD%\build\app\outputs\flutter-apk\app-release.apk"
exit /b 0
:failed
echo Build stopped. Review the first error above and run flutter doctor -v.
pause
exit /b 1