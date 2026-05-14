# Project Boundary Governance

This note keeps Hexocortex from turning into one giant undifferentiated vault as more projects are added.

## Core Rule

Projects are for deliverables and workflows.

Concepts are for reusable knowledge.

Sources are canonical within the project that needs them first, and cross-project reuse should happen by wikilink before duplication.

## When To Create A New Project

Create a new `projects/<slug>/` workspace only when at least two of these are true:

- there is a distinct deliverable, such as a thesis, paper, study, deck, or tool
- there is a distinct collaborator or audience
- there is a distinct cadence, workflow, or review process
- the work needs its own `PROJECT.md` cockpit to avoid confusing another project
- the source base will be read differently enough that project-local source notes or claim ledgers are useful

Do not create a new project only because a topic is interesting.

## When To Keep Work Inside An Existing Project

Keep work inside the current project when:

- the output is just a section, source campaign, figure, or analysis for that project
- the same `PROJECT.md` cockpit can still govern the work clearly
- the sources and claims are already being maintained there
- a new project would only rename existing concepts without adding a real workflow boundary

Use `wiki/queries/` for large questions inside a project before creating a sibling project.

## Cross-Project Reuse Rules

Default to linking, not copying.

- If a source note already exists in another project, link to it first.
- Duplicate a source note only when the new project needs a materially different reading, support boundary, or draft implication.
- If a concept exists elsewhere, link to it first.
- Create a project-local concept page only when the project needs a different operational version.
- When a relation becomes load-bearing, create or update a connection note under `wiki/connections/`.

## Overlap Triage

When two projects overlap, classify the relation:

- `shared-source`:
  both projects need the same paper, but one source note can currently serve both
- `different-reading`:
  both projects need the same paper, but the support boundary differs enough to justify a second source note
- `shared-concept`:
  one concept page can serve as the canonical explanation, with project-local links
- `project-specific-concept`:
  the concept needs a different operational definition in the new project
- `deliverable-overlap`:
  two drafts may share claims or prose and need a connection note before rewriting

Do not leave overlap implicit.

## Project Health Signals

A project is healthy when:

- `PROJECT.md` names the current aim, argument spine, next move, and support boundary
- `wiki/index.md` explains where to enter the knowledge graph, not just what files exist
- source notes are linked to concepts, drafts, or queries
- active drafts point back to claim ledgers, source notes, or concept pages
- raw-source backlogs are handled by source campaigns, not indiscriminate ingest
- outputs meant for the human's review live in `outputs/human-attention/`
- `wiki/log.md` records meaningful ingests, synthesis passes, and drift repairs

A project is drifting when:

- its `PROJECT.md` no longer describes what agents are actually doing
- it accumulates raw sources without a campaign
- it duplicates another project's concepts without a connection note
- it has no next move
- agents need to read several unrelated projects before making a small edit

## Completion Checks For Boundary Work

For a single project:

```bash
./scripts/project-health-check.sh <slug>
./scripts/link-health-check.sh <slug> --summary
./scripts/source-intake-queue.sh <slug>
```

For cross-project governance:

- run the checks above for each active project
- inspect raw backlog and draft-only source notes
- update the relevant project cockpits, not a root-level parallel cockpit
- add connection notes only when a cross-project bridge changes reasoning or drafting

## Example Project Roles

Use separate projects only when they have different operating needs.

- `projects/lab-program/`
  - broad program canopy
  - durable home for reusable infrastructure, long-horizon questions, and cross-output context
- `projects/article-draft/`
  - bounded manuscript workspace
  - owns source campaigns, claim discipline, and draft reconciliation for one article
- `projects/collaboration-name/`
  - bounded collaboration workspace
  - owns collaborator-specific meeting notes, outputs, and next-action tracking
