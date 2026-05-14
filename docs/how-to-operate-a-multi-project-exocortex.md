# How To Operate A Multi-Project Exocortex

This note explains how to use this repository without letting unrelated projects bleed into each other.

## Core Idea

The repo has one shared operating layer and many project-local workspaces.

Shared once:
- `CONSTITUTION.md`
- `scripts/`
- `templates/`
- `schemas/`
- `docs/`

Duplicated per project:
- `raw/`
- `wiki/`
- `outputs/`
- `PROJECT.md`
- local `AGENTS.md`
- local `WORKSPACE.md`

## Default Rule

Start every agent session by naming the project.

Good prompt pattern:

```text
Work in projects/<slug>.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/<slug>/AGENTS.md
- projects/<slug>/WORKSPACE.md
- projects/<slug>/PROJECT.md
- projects/<slug>/wiki/index.md

Then decide whether this session is commonplace, intake, synthesis, or lint.
Operate only inside this project.
```

## Modes

### Setup

Use when the project workflow or tooling needs work.

### Intake

Use when new raw sources need to be copied into `projects/<slug>/raw/sources/`.

If the source queue is large, first create or update a source campaign in `projects/<slug>/wiki/queries/` and choose the single next source to process.

### Commonplace

Use when you are capturing or processing your own rough thinking into the system.

### Synthesis

Use when source notes already exist and the project wiki needs to evolve.

### Lint

Use when you want an agent to health-check the corpus for gaps, drift, contradictions, and missing links.

## Commands

- `./scripts/bootstrap-openclaw.sh`
- `./scripts/project-health-check.sh <project-slug>`
- `./scripts/new-project.sh <project-slug> "<Project Title>"`
- `./scripts/new-commonplace.sh <project-slug>`
- `./scripts/intake-source.sh <project-slug> <path-to-file>`
- `./scripts/source-intake-queue.sh <project-slug>`

## Promotion Rule

- keep fast, messy personal context in `raw/commonplace/`
- keep source material in `raw/sources/`
- keep compiled knowledge in `wiki/`
- keep source campaigns in `wiki/queries/`
- keep `PROJECT.md` as the project cockpit and `wiki/index.md` as the knowledge home
- keep generated artifacts in `outputs/`

## Migration Rule

Do not put new source material into `.legacy/`.
