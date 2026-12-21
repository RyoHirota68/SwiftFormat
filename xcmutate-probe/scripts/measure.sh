#!/bin/bash
# Times swift test on SwiftFormat in the ways that issue 120 compares. Usage: measure.sh <out dir> <workers...>
set -u
out="$1"; shift
mkdir -p "$out"
SUBSET='^SwiftFormatTests\.(TokenizerTests|IndentTests|WrapArgumentsTests)/'
t() { local name="$1"; shift; local s; s=$(date +%s); "$@" >"$out/$name.log" 2>&1; local rc=$?; echo "$name: exit $rc, $(( $(date +%s) - s )) s; $(grep -cE "Test Case '.*' (passed|failed)" "$out/$name.log") XCTest end lines; $(grep -oE 'Executed [0-9]+ tests, with [0-9]+ failures' "$out/$name.log" | tail -1); $(grep -cE '^\[[0-9]+/[0-9]+\] Testing' "$out/$name.log") [n/m] lines" | tee -a "$out/summary.txt"; }
swift test list --skip-build 2>/dev/null >"$out/list.txt"; echo "tests listed: $(wc -l <"$out/list.txt"), in the subset: $(grep -cE "${SUBSET#^}" "$out/list.txt")" | tee -a "$out/summary.txt"
t full-one-process swift test --skip-build --disable-swift-testing
t subset-one-process swift test --skip-build --disable-swift-testing --filter "$SUBSET"
for w in "$@"; do
  rm -rf "$out/x$w"; mkdir -p "$out/x$w"
  t "subset-parallel-$w" swift test --skip-build --disable-swift-testing --parallel --num-workers "$w" --filter "$SUBSET" --xunit-output "$out/x$w/t.xml"
done
# one process per suite of the subset, one after the other
s=$(date +%s)
for suite in TokenizerTests IndentTests WrapArgumentsTests; do swift test --skip-build --disable-swift-testing --filter "^SwiftFormatTests\.$suite/" >"$out/suite-$suite.log" 2>&1; echo "suite $suite: exit $?, $(grep -oE 'Executed [0-9]+ tests, with [0-9]+ failures' "$out/suite-$suite.log" | tail -1)" | tee -a "$out/summary.txt"; done
echo "subset-per-suite: $(( $(date +%s) - s )) s" | tee -a "$out/summary.txt"
