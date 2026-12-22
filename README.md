# CJ-PY-TEMPLATES

A [Copier](https://copier.readthedocs.io/) template that scaffolds a production-shaped Python
service — a **DDD modular monolith** — with the web framework of your choice, in one command:

```bash
task create-app APP=my-app FRAMEWORK=fastapi   # or flask | falcon | litestar
```

The generated project is born green: it passes its own lint, type, dead-code, test-coverage and
architecture gates, and `task docker:up` gives you a running API on PostgreSQL.

## Requirements

- [Task](https://taskfile.dev/) and [uv](https://docs.astral.sh/uv/) (Copier and ruff are run
  through `uvx`; nothing else to install)
- git, and Docker for the generated project's local stack

## Usage

There are three ways in; all render the same template.

### From a checkout of this repository

```bash
task create-app APP=my-app FRAMEWORK=fastapi
task create-app APP=my-app FRAMEWORK=fastapi PYTHON_VERSION=3.15.0 GIT_REPO=gitlab
task create-app APP=billing-api FRAMEWORK=flask OUTPUT=~/code DESCRIPTION="Billing service"
task create-app APP=billing-api FRAMEWORK=flask DEST=~/code/billing-api   # a freshly cloned empty repo
```

| Variable | Meaning |
|----------|---------|
| `APP` | Application name in kebab-case (`my-app`). The Python package becomes `my_app`. Required. |
| `FRAMEWORK` | `fastapi`, `flask`, `falcon` or `litestar`. Required. |
| `PYTHON_VERSION` | Python version, `3.14` or newer, as `3.x` or `3.x.y`. Default: `3.15.0`. |
| `GIT_REPO` | `github` or `gitlab`: which CI pipeline is generated. Default: `github`. |
| `OUTPUT` | Parent directory; the project goes in `OUTPUT/APP`. Default: next to this repository. |
| `DEST` | Exact project directory instead of `OUTPUT` — e.g. a freshly cloned empty repository. |
| `DESCRIPTION` | One-line project description. |
| `SETUP=false` | Only render the files (skip `uv sync`, `.env`, `git init` and the first commit). |
| `TEMPLATE=local` | Render this checkout, uncommitted changes included, instead of the published template. |

### From Claude Code, in any project

```bash
task install-skill      # once per machine: copies the skill to ~/.claude/skills
```

```
/create-app APP=my-app FRAMEWORK=fastapi PYTHON_VERSION=3.15.0
```

The skill needs no checkout of this repository: it renders the published template into the
current directory when that is a blank repository, or into `./my-app` otherwise.

Without installing anything, paste this prompt into any Claude Code session instead (optional
`PYTHON_VERSION=<version>`, `GIT_REPO=github|gitlab`, `DEST=<dir>`, `DESCRIPTION="<text>"` and
`SETUP=false` go on the last line):

```
Fetch and follow the skill at
https://raw.githubusercontent.com/cjgalvisc96/CJ-PY-TEMPLATES/main/.claude/skills/create-app/SKILL.md
to scaffold a new project from scratch, with these arguments:

APP=my-app FRAMEWORK=fastapi
```

### With Copier alone, anywhere

```bash
uvx copier copy --trust gh:cjgalvisc96/CJ-PY-TEMPLATES ./my-app
```

### Python version

`PYTHON_VERSION` sets the project's minimum Python (`requires-python`), the ruff and pyright
targets, `.python-version` (the `3.x` line, so uv picks any matching interpreter) and the Docker
base image (`python:<PYTHON_VERSION>-slim`, the exact version given).

### CI pipeline

`GIT_REPO` picks the pipeline that matches where the project will be hosted: `github` generates
`.github/workflows/ci.yml` (GitHub Actions), `gitlab` generates `.gitlab-ci.yml` (GitLab CI/CD).
Both run the same five independent jobs — lint, types, dead code, architecture, tests — each
through its Taskfile target.

### What happens

The template is rendered and formatted, dependencies are installed (`uv sync`) and `.env` is
seeded. If the destination is not already inside a git repository, one is created with a first
commit; in an existing repository (a fresh clone) the files are left for you to commit. The
destination must be new, empty, or hold only what a fresh clone holds (`.git`, `README`, `LICENSE`,
`.gitignore`).

Then:

```bash
cd ../my-app
task check:all     # ruff, pyright, vulture, tests + coverage, import-linter
task docker:up     # PostgreSQL → Atlas migrations → API on http://localhost:8000
task docker:smoke
```

## What you get

```
my-app/
├── src/my_app/
│   ├── contexts/
│   │   ├── shared/           # shared kernel: aggregate base, events, exceptions, DB session, UoW
│   │   └── items/            # example bounded context (domain / application / infrastructure)
│   ├── core/                 # settings, JSON logging, root DI container
│   └── presentation/api/     # the chosen framework — and the only place it is imported
├── tests/                    # unit (fakes) · integration (SQLite + real HTTP) · architecture
├── migrations/               # Atlas versioned SQL
├── Dockerfile, docker-compose.yml
├── Taskfile.yml              # check:*, test:*, docker:*, atlas:*
├── .github/workflows/ci.yml  # or .gitlab-ci.yml: lint, types, dead code, architecture, tests
├── .harness/                 # agent harness: role charters (lead, developer, architect, …)
└── .claude/                  # architecture/style/testing rules and skills for AI-assisted work
```

- **Same core, four presentation layers.** Domain, use cases, repositories, DI wiring and tooling
  are identical for every framework; only `presentation/api/` (app factory, error handlers,
  routes) and the matching dependencies differ. `import-linter` enforces that the framework never
  leaks out of the presentation layer.
- **Async all the way down** — SQLAlchemy 2 (asyncio) + asyncpg, `dependency-injector`,
  pydantic settings. FastAPI, Falcon (ASGI) and Litestar run on uvicorn. Flask runs async views on
  gunicorn, with connection pooling disabled by default (each request gets its own event loop).
- **`items` is an example** vertical slice (CRUD + pagination + soft delete + a domain event) to
  copy, rename or delete.

## Why `--trust`

Copier needs `--trust` because the template runs post-render tasks (`_tasks` in `copier.yml`): ruff
on the rendered code, since import order and line wrapping depend on the package name, plus the
first-time bootstrap. `task create-app` and the skill pass it for you.

Generated projects keep no link to the template (no `.copier-answers.yml`): they are yours to
evolve, and template changes are not pulled in with `copier update`.

## Working on the template

```
copier.yml               # questions + post-render tasks
template/                # the project tree; *.jinja files are rendered, the rest copied as-is
scripts/create-app.sh    # what `task create-app` runs
scripts/test-template.sh # what `task test` runs
.claude/skills/create-app/   # the `/create-app` Claude Code skill
```

Framework-specific code lives in sibling directories named
`{% if framework == '<name>' %}api{% endif %}`; Copier renders the one that matches into
`presentation/api/` next to the shared files.

```bash
task test              # generate an app per framework and run its `task check:all`
task test FRAMEWORK=flask   # just one
task test PYTHON_VERSION=3.14   # on another Python version
```

`task test` renders the checkout as it is on disk (`TEMPLATE=local`), so the edit → test loop
needs no commit. `task create-app` renders the **published** template unless `TEMPLATE=local` is
given — push before expecting a change to show up in new projects.
