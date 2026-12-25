@echo off
setlocal
set BIN=%~dp0..\build
if not exist "%BIN%" mkdir "%BIN%"
set GPP=C:\msys64\ucrt64\bin\g++.exe
set SQLITE_LIB=C:\msys64\ucrt64\lib\libsqlite3.a
if not exist "%GPP%" (
  echo ERROR: MinGW g++ not found at %GPP%
  exit /b 1
)
if not exist "%SQLITE_LIB%" (
  echo ERROR: SQLite static library not found at %SQLITE_LIB%
  exit /b 1
)
echo Building CHARIVA C++ REST backend...
"%GPP%" -std=c++17 -O2 "%~dp0chariva_server.cpp" -o "%BIN%\chariva_server.exe" "%SQLITE_LIB%" -lws2_32
if errorlevel 1 (
  echo ERROR: Backend compilation failed.
  exit /b 1
)
echo Built: %BIN%\chariva_server.exe
endlocal
