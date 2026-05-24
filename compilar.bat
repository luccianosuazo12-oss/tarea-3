@echo off
REM Script de compilacion del sistema de rutinas (Windows)
if not exist build mkdir build
javac -d build src\backend\*.java src\frontend\*.java
if errorlevel 1 (
    echo Error en la compilacion
    exit /b 1
)
echo Compilacion exitosa. Para ejecutar:
echo     java -cp build frontend.Main
