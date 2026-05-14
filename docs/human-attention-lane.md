# Human Review Lane

This pattern is for legible artifacts that should be easy for the human to find after agents have done a lot of background work.

It is not an inbox for raw material. It is an outbox for agent-prepared artifacts that are ready for human review, decision, or use.

## Default Location

Use a project-local folder:

`projects/<slug>/outputs/human-attention/`

This keeps human-facing artifacts near the project that produced them without polluting the vault root.

Each project review lane should have:

- `README.md`
  One-sentence purpose and link to the board.
- `BOARD.md`
  The maintained human-facing review board.

Agents should update `BOARD.md`, not just append another file.

## Board Sections

Use these sections in `BOARD.md`:

- `Read Now`
  Artifacts the human should probably open soon.
- `Decision Needed`
  Artifacts asking for approval, rejection, prioritization, or a concrete choice.
- `Reference Shelf`
  Useful artifacts that should stay findable but are not urgent.
- `Superseded Or Parked`
  Artifacts that should not compete for attention anymore.
- `Agent Notes`
  Maintenance notes, source-routing notes, or board update instructions.

## What Belongs Here

Good candidates:

- paper status reports
- decision memos
- review packets
- reading or source-priority briefs
- merge recommendations
- "what changed and what should the human inspect?" summaries
- human-facing digests of long agent work

Poor candidates:

- raw sources
- extraction caches
- internal lint scaffolds
- every generated report
- scratch notes that are not ready for human review

## File Naming

Use:

`clear-human-title--YYYY-MM-DD.md`

Examples:

- `paper-status-and-next-moves--2026-04-27.md`
- `source-priority-decision-memo--2026-04-27.md`
- `draft-merge-readiness-review--2026-04-27.md`

## Minimum Standard

Each artifact should include:

- `Why Read This`
- `Bottom Line`
- `Decision Or Use`
- `What Changed`
- `Open Questions`
- `Recommended Next Move`

Put agent and provenance material at the bottom under:

- `Agent Notes`
- `Sources And Provenance`
- `Maintenance`

Use links generously, but keep the report readable as a standalone object.

## Maintenance

Each project can have:

- `outputs/human-attention/README.md`
  Explains what the lane is for and links to the board.
- `outputs/human-attention/BOARD.md`
  Lists what is current, pending, reference, or parked.

When adding a new human-facing artifact:

1. create the artifact in `outputs/human-attention/`
2. write it human-first, with agent/provenance notes at the bottom
3. update `outputs/human-attention/BOARD.md`
4. update `outputs/human-attention/README.md` only if the lane purpose or first link changes
5. link it from `PROJECT.md` if it affects current next moves
6. add a short `wiki/log.md` entry if it records a meaningful project state change

## Design Rule

The attention lane should reduce friction for the human.

If the artifact requires reading several agent-control files before it makes sense, rewrite it.
