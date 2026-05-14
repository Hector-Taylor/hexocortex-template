# Start Here

This is the operator entry point for the vault.

## What This Repo Is

Hexocortex is a multi-project knowledge system:

- each project has one lightweight workspace
- `PROJECT.md` is the project control surface
- `raw/` is for inputs
- `wiki/` is for compiled markdown knowledge
- `wiki/index.md` and `wiki/log.md` make the wiki navigable and chronological
- `work/` is for active drafts
- `outputs/` is for generated artifacts

The repository root can also be opened as an Obsidian vault.

## First Session

1. Read [SETUP.md](SETUP.md).
2. Read [CONSTITUTION.md](CONSTITUTION.md) and fill in the parts that matter.
3. Read [docs/lite-mode.md](docs/lite-mode.md).
4. Run `./scripts/verify-template.sh`.
5. Run `./scripts/bootstrap-openclaw.sh`.
6. Open `projects/demo-project/` to see a complete miniature.
7. Start real work in `projects/example-project/` or create a new project.
8. Run `./scripts/project-health-check.sh example-project`.
9. Make one small move only.

## Core Session Types

### Setup

Use this when the system or a project workflow needs work.

### Commonplace

Use this to capture rough thinking in `projects/<slug>/raw/commonplace/`.

### Intake

Use this when a source should be archived, extracted, and converted into a source-note draft.

### Synthesis

Use this when project notes, concepts, queries, or drafts need to be reconciled.

### Lint

Use this to health-check a project corpus for stale claims, missing links, orphan pages, or unsupported draft material.

## Guardrails

- start in lite mode
- do not overwrite original sources
- do not present guesses as facts
- do not promote weak claims into wiki pages
- do not invent provenance
- do not create duplicate concept pages if an existing page should be extended
- do not work across multiple projects unless the task really requires it
- do not let root-level inboxes or loose notes become a second project system
- do not track raw source files, extraction caches, or machine-local automation files unless you explicitly decide to

## Repository Pointers

- first-run setup: [SETUP.md](SETUP.md)
- rules for agents: [AGENTS.md](AGENTS.md)
- system overview: [README.md](README.md)
- current snapshot: [CURRENT-STATE.md](CURRENT-STATE.md)
- copy-paste prompts: [AGENT-SESSION-PROMPT.md](AGENT-SESSION-PROMPT.md)
- knowledge model: [schemas/knowledge-model.md](schemas/knowledge-model.md)
- source note template: [templates/source-note.md](templates/source-note.md)
- source campaign template: [templates/source-campaign.md](templates/source-campaign.md)
- human review artifact template: [templates/human-review-artifact.md](templates/human-review-artifact.md)
- workflow skills: [docs/workflow-skills.md](docs/workflow-skills.md)
