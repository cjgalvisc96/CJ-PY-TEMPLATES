#!/usr/bin/env bash
# Scaffold a new application from this template.
#
#   task create-app -- --app my-app --framework fastapi|flask|falcon|litestar [options]
#
# Run `scripts/create-app.sh --help` for every option.
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FRAMEWORKS="fastapi flask falcon litestar"
COPIER="${COPIER:-uvx --from copier>=9.4,<10 copier}"

app="${APP:-}"
framework="${FRAMEWORK:-}"
output="${OUTPUT:-}"
description="${DESCRIPTION:-}"
setup=1

usage() {
  cat <<USAGE
Usage: task create-app -- --app <name> --framework <framework> [options]

  -a, --app <name>          Application name in kebab-case, e.g. my-app (required)
  -f, --framework <name>    ${FRAMEWORKS// / | } (required)
  -o, --output <dir>        Parent directory for the new project (default: next to this repo)
  -d, --description <text>  One-line project description
      --no-setup            Only render the files: skip uv sync, git init and the first commit
  -h, --help                Show this help

The same values can be given as variables: task create-app APP=my-app FRAMEWORK=flask
USAGE
}

die() { echo "create-app: $*" >&2; exit 1; }
need_value() { [ $# -ge 2 ] && [ -n "$2" ] || die "option $1 needs a value"; }

while [ $# -gt 0 ]; do
  case "$1" in
    -a|--app)         need_value "$@"; app="$2"; shift 2 ;;
    -f|--framework)   need_value "$@"; framework="$2"; shift 2 ;;
    -o|--output)      need_value "$@"; output="$2"; shift 2 ;;
    -d|--description) need_value "$@"; description="$2"; shift 2 ;;
    --app=*)          app="${1#*=}"; shift ;;
    --framework=*)    framework="${1#*=}"; shift ;;
    --output=*)       output="${1#*=}"; shift ;;
    --description=*)  description="${1#*=}"; shift ;;
    --no-setup)       setup=0; shift ;;
    -h|--help)        usage; exit 0 ;;
    *)                usage >&2; die "unknown argument: $1" ;;
  esac
done

[ -n "$app" ] || { usage >&2; die "--app is required"; }
[ -n "$framework" ] || { usage >&2; die "--framework is required"; }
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
