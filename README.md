# CJ-PY-TEMPLATES

A [Copier](https://copier.readthedocs.io/) template that scaffolds a production-shaped Python
service — a **DDD modular monolith** — with the web framework of your choice, in one command:

```bash
task create-app -- --app my-app --framework fastapi   # or flask | falcon | litestar
```

The generated project is born green: it passes its own lint, type, dead-code, test-coverage and
architecture gates, and `task docker:up` gives you a running API on PostgreSQL.

## Requirements

- [Task](https://taskfile.dev/) and [uv](https://docs.astral.sh/uv/) (Copier and ruff are run
  through `uvx`; nothing else to install)
- git, and Docker for the generated project's local stack

## Usage

```bash
task create-app -- --app my-app --framework fastapi
task create-app -- --app billing-api --framework flask --output ~/code --description "Billing service"
task create-app APP=my-app FRAMEWORK=litestar            # same thing, as Task variables
task create-app -- --help
```

> The `--` is required: Task keeps everything before it for itself, so
> `task create-app --app my-app` fails with Task's own usage error.

| Option | Meaning |
|--------|---------|
| `-a, --app` | Application name in kebab-case (`my-app`). The Python package becomes `my_app`. |
| `-f, --framework` | `fastapi`, `flask`, `falcon` or `litestar`. |
| `-o, --output` | Parent directory for the new project. Default: next to this repository. |
| `-d, --description` | One-line project description. |
| `--no-setup` | Only render the files (skip `uv sync`, `git init` and the first commit). |

`create-app` renders the template, installs the dependencies, seeds `.env`, and creates a git
repository with a first commit. Then:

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
├── .github/workflows/ci.yml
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

## Updating a generated project

Each project records its answers in `.copier-answers.yml`, so template changes can be pulled in
later:

```bash
cd my-app
uvx copier update --trust
```

`--trust` is needed because the template runs ruff on the rendered code (`_tasks` in
`copier.yml`): import order and line wrapping depend on the package name. Copier picks the latest
git tag of this repository, so tag releases (`v1.0.0`, …) once you rely on updates.

## Working on the template

```
copier.yml               # questions + post-render tasks
template/                # the project tree; *.jinja files are rendered, the rest copied as-is
scripts/create-app.sh    # what `task create-app` runs
scripts/test-template.sh # what `task test` runs
```

Framework-specific code lives in sibling directories named
`{% if framework == '<name>' %}api{% endif %}`; Copier renders the one that matches into
`presentation/api/` next to the shared files.

```bash
task test              # generate an app per framework and run its `task check:all`
task test -- flask     # just one
```

Uncommitted template changes are included when generating, so the edit → `task test` loop needs
no commit.
