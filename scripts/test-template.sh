#!/usr/bin/env bash
# Born-green check: generate an app per framework and run its own quality gate.
#
#   scripts/test-template.sh [framework ...]     (default: every framework)
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
frameworks=("$@")
[ ${#frameworks[@]} -gt 0 ] || frameworks=(fastapi flask falcon litestar)

workdir="$(mktemp -d "${TMPDIR:-/tmp}/template-test.XXXXXX")"
trap 'rm -rf "$workdir"' EXIT

for framework in "${frameworks[@]}"; do
  echo "================ $framework ================"
  "$TEMPLATE_DIR/scripts/create-app.sh" --app "demo-$framework" --framework "$framework" \
    --output "$workdir"
  (cd "$workdir/demo-$framework" && task check:all)
done
echo "All generated projects pass their quality gate: ${frameworks[*]}"
