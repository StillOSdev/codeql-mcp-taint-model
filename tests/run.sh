#!/usr/bin/env bash
# Runs all three queries against both fixtures and asserts the counts.
#
# THE ZERO-RESULTS HALF IS THE POINT. tests/vulnerable must produce exactly one
# finding per query; tests/safe must produce none. A query that matched
# everything would pass the first half alone, so neither half is a test by
# itself. Measured value of this: the path-traversal query reported the
# containment-checked handler in tests/safe until a path.basename barrier was
# added, and nothing else on this repo would have caught that.
#
#   CODEQL=/path/to/codeql tests/run.sh
set -euo pipefail

CODEQL="${CODEQL:-codeql}"
HERE="$(cd "$(dirname "$0")" && pwd)"
PACK="$HERE/../javascript"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

for fixture in vulnerable safe; do
  echo "--- building database: $fixture"
  "$CODEQL" database create "$WORK/db-$fixture" \
    --language=javascript --source-root="$HERE/$fixture" --overwrite > /dev/null
done

fail=0
check() {  # query, fixture, expected
  local q="$1" fixture="$2" want="$3" csv="$WORK/$1-$2.csv"
  "$CODEQL" database analyze "$WORK/db-$fixture" "$PACK/$q.ql" \
    --format=csv --output="$csv" --rerun --threads=0 > /dev/null
  local got
  got=$(grep -c '^"MCP' "$csv" || true)
  if [ "$got" = "$want" ]; then
    printf 'PASS  %-24s %-10s results=%s\n' "$q" "$fixture" "$got"
  else
    printf 'FAIL  %-24s %-10s results=%s want=%s\n' "$q" "$fixture" "$got" "$want"
    cut -c1-300 "$csv" || true
    fail=1
  fi
}

for q in McpCommandInjectionJs McpPathTraversalJs McpSqlInjectionJs; do
  check "$q" vulnerable 1
  check "$q" safe 0
done

[ "$fail" = 0 ] || { echo; echo "suite FAILED"; exit 1; }
echo
echo "all 6 checks passed"
