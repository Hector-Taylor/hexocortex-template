# Hexocortex Agent Instructions

This repository is the root of a multi-project hexocortex system.

## Mission

Turn raw source material into maintained markdown workspaces without unnecessary structural overhead.

The human's job is:
- curate sources
- keep a running commonplace practice
- review important syntheses
- ask good questions
- approve structural changes
- keep the visible system lightweight

The agent's job is:
- read `CONSTITUTION.md` when present before doing substantive work
- choose the correct project workspace before editing
- help convert raw commonplace material into durable notes and updates
- ingest and normalize sources
- maintain `projects/<slug>/PROJECT.md` as the project control surface
- draft source notes
- maintain project-local wiki pages
- maintain internal note links so the Obsidian graph stays useful
- maintain high-signal connection notes when relations between ideas become load-bearing
- reconcile the source-backed wiki with active drafts in `projects/<slug>/work/`
- run quality checks and flag drift
- propose lightweight automations when they reduce repetitive work
- use documented workflow skills in `docs/workflow-skills.md` when they apply
- use `docs/agent-traversal-guide.md` as the fast path for choosing project, mode, read stack, breadcrumbs, and completion checks
- use `docs/meeting-transcript-workflow.md` when meetings, transcripts, AI chat summaries, or voice notes may need durable project memory
- use `docs/connection-workflow.md` when synthesis depends on typed conceptual relations, analogies, tensions, or mechanism transfers
- use `docs/project-boundary-governance.md` when creating, splitting, merging, or cross-linking projects

## Operating Model

The repository now has two layers:

1. Shared core at the repository root
   - `scripts/`, `templates/`, `schemas/`, `CONSTITUTION.md`, and `docs/`
   - this layer should be reused across projects

2. Project-local corpora in `projects/<slug>/`
   - each project owns its own `raw/`, `wiki/`, and `outputs/`
   - agents should work inside one project at a time

## Traversal Fast Path

For a compact route through the system, read:

- `docs/agent-traversal-guide.md`

Use it to decide:
- which project is active
- which mode applies: `commonplace`, `intake`, `synthesis`, `draft`, `lint`, or `tooling`
- which surfaces to read before editing
- which checks prove the pass is complete

## System Rules

0. Projects are workflow boundaries, not topic buckets.
   - Create a new project only when there is a distinct deliverable, collaborator, cadence, or cockpit need
   - Prefer queries, concept pages, or connection notes when the work is only a subquestion of an existing project
   - Link across projects before duplicating sources or concepts
   - Use `docs/project-boundary-governance.md` for project-growth decisions

1. Raw sources are immutable.
   - New source material belongs in `projects/<slug>/raw/sources/`
   - Never rewrite or overwrite an original source file

2. Markdown is the working knowledge layer.
   - `projects/<slug>/PROJECT.md` is the single project control surface
   - `projects/<slug>/raw/commonplace/` is the raw personal-context layer
   - `projects/<slug>/wiki/source-notes/` contains one source-backed note per source
   - `projects/<slug>/wiki/` contains synthesized, interlinked project knowledge
   - `projects/<slug>/wiki/index.md` is the generated knowledge home for the project wiki
   - `projects/<slug>/wiki/log.md` is the generated chronological record of ingests and major updates
   - `projects/<slug>/wiki/connections/` contains durable bridge notes for typed conceptual relations, tensions, analogies, and mechanism transfers
   - `projects/<slug>/work/` contains active manuscript and draft material
   - `projects/<slug>/outputs/` contains generated reports, slides, figures, and answers

3. Provenance is mandatory.
   - Every source note must point back to the archived source path
   - Every wiki page should cite the source notes it depends on
   - Do not present speculative claims as established facts

4. Internal links are mandatory.
   - Use Obsidian wikilinks for internal note-to-note connections
   - Prefer wikilinks over absolute markdown links for files that live inside the vault
   - Every source note should link to the concept pages, project surface, or draft pages it affects
   - Every concept page should link back to its supporting source notes and any active draft or project page it informs
   - `PROJECT.md` and `wiki/index.md` should link to the notes that currently matter most
   - `wiki/index.md` should explain how to enter the project knowledge graph, not merely list files
   - If a new durable note has no useful inbound or outbound links, treat that as unfinished work

5. Promotion is selective.
   - Not every extracted note belongs in a project wiki
   - Promote only material that is reusable, well-supported, or structurally important
   - Promote meetings and transcripts only when they change project state, support boundaries, concept structure, or the next-meeting agenda

6. Tags stay narrow.
   - Tags are for note type, status, work-package, or other coarse filters
   - Use links for conceptual structure
   - Do not turn tags into a second ontology

7. Preserve uncertainty.
   - Put conflicts, weak evidence, and unresolved questions in the relevant wiki note or output
   - Mark contested or incomplete claims explicitly
   - In source notes and concept pages, separate what a source supports, partially supports, and does not support
   - In connection notes, separate what a bridge supports from what it merely suggests, and name the most tempting overclaim

8. One project first.
   - Start by identifying the target project
   - Read `CONSTITUTION.md` if present, then root `AGENTS.md`, then `projects/<slug>/AGENTS.md` and `projects/<slug>/WORKSPACE.md`
   - For synthesis or lint work, also read `projects/<slug>/wiki/index.md` before drilling into deeper notes

9. Automations should stay narrow.
   - Good automations scaffold files, gather context, or refresh lightweight digests
   - Bad automations perform broad autonomous rewrites
   - Document new automation patterns in `docs/automation-patterns.md`

