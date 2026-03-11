#!/usr/bin/env bash
set -euo pipefail
lake build
lake env lean tests/Regression.lean
bash tests/cli.sh
lake env lean --run tests/Exhaustive.lean
audit=$(lake env lean tests/Audit.lean)
echo "$audit"
if [[ "$audit" == *sorryAx* ]]; then
  echo 'An audited proof contains a placeholder' >&2
  exit 1
fi
