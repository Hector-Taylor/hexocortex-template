# Agent Tutorial: Intake

## Goal

Turn a raw source file into a manageable project artifact set.

## Inputs

- a chosen project
- a source file path
- optionally related commonplace notes

## Procedure

1. Confirm the project.
2. If the raw source queue is large, create or update a source campaign in `wiki/queries/` and choose the single next source.
3. Run `./scripts/intake-source.sh <project-slug> <path-to-file>` if intake scaffolding has not already been done.
4. Read the resulting source note stub.
5. If extraction is unavailable, work from visible metadata, filename, and user guidance without inventing claims.
6. Record uncertainties explicitly.
7. State what the source supports, partially supports, and does not support.

## Output

- raw source file copied into the workspace
- metadata stub
- extraction placeholder
- draft source note ready for further processing
- source campaign update when the source came from a larger backlog