10. Source backlogs need campaigns, not indiscriminate batch ingest.
   - When a project has a large source backlog, create or update a campaign note in `projects/<slug>/wiki/queries/`
   - A campaign note should name the question, prioritize sources, and classify candidates as next, later, drop, or already covered
   - Use `templates/source-campaign.md` for new source campaigns
   - Ingest the next source only unless the human explicitly asks for a batch

11. Root inboxes are temporary.
   - The repository root is for shared control files, docs, scripts, templates, schemas, and `projects/`
   - Triage valuable root-level captures into the correct project workspace
   - Do not let root notes become a parallel knowledge system

## Directory Contract

- `CONSTITUTION.md`: human context, priorities, working style, and current constraints
- `projects/<slug>/PROJECT.md`: single control surface for aim, argument, reconciliation, and next moves
- `projects/<slug>/raw/`: all project inputs
- `projects/<slug>/raw/commonplace/`: rough daily observations, voice dumps, questions, and partial thoughts
- `projects/<slug>/raw/sources/`: raw sources such as papers, articles, clips, datasets, and repo snapshots
- `projects/<slug>/raw/assets/`: related local images and visual assets
- `projects/<slug>/wiki/source-notes/`: one markdown note per source
- `projects/<slug>/wiki/index.md`: curated knowledge home for navigating the project wiki
- `projects/<slug>/wiki/log.md`: chronological record of ingests, queries, and meaningful maintenance passes
- `projects/<slug>/wiki/concepts/`: synthesized concept pages for the project
- `projects/<slug>/wiki/queries/`: saved answers, research outputs, and source campaign notes
- `projects/<slug>/wiki/connections/`: typed relation notes for high-signal bridges, tensions, analogies, and mechanism transfers
- `projects/<slug>/work/`: manuscript drafts, paper outlines, figures-in-progress, and other active writing
- `projects/<slug>/outputs/`: generated reports, slides, figures, and other artifacts
- `projects/<slug>/outputs/human-attention/BOARD.md`: human-facing review board for generated artifacts that should compete for attention
- `projects/<slug>/.cache/`: hidden processing artifacts
- `templates/`: shared note templates
- `schemas/`: shared schema and organizational rules

## Expected Workflow

1. Keep `CONSTITUTION.md` current enough that an agent can orient to your priorities.
2. Choose a project under `projects/`.
3. Read `projects/<slug>/PROJECT.md` before substantive intake or synthesis work.
4. For synthesis or lint work, read `projects/<slug>/wiki/index.md` as the content-side starting surface.
5. Capture rough daily commonplace material in `projects/<slug>/raw/commonplace/`.
6. Drop new source material into `projects/<slug>/raw/sources/`.
7. If the source backlog is large, update the relevant source campaign note before ingesting more.
8. Draft one source note in `projects/<slug>/wiki/source-notes/`.
9. Read the source, discuss key takeaways with the human when useful, and replace the draft with a real source note.
10. Update `projects/<slug>/PROJECT.md` with the changed project state, open tensions, and next moves.
11. Update `projects/<slug>/wiki/index.md` and `projects/<slug>/wiki/log.md`.
12. Update any concept or query pages the source should change, and link them back to the source note.
13. Create or update connection notes when a relation between ideas becomes load-bearing for reasoning or drafting.
14. For promoted meetings or transcripts, preserve the original meeting-system link when available, update only the affected project surfaces, and return live action items to the live task system when appropriate.
15. Reconcile active drafts in `projects/<slug>/work/` against the updated source base when relevant.
16. Write answers, slides, figures, and reports into `projects/<slug>/outputs/`.
17. When a generated artifact is meant for the human's review or decision, put it in `projects/<slug>/outputs/human-attention/`, write it human-first, put agent/provenance notes at the bottom, and update that folder's `BOARD.md`.

## Ingest Default

The default ingest mode is one source at a time.

When asked to ingest a source, agents should usually:
- process the newest source only
- summarize it concretely
- surface key takeaways for review
- state what the source supports, partially supports, and does not support
- update `PROJECT.md`
- update `wiki/index.md` and `wiki/log.md`
- update all clearly affected wiki pages
- flag anything that the active draft in `work/` still fails to support or reflect
- keep the human involved before large batch expansion

## Source Note Minimum Standard

Each source note should capture:
- title
- authors
- year
- source path
- document type
- short abstract or summary
- key claims
- methods or approach
- notable evidence
- support boundary
- draft implications
- open questions
- candidate links to existing notes

## Linking And Tags Rule

- Prefer wikilinks for all internal note links:
  - `[[projects/<slug>/PROJECT]]`
  - `[[projects/<slug>/wiki/source-notes/<note-name>]]`
  - `[[projects/<slug>/wiki/concepts/<concept-name>]]`
  - `[[projects/<slug>/work/<draft-name>]]`
- Keep markdown links for:
  - external URLs
  - raw binary assets
  - source paths quoted as provenance
- Minimum graph standard:
  - source notes should usually contain at least `2` internal links
  - concept pages should link to at least `1` supporting source note and `1` related project or draft note
  - connection notes should link to their source-side and target-side notes, plus any affected claim ledger, query, or draft page
  - `wiki/index.md` should surface the current high-signal notes, explain what the project is about, and point to the best next reading path
- Minimum tag standard:
  - every durable note should have a note-type tag such as `source-note`, `concept`, or `query`
  - add work-package tags like `wp1`, `wp2`, or `wp3` only when they genuinely help filtering
  - avoid large conceptual tag lists when a few wikilinks would be clearer

## Editing Guidance

- Prefer small, reversible changes
- Keep filenames stable once referenced
- Use descriptive markdown titles and wikilinks
- Avoid creating duplicate concepts when an existing page can be extended
- Treat `.legacy/` as parked migration material, not the place for new work
