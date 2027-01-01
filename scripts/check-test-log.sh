#!/bin/bash
# Fails unless the `swift test` log at $1 shows every test target ran: swift test exits 0 when it finds no tests.
# Each target's run ends with "Test run with N tests"; ParserTests is in GherkinTests, ScenarioVerdictTests in
# GherkinTestingTests, FeatureSpecs in GherkinSpecs.
set -euo pipefail
log="$1"
ran=$(grep -oE 'Test run with [0-9]+ tests?' "$log" | awk '{sum += $4} END {print sum + 0}' || true)
echo "Swift Testing tests run: ${ran:-0}"
if [ "${ran:-0}" -eq 0 ]; then
  echo "::error::No tests ran."
  exit 1
fi
for suite in ParserTests ScenarioVerdictTests FeatureSpecs; do
  if ! grep -qE "Suite $suite (passed|failed)" "$log"; then
    echo "::error::$suite didn't run."
    exit 1
  fi
done
