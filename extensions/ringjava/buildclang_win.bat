@echo off
rem Windows build using clang (no Visual Studio command prompt needed)
rem Needs: clang, a JDK (JAVA_HOME) for jni.h and javac/jar, and the Ring source tree (RING_HOME, default B:\ring)
if "%JAVA_HOME%"=="" set JAVA_HOME=C:\PL\Java\jdk-25.0.5.1
if "%RING_HOME%"=="" set RING_HOME=B:\ring
set OUT=%~dp0..\..\bin
if not exist "%OUT%" mkdir "%OUT%"
clang --target=x86_64-pc-windows-msvc -shared -O2 -D_CRT_SECURE_NO_WARNINGS -I"%RING_HOME%\language\include" -I"%JAVA_HOME%\include" -I"%JAVA_HOME%\include\win32" "%~dp0ring_java.c" "%RING_HOME%\lib\ring.lib" -o "%OUT%\ring_java.dll"
if errorlevel 1 exit /b 1
call "%~dp0buildjava.bat"
