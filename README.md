# CJ-PY-TEMPLATES

Creates a new Python service that works from the first commit: an API with a database, tests, CI,
documentation and dashboards.

- **API**: FastAPI or Litestar, organised as a modular monolith (DDD)
- **Database**: PostgreSQL, Aurora, MongoDB, ClickHouse, Oracle or SQL Server, one or several, with migrations
- **Quality**: linting, types, tests, architecture rules and security checks, in GitHub or GitLab CI
- **Observability**: traces, metrics and logs, to Datadog or a local Grafana
- **Optional**: login (JWT) and permissions (roles); AWS infrastructure; Kubernetes with Argo CD

## Create a project

You need [uv](https://docs.astral.sh/uv/), git, [Task](https://taskfile.dev/) and Docker (or Podman).

```bash
git clone https://github.com/cjgalvisc96/CJ-PY-TEMPLATES
cd CJ-PY-TEMPLATES
task create-app APP=my-app
```

The project is created next to this folder, with its dependencies installed and a first commit. Run it:

```bash
cd ../my-app
task docker:up     # the API on http://localhost:8000, its documentation on /docs (/schema with Litestar)
task check:all     # every quality check
task               # everything else it can do
```

With `DB=mongo`, run `task test:db` before the checks: the tests need that database.

<details>
<summary><code>task check:all</code> fails with <code>No module named '_argon2_cffi_bindings._ffi'</code></summary>

The project (`AUTH=true`) is running on a beta of Python 3.15, which cannot load the password library. An old `uv`
only knows the beta. Check it in the project with `.venv/bin/python -V`: it must say `3.15.0`, not `3.15.0b4`.

Update `uv` to 0.14.0 or newer (with mise: `mise use -g uv@0.14.0`), then, in the project:

```bash
uv python install 3.15.0
uv sync --reinstall --python 3.15.0
task check:all
```

</details>

### More examples

```bash
task create-app APP=my-app FRAMEWORK=litestar DB=mongo
task create-app APP=my-app GIT_REPO=github AUTH=true AUTHORIZATION=true
task create-app APP=my-app DEST=~/code/my-app      # in a folder of your choice
task create-app APP=my-app DB=postgres,clickhouse    # several databases
task create-app APP=my-app INFRA=true GITOPS=true    # AWS and Kubernetes
```

### With Claude Code

Run `task install-skill` once. Then, in any folder: `/create-app APP=my-app`.

<details>
<summary>Without cloning this repository</summary>

Open Claude Code where the project should live, and paste:

```
Fetch and follow the skill at
https://raw.githubusercontent.com/cjgalvisc96/CJ-PY-TEMPLATES/main/.claude/skills/create-app/SKILL.md
to scaffold a new project from scratch, with these arguments:

APP=my-app
```

</details>

## Options

Only `APP` is required.

| Option | Default | Values | What it decides |
|---|---|---|---|
| `APP` | required | e.g. `my-app` | The name: lowercase, with dashes |
| `FRAMEWORK` | `fastapi` | `fastapi`, `litestar` | The web framework |
| `DB` | `postgres` | `postgres`, `aurora`, `mongo`, `clickhouse`, `oracle`, `sqlserver` | The database. Several with commas: the first is the main one, the only one that is migrated |
| `DB_MIGRATION` | `alembic` | `alembic`, `atlas` | Migrations in Python, or in SQL (PostgreSQL and Aurora only). Not used by MongoDB |
| `AUTH` | `false` | `false`, `true` | Users, registration and login |
| `AUTHORIZATION` | `false` | `false`, `true` | What each role may do. Needs `AUTH=true` |
| `INFRA` | `false` | `false`, `true` | AWS infrastructure for `dev` and `prod`, which also runs on your machine |
| `INFRA_ENGINE` | `terragrunt` | `terragrunt`, `opentofu` | The tool that manages it. Terragrunt runs Terraform |
| `GITOPS` | `false` | `false`, `true` | Kubernetes manifests, deployed by Argo CD |
| `GIT_REPO` | `gitlab` | `gitlab`, `github` | Which CI/CD pipeline to create |
| `OBSERVABILITY` | `complete` | `complete`, `simple` | Traces, metrics and logs; or only HTTP traces and metrics |
| `OBSERVABILITY_ENGINE` | `datadog` | `datadog`, `grafana` | Where they go. Datadog is simulated locally until you set an API key |

<details>
<summary>Less common options</summary>

| Option | Default | Values | What it decides |
|---|---|---|---|
| `PYTHON_VERSION` | `3.15.0` | `3.14` or newer | The Python version |
| `CONTAINER` | `docker` | `docker`, `podman` | What runs the local stack |
| `OWNER` | `local` | `local`, `dev`, `prod` | The environment. Outside `local`, the app refuses to start with the default passwords |
| `DB_NAME` | `APP` with underscores | e.g. `my_app` | The database name |
| `DESCRIPTION` | — | text | One line about the project |
| `OUTPUT` | next to this folder | a folder | Create the project inside it, as `OUTPUT/APP` |
| `DEST` | `OUTPUT/APP` | a folder | Create the project exactly there, e.g. in an empty repository you just cloned |
| `SETUP` | `true` | `true`, `false` | `false` only writes the files: no dependencies, no `.env`, no first commit |
| `TEMPLATE` | the published template | `local` | What to create the project from. `local` is this clone, with your changes |
| `AUTH_ENGINE`, `AUTHORIZATION_ENGINE`, `GITOPS_ENGINE` | `jwt`, `rbac`, `argo` | the same | One choice each for now |

</details>

## Deployment

Every push to `main` of your project runs the checks, builds one image and publishes it. With `INFRA` or `GITOPS`
it also deploys that image to `dev`, and to `prod` after somebody approves it.

You can try it all on your machine, without an AWS account:

```bash
task infra:up               # INFRA=true: the AWS stack, on a local AWS (floci)
task gitops:up              # GITOPS=true: the API on a local Kubernetes
task infra:cost ENV=prod    # what it would cost per month, roughly
```

The first real deployment needs some manual steps: each project explains them in `docs/deployment.md`.

## Update a project

Improvements made here can reach the projects already created. In a project:

```bash
task template:check     # is there a newer version?
task template:update    # get it, keeping your changes
```

If both changed the same lines, you get conflict markers to resolve, as with git. New options stay off until you
ask for them: `uvx copier update --trust -d auth=true`.

To publish a version, here on `main`: `task release VERSION=v1.0.0`. From the first release on, projects get the
latest release; until then, they get the latest commit of `main`.

## Screenshots

From projects running locally. There are more in [`docs/screenshots/dev/`](docs/screenshots/dev).

**The API, with login** (`AUTH=true AUTHORIZATION=true`). A padlock marks what needs a token

![API documentation with the auth endpoints](docs/screenshots/dev/api-docs.png)

**Permissions**: a `member` may not delete, an `admin` may

![A member's delete is refused](docs/screenshots/dev/authorization-member-403.png)

**Argo CD** deploying the API (`GITOPS=true`)

![The application in Argo CD](docs/screenshots/dev/argocd-tree.png)

**The dashboard** (`OBSERVABILITY_ENGINE=grafana`)

![Service overview dashboard](docs/screenshots/dashboard-service-overview.png)

<details>
<summary>More: the API without login, documentation, other dashboards, traces, logs and Datadog</summary>

**The API without login**, the default

![API documentation](docs/screenshots/api-docs.png)

**The project's documentation** (`task docs:serve`)

![Documentation site](docs/screenshots/docs-site.png)

**Request latency**

![Request latency dashboard](docs/screenshots/dashboard-request-latency.png)

**Database operations and connections**

![Database operations dashboard](docs/screenshots/dashboard-database.png)

![Database connection pool dashboard](docs/screenshots/dashboard-db-pool.png)

**One request**, with its database statements

![Trace of a request](docs/screenshots/trace.png)

**Logs**, linked to their request

![Logs](docs/screenshots/logs.png)

**Datadog, simulated locally**: `task observability:check` tells whether the data arrives. There are no Datadog screens

![Checking the simulated Datadog](docs/screenshots/datadog-simulate-check.png)

![What the simulated Datadog recorded](docs/screenshots/datadog-simulate-payloads.png)

</details>

## Change the template

The files of a project are in `template/`, and the options in `copier.yml`. Template expressions, in contents
and in file names, use `[= value =]`, `[% if ... %]` and `[# comment #]`. The usual `{{ }}` is left to Task, GitHub
Actions and Grafana, so it needs no escaping. Check a change with:

```bash
task test                          # create one project per framework and run its checks
task test DB=mongo AUTH=true       # with other options (MongoDB must run on localhost:27017)
task test:stack                    # run a project for real
task test:update                   # update an existing project
```

CI runs them on every push to `main` or `dev` and every pull request.

This repository owns the files listed in `shared-files.txt`; CJ-RUST-TEMPLATES and CJ-GO-TEMPLATES hold copies. After
changing one, push it and run `task sync:shared REF=<branch>` in those two.

## License

[MIT](LICENSE)
