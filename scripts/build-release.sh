#!/usr/bin/env bash
set -euo pipefail
export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
cd rustcore && cargo build --release && cd ..
rm -f rustcore/target/release/librustcore.so
blood build --release
