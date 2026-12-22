# Command: quality-gate

Run the full pre-merge gate. This mirrors CI and must pass before any change is merged.

## Run

```bash
task check:all
```

## What it checks

| Step | Checks |
|------|--------|
| `task check:quality` | ruff (lint/format, line length 100), pyright (types), vulture (dead code), and the coverage gate |
| `task check:architecture` | `import-linter` contracts: layered dependency direction, context isolation, presentation purity |

## If it fails

- **Lint/type/dead-code** → fix the code; do not relax ruff/pyright/vulture config to pass.
- **Architecture contract** → the violation is a real boundary break. Fix the imports/structure
  rather than the contract.
- **Coverage** → add the missing tests; do not lower the threshold.

Do not merge on a red gate.
