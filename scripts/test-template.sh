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
#   task test DB=postgres,clickhouse   with several databases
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
  (cd "$workdir/$app"
    unset APP FRAMEWORK PYTHON_VERSION GIT_REPO DB DB_NAME DB_MIGRATION AUTH AUTH_ENGINE AUTHORIZATION AUTHORIZATION_ENGINE CONTAINER OWNER OBSERVABILITY OBSERVABILITY_ENGINE INFRA INFRA_ENGINE GITOPS GITOPS_ENGINE OUTPUT DEST DESCRIPTION SETUP TEMPLATE
    task check:all)
done
echo "All generated projects pass their quality gate: ${frameworks[*]}"
