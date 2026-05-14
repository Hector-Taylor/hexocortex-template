# Lite Mode

This is the default way to use the system until it feels natural.

## The Rule

Ignore most of the system for now.

For week one, only do four things:
- keep `CONSTITUTION.md` roughly current
- work in one project only
- keep `PROJECT.md` roughly current
- create commonplace notes in `raw/commonplace/`
- ask Codex to turn them into better notes

## Recommended Starting Project

Open `projects/demo-project/` first to see a complete miniature.

Use `projects/example-project/` for your first scratch project, or create a real one with:

```bash
./scripts/new-project.sh my-project "My Project"
```

## Ignore These For Now

- most templates
- extra projects
- the agent tutorial set
- hidden `.cache/` internals
- large source backlogs unless you are using a source campaign

## The Only Commands You Need

```bash
./scripts/verify-template.sh
./scripts/bootstrap-openclaw.sh
./scripts/project-health-check.sh example-project
./scripts/new-commonplace.sh example-project
./scripts/intake-source.sh example-project /absolute/path/to/file.pdf
./scripts/ingest-project-sources.sh example-project
```

## The Only Workflow You Need

1. Write rough thoughts in a commonplace note.
2. Ask Codex to review them.
3. Update `PROJECT.md` from those notes.
4. Intake one source when you have one.
5. Ask Codex to update the project wiki in a small way.

If you already dropped many sources into `raw/sources/`, ask Codex to make a source campaign first and choose the single next source.

## The Only Prompt Pattern You Need

```text
Work in projects/example-project.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/example-project/AGENTS.md
- projects/example-project/PROJECT.md
- projects/example-project/WORKSPACE.md

Mode: commonplace, intake, or synthesis.

Keep this lightweight.
Make the smallest useful update.
Do not expand the system.
```

## When To Leave Lite Mode

Only leave lite mode after you have:
- 7 commonplace entries
- 1 or 2 ingested sources
- 3 useful wiki notes you actually like

Before that, complexity is overhead.
