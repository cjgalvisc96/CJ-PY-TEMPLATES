#!/usr/bin/env bash
# Born-green check: generate an app per framework and run its own quality gate.
#
#   task test                      every framework
#   task test FRAMEWORK=litestar   just one
#   task test DB=mongo             on MongoDB, which must be reachable on localhost:27017
#   task test PYTHON_VERSION=3.14  on another Python version
#   task test OBSERVABILITY=simple     with the simple observability setup
#   task test OBSERVABILITY_ENGINE=grafana   with the Grafana stack instead of Datadog
#   task test DB_MIGRATION=atlas       with Atlas migrations instead of Alembic
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
read -r -a frameworks <<<"${FRAMEWORK:-fastapi litestar}"

workdir="$(mktemp -d "${TMPDIR:-/tmp}/template-test.XXXXXX")"
trap 'rm -rf "$workdir"' EXIT

for framework in "${frameworks[@]}"; do
  # A long name on purpose: it is part of many lines, which must still fit.
  app="demo-long-service-name-$framework"
  echo "================ $framework ================"
  APP="$app" FRAMEWORK="$framework" OUTPUT="$workdir" TEMPLATE=local \
    "$TEMPLATE_DIR/scripts/create-app.sh"
  # The generator's variables (OWNER, DB_NAME...) are also settings of the generated
  # app, so they must not leak into its test run.
  (cd "$workdir/$app" &&
    env -u APP -u FRAMEWORK -u PYTHON_VERSION -u GIT_REPO -u DB -u DB_NAME -u DB_MIGRATION \
      -u AUTH -u AUTH_ENGINE -u AUTHORIZATION -u AUTHORIZATION_ENGINE -u CONTAINER \
      -u OWNER -u OBSERVABILITY -u OBSERVABILITY_ENGINE -u OUTPUT -u DEST -u DESCRIPTION -u SETUP -u TEMPLATE task check:all)
done
echo "All generated projects pass their quality gate: ${frameworks[*]}"
