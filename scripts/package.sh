#!/usr/bin/env bash
set -euo pipefail
OUT="dist"
rm -rf "$OUT"
mkdir -p "$OUT/lib"
cp rustcore/target/release/librustcore.a "$OUT/lib/"
echo "Packaged into $OUT/"
