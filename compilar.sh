#!/bin/bash
# Script de compilación del sistema de rutinas (Linux / macOS)
set -e
mkdir -p build
javac -d build src/backend/*.java src/frontend/*.java
echo "Compilación exitosa. Para ejecutar:"
echo "    java -cp build frontend.Main"
