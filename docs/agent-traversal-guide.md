# Agent Traversal Guide

This is the fast path for agents entering hexocortex.

Use it after reading `CONSTITUTION.md` and root `AGENTS.md`. It does not replace the longer workflow docs; it tells you how to move through them without getting lost.

## 1. Choose The Project

Before editing, identify one target project:

- active project path: `projects/<slug>/`
- control surface: `projects/<slug>/PROJECT.md`
- local rules: `projects/<slug>/AGENTS.md`
- local map: `projects/<slug>/WORKSPACE.md`
- content entry: `projects/<slug>/wiki/index.md`

Do not make cross-project edits unless the task explicitly asks for comparison, migration, or shared infrastructure.

Before creating a new project, read `docs/project-boundary-governance.md`.

Use this quick test:

- distinct deliverable, collaborator, cadence, or cockpit need -> new project may be justified
- only a large question inside an existing project -> use `wiki/queries/`
- reusable relation between projects -> use `wiki/connections/`
- same source or concept needed elsewhere -> link first, duplicate only when the reading or support boundary materially differs

## 2. Choose The Mode

Name the mode internally before working:

- `commonplace`: rough human material is being captured or promoted
- `intake`: one source is being converted into a source note
- `synthesis`: wiki, query, concept, or manuscript claims are being reconciled
- `connection`: typed relations, analogies, tensions, or mechanism transfers are being made explicit
- `meeting`: meetings or transcripts are being selectively promoted into project memory
- `draft`: active writing in `work/` is being revised against source support
- `lint`: mechanical and semantic health checks are being run
- `tooling`: scripts, MCP, Obsidian, Zotero, or automation are being improved

If the user has not specified a mode, infer the narrowest one that completes the task.

## 3. Read The Right Surfaces

Minimum read stack:

1. `CONSTITUTION.md`
2. root `AGENTS.md`
3. `projects/<slug>/AGENTS.md`
4. `projects/<slug>/PROJECT.md`
5. `projects/<slug>/WORKSPACE.md`

Additional mode-specific reads:

- `synthesis`, `draft`, or `lint`: read `projects/<slug>/wiki/index.md`
- `intake`: read the relevant source campaign in `projects/<slug>/wiki/queries/` if the source is part of a backlog
- `draft`: read the relevant files in `projects/<slug>/work/`, plus any claim ledger, citation map, or revision plan
- `connection`: read `docs/connection-workflow.md`, then the relevant concept pages, source notes, query pages, and `projects/<slug>/wiki/connections/index.md` if it exists
- `meeting`: read `docs/meeting-transcript-workflow.md`, then the relevant project hub, concept pages, query pages, and connection index if the transcript creates a load-bearing bridge
- `tooling`: read `docs/automation-patterns.md` and any touched script before editing

## 4. Use The Main Breadcrumbs

For project state, prefer these routes:

- project cockpit:
  `projects/<slug>/PROJECT.md`
- knowledge home:
  `projects/<slug>/wiki/index.md`
- chronology:
  `projects/<slug>/wiki/log.md`
- source support:
  `projects/<slug>/wiki/source-notes/`
- durable concepts:
  `projects/<slug>/wiki/concepts/`
- high-signal conceptual relations:
  `projects/<slug>/wiki/connections/`
- open questions and source campaigns:
  `projects/<slug>/wiki/queries/`
- manuscript and active writing:
  `projects/<slug>/work/`
- generated reports:
  `projects/<slug>/outputs/`
- human-facing review artifacts:
  `projects/<slug>/outputs/human-attention/`

If these disagree, treat `PROJECT.md` as the operational state and `wiki/index.md` as the content-side map. Repair drift explicitly.

## 5. Keep Edits Reversible

Default behavior:

- edit one project at a time
- preserve raw sources
- prefer source-note-backed claims
- use wikilinks for internal notes
- update logs when a meaningful ingest, synthesis, draft, or tooling pass changes the project
- preserve original meeting-system links when promoting meetings or transcripts
- avoid broad autonomous rewrites unless the user explicitly asks for them
- keep cross-project overlap explicit with links or connection notes; do not silently copy concepts between projects

## 6. Completion Checks

Run checks appropriate to the pass:

- graph health:
  `./scripts/link-health-check.sh <slug> --summary`
- draft claim reconciliation:
  `./scripts/reconcile-draft-claims.sh <slug> <draft-path>`
- Zotero matching when citations changed:
  `./scripts/zotero-source-match.py <slug> --output projects/<slug>/outputs/reports/YYYY-MM-DD--zotero-source-match.md`
- full lint scaffold:
  `./scripts/run-project-lint.sh --report-only <slug>`

After checks, update the relevant surfaces:

- `PROJECT.md` for current state and next moves
- `wiki/index.md` for content navigation changes
- `wiki/log.md` for meaningful chronological events
- affected concept, query, claim-ledger, citation-map, or revision-plan pages
- affected connection index or connection notes when synthesis created or changed a bridge

## 7. Good Final Answer Shape

Report only what matters:

- what changed
- where it changed
- what checks ran
- what remains risky, unsupported, or programmatic
- the next best move when it is obvious

If the work produced a legible artifact for the human to review later, save it under `projects/<slug>/outputs/human-attention/`.
