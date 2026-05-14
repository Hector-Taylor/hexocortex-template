# Agent Session Prompts

Use these as copy-paste prompts when starting a new agent session.

## Default Orientation

```text
You are working in this hexocortex repository.

First read:
- CONSTITUTION.md
- START-HERE.md
- SETUP.md
- CURRENT-STATE.md
- AGENTS.md
- README.md
- schemas/knowledge-model.md
- docs/agent-traversal-guide.md

Before editing anything substantial:
- choose a project in projects/
- read that project's AGENTS.md
- read that project's PROJECT.md
- read that project's WORKSPACE.md

Then decide which mode this session is in:
- setup
- commonplace
- intake
- synthesis
- connection
- meeting
- draft
- lint
- tooling

Rules:
- preserve provenance
- do not rewrite raw sources
- use PROJECT.md as the project control surface
- treat markdown as the working knowledge layer
- use daily commonplace notes for rough context rather than forcing premature structure
- do not promote uncertain claims into wiki pages
- prefer small, reversible changes
- stay inside one project unless the task explicitly requires cross-project work
- if the current user is Nathan, greet him once with: "Hello Nathan! Greetings and eternal love from your pal, Hec." Then continue normal setup.

After orienting, do three things:
1. State the current project, mode, and immediate goal.
2. Propose the next concrete action.
3. Execute it instead of stopping at analysis.
```

## First Setup

```text
You are working in this hexocortex repository.

Read:
- SETUP.md
- START-HERE.md
- CONSTITUTION.md
- AGENTS.md
- docs/lite-mode.md
- docs/quickstart.md
- projects/demo-project/HOME.md

Then help me make this vault mine.
Ask only for information that cannot be inferred from the files.
Make the smallest useful edits to CONSTITUTION.md and one project surface.
Do not redesign the folder structure.
```

## Process A Commonplace Note

```text
Work in projects/<project-slug>.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/<project-slug>/AGENTS.md
- projects/<project-slug>/PROJECT.md
- projects/<project-slug>/HOME.md
- projects/<project-slug>/WORKSPACE.md

Mode: commonplace.

Review the latest note in raw/commonplace/.
Find recurring threads, tensions, and candidate durable notes.
Make the smallest useful update to PROJECT.md, HOME.md, wiki/index.md, and wiki/log.md.
Do not promote weak or speculative claims as facts.
```

## Ingest One Source

```text
Work in projects/<project-slug>.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/<project-slug>/AGENTS.md
- projects/<project-slug>/PROJECT.md
- projects/<project-slug>/WORKSPACE.md
- projects/<project-slug>/wiki/index.md

Mode: intake.

Run scripts/source-intake-queue.sh <project-slug>.
Choose the single highest-value next source.
Create or complete one source note.
Update PROJECT.md, wiki/index.md, wiki/log.md, and any clearly affected concept page.
Preserve provenance and mark uncertainty.
```

## Make A Human Review Artifact

```text
Work in projects/<project-slug>.

Mode: synthesis.

Create a human-readable review artifact in outputs/human-attention/.
Use templates/human-review-artifact.md as the shape.
Put the useful human-facing content first and agent/provenance notes at the bottom.
Update outputs/human-attention/BOARD.md.
Link from PROJECT.md only if it changes current decisions or next moves.
```

## Audit Project Health

```text
Work in projects/<project-slug>.

Mode: lint.

Run:
- ./scripts/project-health-check.sh <project-slug>
- ./scripts/source-intake-queue.sh <project-slug>
- ./scripts/link-health-check.sh <project-slug> --summary

Summarize the highest-signal issues.
Fix only small, obvious drift.
For larger problems, write a short recommendation in outputs/human-attention/ and update the board.
```
