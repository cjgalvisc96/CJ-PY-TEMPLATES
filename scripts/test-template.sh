#!/usr/bin/env bash
# Born-green check: generate an app per framework and run its own quality gate.
#
#   task test                      every framework
#   task test FRAMEWORK=flask      just one
#   task test PYTHON_VERSION=3.14  on another Python version
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
read -r -a frameworks <<<"${FRAMEWORK:-fastapi flask falcon litestar}"

workdir="$(mktemp -d "${TMPDIR:-/tmp}/template-test.XXXXXX")"
trap 'rm -rf "$workdir"' EXIT

for framework in "${frameworks[@]}"; do
  echo "================ $framework ================"
  APP="demo-$framework" FRAMEWORK="$framework" OUTPUT="$workdir" TEMPLATE=local \
    "$TEMPLATE_DIR/scripts/create-app.sh"
  (cd "$workdir/demo-$framework" && task check:all)
done
echo "All generated projects pass their quality gate: ${frameworks[*]}"
