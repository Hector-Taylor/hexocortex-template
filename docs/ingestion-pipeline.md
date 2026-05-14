# Ingestion Pipeline

This is the current ingestion pipeline for hexocortex.

It is intentionally small. The goal is to get one source into a project cleanly enough that Codex can read it and turn it into useful wiki material.

## What The Pipeline Does Now

One command handles the first pass:

```bash
./scripts/intake-source.sh <project-slug> <path-to-source>
```

Optional:

```bash
./scripts/intake-source.sh --move <project-slug> <path-to-source>
```

Use `--move` when the source is sitting in a legacy holding area and you want intake to relocate it into the project instead of leaving the original behind.

If the files are already sitting in `projects/<slug>/raw/sources/`, use:

```bash
./scripts/ingest-project-sources.sh <project-slug>
```

That command catches the project up by generating metadata, text artifacts, and draft source notes for every top-level source file that is not already covered by an existing source note.

If you want to inspect the queue before processing it, use:

```bash
./scripts/source-intake-queue.sh <project-slug>
```

That command shows which raw sources are:
- already covered by working source notes
- covered only by draft source notes
- still uncatalogued
- in an incomplete artifact state that needs repair

If the queue is large, create or update a source campaign in `projects/<slug>/wiki/queries/` before processing more than one source.
Use [templates/source-campaign.md](../templates/source-campaign.md) to classify sources as `next`, `later`, `drop`, or `already covered`.

## Current Intake Stages

1. Archive the source into `projects/<slug>/raw/sources/`
2. Create a text artifact in `projects/<slug>/.cache/text/`
3. Create a metadata record in `projects/<slug>/.cache/metadata/`
4. Create a draft source note in `projects/<slug>/wiki/source-notes/`
5. Have Codex replace that draft with a real source note
6. State the support boundary: what the source supports, partially supports, and does not support
7. Update `projects/<slug>/PROJECT.md`
8. Update `projects/<slug>/wiki/index.md`
9. Append an entry to `projects/<slug>/wiki/log.md`
10. Update any affected concept, query, or source campaign pages
11. Check whether any draft in `projects/<slug>/work/` now needs support, revision, or challenge

For PDFs, the script also:
- runs `pdfinfo` when available
- runs `pdftotext -layout` when available
- falls back to OCR with `pdftoppm` and `tesseract` when direct text extraction is missing or sparse
- normalizes title, authors, DOI, year, source URL, pages, file size, and basic text stats when it can

For common non-PDF document types such as `docx`, `doc`, `odt`, `rtf`, and `html`, the script tries local text conversion with `textutil`.

For markdown sources, the script also tries to harvest metadata from YAML frontmatter before falling back to extracted text or the filename.

## What The Pipeline Does Not Do Yet

- richer metadata normalization for edge-case source types
- automatic summary writing
- automatic concept extraction
- automatic wiki promotion

That second stage still belongs to Codex.

## Human Workflow

1. Put the source somewhere local.
2. Intake it into the right project.
3. Ask Codex to read the generated source note and text artifact.
4. Review the key takeaways and steer emphasis.
5. Approve the resulting project-surface, wiki, and draft reconciliation updates.

For large source bundles, insert a campaign step before intake:
- ask Codex to review the queue
- update or create a campaign note in `wiki/queries/`
- pick the single next source
- defer the rest until the support boundary actually moves

## Example

```bash
./scripts/intake-source.sh example-project /absolute/path/to/paper.pdf
```

This creates:
- `raw/sources/<timestamped-file>`
- `.cache/text/<timestamped-file>.txt`
- `.cache/metadata/<timestamped-file>.md`
- `wiki/source-notes/<timestamped-file>.md`

If you already placed files into `raw/sources/`, this is the catch-up command:

```bash
./scripts/ingest-project-sources.sh example-project
```

And this is the queue view:

```bash
./scripts/source-intake-queue.sh example-project
```

## Codex Prompt After Intake

```text
Work in projects/<slug>.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/<slug>/AGENTS.md
- projects/<slug>/PROJECT.md
- projects/<slug>/WORKSPACE.md

Mode: intake.

Read the newest file in wiki/source-notes/ and its linked text artifact.
Replace the intake stub with a real source note.
State what the source supports, partially supports, and does not support.
Then update PROJECT.md, wiki/index.md, wiki/log.md, any clearly affected concept, query, or source campaign pages, and note anything in work/ that still needs reconciliation.
Keep it lightweight.
```

## Build Order From Here

If you want to improve the ingestion stack further, the next sensible order is:

1. cleaner metadata normalization
2. source-note regeneration for already archived files
3. source-note index or intake queue views
4. optional repo snapshot / dataset / web article specific handlers
5. stronger handling for nested source folders or duplicate source filenames
