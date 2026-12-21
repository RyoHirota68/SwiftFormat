#!/bin/bash
# Runs the probe package's XCTest tests in one process in several modes, with standard output and standard error apart.
# Usage: probe.sh <out dir> (from the probe package)
set -u
out="$1"; mkdir -p "$out"
swift build --build-tests 2>&1 | tail -1
bin=""
for c in .build/debug/ProbePackageTests.xctest .build/debug/ProbeTests.xctest; do [ -e "$c" ] && bin="$c" && break; done
echo "bundle: $bin"
for m in none fail spoof crash hang exit0 exit1; do
  PROBE=$m timeout 20 swift test --skip-build --disable-swift-testing >"$out/st-$m.out" 2>"$out/st-$m.err"; echo "swift test $m: exit $?" >>"$out/summary.txt"
  if [ "$(uname)" = Linux ]; then PROBE=$m timeout 20 "$bin" >"$out/bin-$m.out" 2>"$out/bin-$m.err"; else PROBE=$m timeout 20 xcrun xctest "$bin" >"$out/bin-$m.out" 2>"$out/bin-$m.err"; fi
  echo "binary $m: exit $?" >>"$out/summary.txt"
  rm -rf "$out/par-$m"; mkdir -p "$out/par-$m"
  PROBE=$m timeout 60 swift test --skip-build --disable-swift-testing --parallel --xunit-output "$out/par-$m/t.xml" >"$out/par-$m/log.txt" 2>&1; echo "parallel $m: exit $?, $(grep -o 'testsuite [^>]*' "$out/par-$m/t.xml" 2>/dev/null)" >>"$out/summary.txt"
done
cat "$out/summary.txt"
for f in "$out"/st-*.out "$out"/st-*.err "$out"/bin-*.out "$out"/bin-*.err; do echo "== $f"; cat "$f"; done
