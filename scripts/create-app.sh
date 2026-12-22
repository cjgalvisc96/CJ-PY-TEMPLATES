#!/usr/bin/env bash
# Scaffold a new application from this template. Driven by environment variables,
# which `task create-app` fills from its Task variables:
#
#   task create-app APP=my-app FRAMEWORK=fastapi|flask|falcon|litestar
#
# Optional: OUTPUT=<parent dir>  DESCRIPTION=<text>  SETUP=false
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FRAMEWORKS="fastapi flask falcon litestar"
COPIER="${COPIER:-uvx --from copier>=9.4,<10 copier}"

app="${APP:-}"
framework="${FRAMEWORK:-}"
output="${OUTPUT:-}"
description="${DESCRIPTION:-}"
setup=1
case "${SETUP:-true}" in false|0|no) setup=0 ;; esac

usage() {
  cat <<USAGE
Usage: task create-app APP=<name> FRAMEWORK=<framework> [OUTPUT=<dir>] [DESCRIPTION=<text>] [SETUP=false]

  APP          Application name in kebab-case, e.g. my-app (required)
  FRAMEWORK    ${FRAMEWORKS// / | } (required)
  OUTPUT       Parent directory for the new project (default: next to this repo)
  DESCRIPTION  One-line project description
  SETUP=false  Only render the files: skip uv sync, git init and the first commit
USAGE
}

die() { echo "create-app: $*" >&2; exit 1; }

[ $# -eq 0 ] || { usage >&2; die "arguments are not supported; pass variables, e.g. APP=my-app FRAMEWORK=flask"; }
[ -n "$app" ] || { usage >&2; die "APP is required"; }
[ -n "$framework" ] || { usage >&2; die "FRAMEWORK is required"; }
[[ "$app" =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]] \
  || die "invalid app name '$app': use lowercase letters, digits and single dashes (e.g. my-app)"
case " $FRAMEWORKS " in
  *" $framework "*) ;;
  *) die "unknown framework '$framework' (choose one of: ${FRAMEWORKS// /, })" ;;
esac
command -v uv >/dev/null 2>&1 \
  || die "uv is required: https://docs.astral.sh/uv/getting-started/installation/"

output="${output:-$(dirname "$TEMPLATE_DIR")}"
mkdir -p "$output"
dest="$(cd "$output" && pwd)/$app"
if [ -e "$dest" ] && [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then
  die "destination already exists and is not empty: $dest"
fi

answers=(-d "app_name=$app" -d "framework=$framework")
[ -z "$description" ] || answers+=(-d "description=$description")
author_name="$(git config --get user.name 2>/dev/null || true)"
author_email="$(git config --get user.email 2>/dev/null || true)"
[ -z "$author_name" ] || answers+=(-d "author_name=$author_name")
[ -z "$author_email" ] || answers+=(-d "author_email=$author_email")

echo "==> Rendering $app ($framework) into $dest"
# --vcs-ref HEAD: render the template as it is checked out, not its latest tag.
# --trust: the template formats the rendered code with ruff (see _tasks in copier.yml).
$COPIER copy --trust --defaults --quiet --vcs-ref HEAD "${answers[@]}" "$TEMPLATE_DIR" "$dest"

if [ "$setup" -eq 1 ]; then
  cd "$dest"
  [ -f .env ] || cp .env.example .env
  echo "==> Installing dependencies (uv sync)"
  uv sync --quiet
  if command -v git >/dev/null 2>&1; then
    echo "==> Creating the git repository"
    git init --quiet --initial-branch=main
    git add --all
    # A baseline commit is what lets \`copier update\` pull template changes later.
    git commit --quiet --message "chore: scaffold $app from the $framework template" \
      || echo "create-app: skipped the first commit (configure git user.name/user.email, then commit)" >&2
  fi
fi

echo
echo "Created $app ($framework) in $dest"
echo
echo "Next:"
echo "  cd $dest"
[ "$setup" -eq 1 ] || echo "  task env:create   # install dependencies and seed .env"
echo "  task check:all    # lint, types, dead code, tests + coverage, architecture"
echo "  task docker:up    # PostgreSQL + migrations + API on http://localhost:8000"
echo "  task help"
