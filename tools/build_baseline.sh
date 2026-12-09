#!/bin/sh
# Build the M5b comparison baseline (the approved static-move ROM at e2c61bd37)
# into build/baseline so the baseline comparisons in tests/emulator/test_m5b.py
# need no hand-prepared directory. Usage: tools/build_baseline.sh [directory]
# The tests read JF_BASELINE_DIR (default build/baseline).
set -e
rev=e2c61bd37
dir=${1:-build/baseline}
if [ -f "$dir/johtofrontier.gbc" ] && [ -f "$dir/.rev" ] && [ "$(cat "$dir/.rev")" = "$rev" ]; then
	exit 0
fi
rm -rf "$dir"
mkdir -p "$dir"
git archive "$rev" | tar -x -C "$dir"
make -C "$dir" -j"$(nproc)" johtofrontier.gbc
echo "$rev" > "$dir/.rev"
