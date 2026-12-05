#!/usr/bin/env bash
# Recompile every shaders/*.frag into shaders/*.frag.qsb (Qt 6 RHI).
# Only needed by contributors who edit shader sources; end users never run this.
#
# The committed bundles are built with exactly Qt Shader Tools $QSB_VERSION:
#   qsb --qt6 -o shaders/<name>.frag.qsb shaders/<name>.frag
# Usage: compile-shaders.sh [output-dir]   (default: shaders)
set -euo pipefail
cd "$(dirname "$0")/.."
QSB_VERSION=6.12.0
OUT="${1:-shaders}"
QSB=/usr/lib/qt6/bin/qsb
[ -x "$QSB" ] || QSB="$(command -v qsb || command -v qsb6 || true)"
[ -x "$QSB" ] || { echo "qsb not found (install qt6-shadertools $QSB_VERSION)" >&2; exit 1; }
FOUND="$("$QSB" --version | awk '{print $NF}')"
[ "$FOUND" = "$QSB_VERSION" ] || { echo "qsb $QSB_VERSION required, found $FOUND ($QSB)" >&2; exit 1; }
for f in shaders/*.frag; do
  "$QSB" --qt6 -o "$OUT/$(basename "$f").qsb" "$f"
  echo "compiled $OUT/$(basename "$f").qsb"
done
