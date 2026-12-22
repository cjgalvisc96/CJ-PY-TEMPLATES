# CJ-PY-TEMPLATES

Scaffolds a new Python service — a DDD modular monolith with FastAPI, Flask, Falcon or Litestar,
on PostgreSQL, MongoDB or DynamoDB —
that passes its own lint, type, test and architecture gates from the first commit.

There are two ways to use it: the **skill** (from any machine, no clone needed) and the **task**
(from a clone of this repository). Both take the same variables.

## Variables

| Variable | Meaning | Default |
|----------|---------|---------|
| `APP` | Application name in kebab-case, e.g. `my-app` | required |
| `FRAMEWORK` | `fastapi`, `flask`, `falcon` or `litestar` | `fastapi` |
| `PYTHON_VERSION` | `3.14` or newer, as `3.x` or `3.x.y` | `3.15.0` |
| `GIT_REPO` | `github` or `gitlab` — which CI pipeline is generated | `gitlab` |
| `DB` | `postgres`, `mongo` or `dynamo` | `postgres` |
| `DB_NAME` | Database name (not used by DynamoDB) | `APP` with underscores |
| `CONTAINER` | `docker` or `podman` — engine used by the local stack | `docker` |
| `OWNER` | Environment: `local`, `dev` or `prod` | `local` |
| `OBSERVABILITY` | `simple`: HTTP traces and metrics with one dashboard. `complete`: adds database spans, logs (Loki), a `/metrics` endpoint and more dashboards | `complete` |
| `OBSERVABILITY_ENGINE` | Where telemetry goes: `datadog` (an OpenTelemetry Collector forwards to Datadog; needs `DD_API_KEY`) or `grafana` (local Tempo, Prometheus, Loki and Grafana with dashboards) | `datadog` |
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

APP=my-app FRAMEWORK=fastapi DB=postgres CONTAINER=docker OWNER=local OBSERVABILITY=complete OBSERVABILITY_ENGINE=grafana
```

The skill also accepts `DEST=<dir>` to name the project directory. Without it, the project goes
into the current directory when that is a blank repository, or into `./my-app` otherwise.

To get a `/create-app` command instead of pasting the prompt, clone this repository once on that
machine and run `task install-skill`. Then, in any project:

```
/create-app APP=my-app
```

## 2. The task — from a clone of this repository

Needs [uv](https://docs.astral.sh/uv/), git and [Task](https://taskfile.dev/).

```bash
task create-app APP=my-app                      # FastAPI on PostgreSQL
task create-app APP=my-app FRAMEWORK=flask PYTHON_VERSION=3.14 GIT_REPO=gitlab
task create-app APP=my-app FRAMEWORK=falcon DB=mongo CONTAINER=podman OWNER=dev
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
task docker:up     # database and API on http://localhost:8000 (podman:up with CONTAINER=podman)
task docker:smoke
task check:all     # ruff, pyright, vulture, tests + coverage, import-linter
task docs:serve    # the project's documentation site
```

With `DB=mongo` or `DB=dynamo`, run `task test:db` before the tests: the integration tests use
the local database. PostgreSQL projects test on SQLite and need nothing running.

Every project also gets PostgreSQL migrations through Atlas (`task atlas:diff` generates them from
the SQLAlchemy models), an observability stack (`simple` or `complete`) that is on by default (`OBSERVABILITY_ENABLE=false` turns it off), and
its own `README.md` and `docs/` describing layout, API and conventions.

## What a generated project looks like

Captured from a project generated with `APP=my-app FRAMEWORK=fastapi OBSERVABILITY_ENGINE=grafana`,
running locally with a few minutes of traffic.

**API documentation** (served by the app)

![API documentation](docs/screenshots/api-docs.png)

**Project documentation site** (`task docs:serve`)

![Documentation site](docs/screenshots/docs-site.png)

**Service overview dashboard** — request rate, errors, latency, database operations and logs

![Service overview dashboard](docs/screenshots/dashboard-service-overview.png)

**Request latency per route**

![Request latency dashboard](docs/screenshots/dashboard-request-latency.png)

**Database operations and connection pool**

![Database operations dashboard](docs/screenshots/dashboard-database.png)

![Database connection pool dashboard](docs/screenshots/dashboard-db-pool.png)

**A request's trace**, with its database statements

![Trace of a request](docs/screenshots/trace.png)

**Logs**, each linked to its trace

![Logs](docs/screenshots/logs.png)

### Datadog, simulated locally

The dashboards above are from `OBSERVABILITY_ENGINE=grafana`. With the default engine,
`datadog`, a generated project can be tested with no Datadog account: `DD_SIMULATE=true` in
`.env` sends everything to a local fake Datadog intake, and `task observability:check` sends a request
round-trip and tells whether traces, metrics and logs arrive. It records what Datadog would receive; it has
no Datadog screens.

![Checking the simulated Datadog](docs/screenshots/datadog-simulate-check.png)

![What the simulated Datadog recorded](docs/screenshots/datadog-simulate-payloads.png)

## Changing the template

The project tree is in `template/` and the questions are in `copier.yml`. Check a change with:

```bash
task test                      # generate an app per framework and run its quality gate
task test FRAMEWORK=flask      # just one
task test DB=mongo             # another database (mongo and dynamo need theirs on localhost)
```

`task test` renders this clone as it is on disk. The skill and `task create-app` render the
published template, so push before expecting a change to show up in new projects.
