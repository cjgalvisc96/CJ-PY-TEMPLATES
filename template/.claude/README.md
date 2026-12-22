# Claude Code Harness

This directory configures Claude Code for AI-assisted development of this service. It encodes the
project's hard rules, reusable skills, and commands so an agent can contribute without re-deriving
the architecture each session.

```
.claude/
├── rules/
│   ├── architecture.md     # hard architectural rules (layering, isolation, presentation purity)
│   ├── coding-style.md     # ruff/typing/naming, SOLID/DRY/KISS/YAGNI
│   └── testing.md          # coverage gate, fakes for ports
├── skills/
│   ├── add-bounded-context/SKILL.md   # how to add a new bounded context
│   └── add-use-case/SKILL.md          # how to add a command/query use case
└── commands/
    └── quality-gate.md     # run the full quality + architecture + coverage gate
```

- **Rules** are always-on constraints. They mirror the boundaries enforced by `import-linter` and
  the quality gate.
- **Skills** are step-by-step procedures for recurring structural tasks.
- **Commands** are runnable workflows. `quality-gate` is the pre-merge check that mirrors CI.

## Relationship to the agent harness

The role-based agent team lives under `.harness/` (Lead, Developer, Architect, Tester, DevOps, SRE).
The `.claude/` rules and skills are the concrete conventions those roles enforce — the Architect
owns the architecture rules and import-linter contracts, the Developer follows the skills, and the
Tester owns the testing rule.
