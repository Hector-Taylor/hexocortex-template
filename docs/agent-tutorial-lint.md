# Agent Tutorial: Lint

## Goal

Health-check a project corpus and propose the next highest-value cleanup.

## Inputs

- `./scripts/project-health-check.sh <project-slug>`
- the project’s raw, wiki, and outputs

## Procedure

1. Run the project health check if needed.
2. Look for missing source-note coverage, stale placeholders, orphan concept pages, and weakly supported claims.
3. Look for commonplace entries that should become atomic notes.
4. Suggest one small cleanup pass instead of a broad rewrite.

## Output

- concise health summary
- highest-value next action
- optional knowledge-work PR proposal
