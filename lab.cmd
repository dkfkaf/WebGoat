@echo off
setlocal
cd /d "%~dp0"
set "JAVA_HOME=%CD%\.lab\jdk-25.0.5.1+2"
if not exist "%JAVA_HOME%\bin\javac.exe" (
  if not exist .lab mkdir .lab
  curl.exe -fLS "https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5.1%%2B2/OpenJDK25U-jdk_x64_windows_hotspot_25.0.5.1_2.zip" -o .lab\jdk.zip || exit /b 1
  powershell.exe -NoProfile -Command "if ((Get-FileHash .lab/jdk.zip -Algorithm SHA256).Hash -ne '849D380AB0A64D9098E7D3A2DE28BEB73841C3B255C8284F019CCD8748C5EB5B') { throw 'JDK checksum mismatch' }" || exit /b 1
  tar.exe -xf .lab\jdk.zip -C .lab || exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%PATH%"
set "WEBGOAT_HOST=127.0.0.1"
set "WEBWOLF_HOST=127.0.0.1"
set "WEBGOAT_PORT=8080"
set "WEBWOLF_PORT=9090"
echo WebGoat http://127.0.0.1:8080/WebGoat/
echo WebWolf http://127.0.0.1:9090/WebWolf/
call mvnw.cmd -B -ntp -Dmaven.test.skip=true package
if errorlevel 1 exit /b 1
set "APP_JAR="
for /f "delims=" %%J in ('dir /b /o-d "target\webgoat-*.jar"') do if not defined APP_JAR set "APP_JAR=target\%%J"
if not defined APP_JAR exit /b 1
java -Dfile.encoding=UTF-8 ^
  --add-opens java.base/java.lang=ALL-UNNAMED ^
  --add-opens java.base/java.util=ALL-UNNAMED ^
  --add-opens java.base/java.lang.reflect=ALL-UNNAMED ^
  --add-opens java.base/java.text=ALL-UNNAMED ^
  --add-opens java.desktop/java.beans=ALL-UNNAMED ^
  --add-opens java.desktop/java.awt.font=ALL-UNNAMED ^
  --add-opens java.base/sun.nio.ch=ALL-UNNAMED ^
  --add-opens java.base/java.io=ALL-UNNAMED ^
  -jar "%APP_JAR%"
exit /b %errorlevel%
