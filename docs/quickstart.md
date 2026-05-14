# Quickstart

This is the simplest practical way to use the system without thinking about architecture every time.

If even this feels like too much, stop and use [lite mode](lite-mode.md).

## What This System Is

You are using one Obsidian vault with multiple bounded projects inside it.

You are not expected to manually maintain every file yourself. The normal flow is:
- you choose the project
- you drop in rough thoughts or source files
- you ask Codex to process them
- you review the resulting project, wiki, and draft changes like a knowledge-work PR

## The Four Things You Actually Do

### 1. Keep The Constitution Current

Open [CONSTITUTION.md](../CONSTITUTION.md) and keep it reasonably current.

You do not need to perfect it. It just needs to be current enough that an agent understands:
- what you care about
- what you are working on
- what kind of output you want

### 2. Pick A Project

Choose one:

- use `projects/example-project/`
- create a new one with `./scripts/new-project.sh <slug> "<Title>"`

For now, just use `projects/example-project/`.

### 3. Add Inputs

For rough thinking:
- create a daily note with `./scripts/new-commonplace.sh <project-slug>`
- or just ask Codex to create one for you

For source files:
- use `./scripts/intake-source.sh <project-slug> <path-to-file>`
- this archives the file into `raw/sources/`, creates a text artifact, records metadata, and creates a draft source note
- for PDFs, the intake script now also runs `pdfinfo`, direct text extraction, and OCR fallback when local tools are available
- use `--move` if you want intake to relocate a legacy file instead of leaving the original in place
- if you already dropped papers into `raw/sources/`, run `./scripts/ingest-project-sources.sh <project-slug>`
- use `./scripts/source-intake-queue.sh <project-slug>` to see what still needs intake or write-up
- if the queue is large, ask Codex to create or update a source campaign in `wiki/queries/` before processing more than one source

### 4. Use Codex To Do The Knowledge Work

You can ask Codex to:
- review recent commonplace notes
- maintain `PROJECT.md` as the living control surface
- distill atomic notes
- ingest and summarize source notes
- maintain source campaigns for active source backlogs
- update the project wiki
- reconcile the wiki against the active draft in `work/`
- propose a knowledge-work PR for you to review

## First Run: 10 Minutes

If you want the truly minimal version, skip the source intake and just do steps A through C.

### A. Orient

Run:

```bash
./scripts/verify-template.sh
./scripts/bootstrap-openclaw.sh
./scripts/project-health-check.sh example-project
```

Open `projects/demo-project/` if you want to see the complete pattern before changing anything.

### B. Create A Commonplace Entry

Run:

```bash
./scripts/new-commonplace.sh example-project
```

Then open the created file in `projects/example-project/raw/commonplace/` and dump thoughts into it.

### C. Ask Codex To Process It

Use this prompt:

```text
Work in projects/example-project.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/example-project/AGENTS.md
- projects/example-project/PROJECT.md
- projects/example-project/WORKSPACE.md

Mode: commonplace.

Review the latest commonplace note.
Find recurring threads, tensions, and candidate atomic notes.
Draft a small knowledge-work PR rather than making broad changes immediately.
```

Optional follow-up:

```text
Update projects/example-project/PROJECT.md.
Refresh the argument spine, the reconciliation queue, and the best next moves.
Keep it short and practical.
```

### D. Intake A Source File

Run:

```bash
./scripts/intake-source.sh example-project /absolute/path/to/file.pdf
```

If you already dropped multiple papers directly into `projects/example-project/raw/sources/`, run:

```bash
./scripts/ingest-project-sources.sh example-project
```

If you want to inspect the queue first, run:

```bash
./scripts/source-intake-queue.sh example-project
```

This now gives you a managed file, extracted or converted text when local tools can provide it, metadata, and a source-note stub so Codex has something concrete to work from.

If the queue is large, do not ask Codex to "ingest everything." Use a campaign prompt first:

```text
Work in projects/example-project.

Mode: intake.

Review the source intake queue and create or update a source campaign note in wiki/queries/.
Classify candidate sources as next, later, drop, or already covered.
Then recommend the single next source to ingest.
```

See [docs/ingestion-pipeline.md](ingestion-pipeline.md) for the exact stages.

### E. Ask Codex To Turn It Into Wiki Material

Use this prompt:

```text
Work in projects/example-project.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/example-project/AGENTS.md
- projects/example-project/PROJECT.md
- projects/example-project/WORKSPACE.md

Mode: synthesis.

Read the latest source note and related commonplace entries.
Propose the smallest useful update to PROJECT.md, the project wiki, and the active draft if needed.
Show it as a knowledge-work PR first.
```

## What Is Automated Right Now

Implemented:
- project scaffolding
- commonplace note creation
- one-off source intake plus batch ingestion for files already in `raw/sources/`
- intake queue visibility for uncatalogued versus already-covered raw sources
- source campaign templates for prioritizing large source backlogs
- PDF metadata capture, direct text extraction, and OCR fallback
- document-to-text conversion for common non-PDF source types
- health checks
- templates and operating docs

Not implemented yet:
- robust metadata normalization across source types
- automatic link suggestions
- automatic wiki promotion without agent review

So yes, the current system uses agents heavily. The scripts prepare structure; Codex does the reading, synthesis, and markdown updating.

## The Simple Mental Model

- scripts move files into the right places
- you provide raw thoughts and source material
- Codex reads and updates the project surface, wiki, and draft
- source campaigns keep large reading queues from turning into passive backlog
- you review and approve

## Ignore For Now

- extra projects
- advanced agent tutorials
- any urge to perfect the ontology before you have notes
