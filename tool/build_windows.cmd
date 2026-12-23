@echo off
setlocal
pushd "%~dp0.." || exit /b 1
where flutter >nul 2>&1 || (echo Flutter SDK is missing from PATH. & goto failed)
call flutter pub get || goto failed
call flutter build windows --release --no-pub || goto failed
set "release=build\windows\x64\runner\Release"
if not exist "%release%\sanguo.exe" goto failed
powershell.exe -NoProfile -Command "Compress-Archive -Path '%release%\*' -DestinationPath 'build\sanguo-windows-x64.zip' -Force" || goto failed
echo Ready: build\sanguo-windows-x64.zip
popd
exit /b 0
:failed
echo Build failed. Check flutter doctor -v and Visual Studio Desktop development with C++.
popd
exit /b 1
