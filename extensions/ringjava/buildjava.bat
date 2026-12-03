@echo off
rem Build the Java bridge: bin\ringjava.jar
if "%JAVA_HOME%"=="" set JAVA_HOME=C:\PL\Java\jdk-25.0.5.1
set OUT=%~dp0..\..\bin
set CLS=%~dp0..\..\build\classes
if exist "%CLS%" rmdir /s /q "%CLS%"
mkdir "%CLS%"
dir /s /b "%~dp0java\*.java" > "%CLS%\..\sources.txt"
echo %~dp0..\..\tools\javatools\GenRing.java >> "%CLS%\..\sources.txt"
"%JAVA_HOME%\bin\javac" --release 17 -encoding UTF-8 -Xlint:-options -d "%CLS%" @"%CLS%\..\sources.txt"
if errorlevel 1 exit /b 1
"%JAVA_HOME%\bin\jar" --create --file "%OUT%\ringjava.jar" -C "%CLS%" .
