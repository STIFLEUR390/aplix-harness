#!/usr/bin/env bash
set -euo pipefail
export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
cd rustcore && cargo fmt && cd ..
blood lint --fix --dry-run
