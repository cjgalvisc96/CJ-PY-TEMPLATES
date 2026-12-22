# CJ-PY-TEMPLATES

Scaffolds a new Python service — a DDD modular monolith with FastAPI, Flask, Falcon or Litestar —
that passes its own lint, type, test and architecture gates from the first commit.

There are two ways to use it: the **skill** (from any machine, no clone needed) and the **task**
(from a clone of this repository). Both take the same variables.

## Variables

| Variable | Meaning | Default |
|----------|---------|---------|
| `APP` | Application name in kebab-case, e.g. `my-app` | required |
| `FRAMEWORK` | `fastapi`, `flask`, `falcon` or `litestar` | required |
| `PYTHON_VERSION` | `3.14` or newer, as `3.x` or `3.x.y` | `3.15.0` |
| `GIT_REPO` | `github` or `gitlab` — which CI pipeline is generated | `github` |
| `DESCRIPTION` | One-line project description | — |
| `SETUP=false` | Only render the files (skip `uv sync`, `.env`, `git init`, first commit) | — |

## 1. The skill — from any machine

Needs [uv](https://docs.astral.sh/uv/), git and [Task](https://taskfile.dev/). Open Claude Code in
the directory where the project should live (an empty clone of the new repository, or its parent
folder) and paste:

```
Fetch and follow the skill at
https://raw.githubusercontent.com/cjgalvisc96/CJ-PY-TEMPLATES/main/.claude/skills/create-app/SKILL.md
to scaffold a new project from scratch, with these arguments:

APP=my-app FRAMEWORK=fastapi PYTHON_VERSION=3.15.0 GIT_REPO=github
```

The skill also accepts `DEST=<dir>` to name the project directory. Without it, the project goes
into the current directory when that is a blank repository, or into `./my-app` otherwise.

To get a `/create-app` command instead of pasting the prompt, clone this repository once on that
machine and run `task install-skill`. Then, in any project:

```
/create-app APP=my-app FRAMEWORK=fastapi
```

## 2. The task — from a clone of this repository

Needs [uv](https://docs.astral.sh/uv/), git and [Task](https://taskfile.dev/).

```bash
task create-app APP=my-app FRAMEWORK=fastapi
task create-app APP=my-app FRAMEWORK=flask PYTHON_VERSION=3.14 GIT_REPO=gitlab
task create-app APP=my-app FRAMEWORK=litestar DEST=~/code/my-app
```

The task also accepts:

| Variable | Meaning |
|----------|---------|
| `OUTPUT` | Parent directory; the project goes in `OUTPUT/APP`. Default: next to this repository. |
| `DEST` | Exact project directory instead of `OUTPUT`, e.g. a freshly cloned empty repository. |
| `TEMPLATE=local` | Render this clone, uncommitted changes included, instead of the published template. |

## After generating

Dependencies are installed and `.env` is seeded. A new directory also gets a git repository with a
first commit; in an existing repository the files are left for you to commit.

```bash
cd my-app
task check:all     # ruff, pyright, vulture, tests + coverage, import-linter
task docker:up     # PostgreSQL → migrations → API on http://localhost:8000
task docker:smoke
```

The project's own `README.md` describes its layout, API and conventions.

## Changing the template

The project tree is in `template/` and the questions are in `copier.yml`. Check a change with:

```bash
task test                      # generate an app per framework and run its quality gate
task test FRAMEWORK=flask      # just one
```

`task test` renders this clone as it is on disk. The skill and `task create-app` render the
published template, so push before expecting a change to show up in new projects.
