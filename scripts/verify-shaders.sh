#!/usr/bin/env bash
# Rebuild the shaders from source into a temp dir and require them to be
# byte-identical to the committed bundles and to shaders/SHA256SUMS.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
scripts/compile-shaders.sh "$tmp"
for f in shaders/*.frag; do
  cmp "$f.qsb" "$tmp/$(basename "$f").qsb" || { echo "MISMATCH: $f.qsb was not built from $f" >&2; exit 1; }
  grep -q " $f.qsb\$" shaders/SHA256SUMS || { echo "MISSING from SHA256SUMS: $f.qsb" >&2; exit 1; }
done
for b in shaders/*.qsb; do
  [ -f "${b%.qsb}" ] || { echo "ORPHAN bundle without source: $b" >&2; exit 1; }
done
sha256sum --check --strict shaders/SHA256SUMS
echo "OK: committed shader bundles match their sources"
