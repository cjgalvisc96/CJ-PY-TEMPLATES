# Rule: Testing

Enforced via `task test:coverage` and `task check:quality`.

## Coverage gate

- Overall coverage must be **≥ 95%** (`fail_under` in `pyproject.toml`).
- A change that drops coverage below the threshold fails the gate. Do not lower the threshold to
  pass.

## Test tiers

- **Unit** (`tests/unit/`) — the bulk. Domain logic and use cases, exercised against the
  **in-memory fakes** in `tests/support/fakes.py`. No database, no web framework.
- **Integration** (`tests/integration/`) — real repositories and the real HTTP API against a
  throwaway SQLite database (`tests/support/containers.py`). No Postgres or Docker needed.
- **Architecture** (`tests/architecture/`) — the `import-linter` contracts.

Every tier covers happy paths, edge cases, and error scenarios.

## When adding code

- Add tests in the same change as the code.
- A new use case ships with unit tests (happy/edge/error) using fakes; a new repository ships with
  an integration test; a new route ships with an API test in `tests/integration/`.
- Tests run in parallel and in random order — never depend on test ordering or shared state.
