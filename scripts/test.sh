#!/bin/bash
# Builds the app's sources (without its main.swift) with scripts/tests and runs the checks.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p build
sources=()
for file in Sources/*.swift; do
  [ "$file" = Sources/main.swift ] || sources+=("$file")
done
swiftc -o build/px0-desktop-tests "${sources[@]}" scripts/tests/main.swift
build/px0-desktop-tests
