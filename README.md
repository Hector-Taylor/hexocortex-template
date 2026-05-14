# Hexocortex Template

This is a reusable skeleton for a multi-project markdown knowledge system.

The core loop is:

`raw -> PROJECT -> wiki -> work -> outputs`

The goal is to collect raw material, turn selected material into source-backed notes, maintain a project-local wiki, and keep generated outputs close to the project they support.

Start with [SETUP.md](SETUP.md), then [START-HERE.md](START-HERE.md). If the system feels heavy, use [docs/lite-mode.md](docs/lite-mode.md).

## Structure

```text
hexocortex-template/
  AGENTS.md
  CONSTITUTION.md
  START-HERE.md
  CURRENT-STATE.md
  docs/
  scripts/
  templates/
  schemas/
  projects/
    example-project/
    demo-project/
```

Shared once at the repo root:

- `CONSTITUTION.md`: human context, priorities, and operating preferences
- `AGENTS.md`: rules for agents working in the vault
- `docs/`: operator docs and workflow guides
- `scripts/`: scaffolding, intake, lint, and health-check commands
- `templates/`: note templates
- `schemas/`: structural rules

Duplicated per project:

- `PROJECT.md`
- `AGENTS.md`
- `WORKSPACE.md`
- `raw/`
- `wiki/`
- `work/`
- `outputs/`
- optional hidden `.cache/`

## Quick Start

```bash
./scripts/verify-template.sh
./scripts/bootstrap-openclaw.sh
./scripts/project-health-check.sh example-project
./scripts/new-commonplace.sh example-project
```

Then add rough thoughts to the created commonplace note and ask an agent to make the smallest useful update to `PROJECT.md` and the project wiki.

## Useful Commands

- `./scripts/verify-template.sh`
  Checks local tooling, starter project health, demo health, and obvious privacy residue.
- `./scripts/bootstrap-openclaw.sh`
  Lists projects and points you to the lightweight workflow.
- `./scripts/system-status.sh --write`
  Writes `SYSTEM-STATUS.md`, a generated cockpit for the current vault.
- `./scripts/project-health-check.sh <project-slug>`
  Shows the current state of one project workspace.
- `./scripts/new-project.sh <project-slug> "<Project Title>"`
  Scaffolds a new workspace with the standard layout.

## Create A Real Project

```bash
./scripts/new-project.sh my-project "My Project"
```

Then update:

- `CONSTITUTION.md`
- `projects/my-project/PROJECT.md`
- `projects/my-project/WORKSPACE.md`

## Learn From The Demo

`projects/demo-project/` is a tiny complete example. It shows:

- a project `HOME.md`
- a maintained `PROJECT.md`
- one source note
- one concept page
- a wiki index and log
- a human review board
- one human-facing review artifact

Use it as a pattern, not as content to preserve.

## What Is Not Included

This template intentionally does not include:

- personal notes
- real project corpora
- raw source files
- extraction caches
- launchd logs
- machine-local Obsidian workspace state
- private email addresses or local filesystem paths

See [SANITIZATION_REPORT.md](SANITIZATION_REPORT.md) for the export boundary.
