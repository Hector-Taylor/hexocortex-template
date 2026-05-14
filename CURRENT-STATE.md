# Current State

Last updated: 2026-05-14

## Repository Status

- origin: template export
- Obsidian vault root: repository root
- shared through git: markdown, templates, scripts, schemas, one empty project scaffold, and one tiny demo project
- not shared through git by default: raw source files, extraction caches, local inboxes, launchd logs, and machine-local Obsidian state

## What Exists

- root `CONSTITUTION.md` for agent alignment
- root `AGENTS.md` for agent operating rules
- `SETUP.md` for first-run setup
- `AGENT-SESSION-PROMPT.md` with copy-paste prompts
- shared docs, templates, schemas, and scripts
- one empty starter project in `projects/example-project/`
- one complete miniature in `projects/demo-project/`
- project scaffolding for additional corpora
- commonplace, source intake, health-check, link-check, status, verification, and lint scripts

## Active Project Corpora

- `projects/example-project/`
- `projects/demo-project/`

## What Does Not Exist Yet

- user-specific source notes
- user-specific concept pages
- user-specific project outputs
- mature project-specific automation

## Highest-Value Next Steps

1. Fill in `CONSTITUTION.md`.
2. Run `./scripts/verify-template.sh`.
3. Inspect `projects/demo-project/`.
4. Create a real project or use `projects/example-project/`.
5. Capture one commonplace note.
6. Ingest one source.
7. Ask an agent to update `PROJECT.md`, `HOME.md`, `wiki/index.md`, and `wiki/log.md`.
