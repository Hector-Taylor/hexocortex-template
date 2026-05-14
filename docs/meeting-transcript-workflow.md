# Meeting Transcript Workflow

Use this when meetings, meeting transcripts, AI chat summaries, or voice notes may need to become durable project memory.

The goal is not to mirror a live meeting or task system into Hexocortex. The goal is to promote only the parts of a meeting that change project state, source support, concept structure, or the next meeting agenda.

## Division Of Labor

The live meeting or task system owns live meeting work:

- calendar meetings
- raw transcripts
- rough notes
- live action items
- reminders
- people and relationship context

Hexocortex owns durable project memory:

- meeting summaries that change project state
- support boundaries and decision records
- source notes when expert testimony becomes evidence
- updates to project hubs, concept pages, and active drafts
- high-signal connection notes
- next-meeting agenda surfaces

Avoid maintaining the same full meeting record in both systems. Preserve the original meeting-system link as provenance and promote the minimum useful markdown artifact.

## Promotion Test

Promote a meeting into Hexocortex when at least one is true:

- it changes an experiment, analysis, protocol, or implementation decision
- it clarifies what a collaborator does or does not support
- it adds a concrete resource dependency, follow-up ask, or scheduling constraint
- it identifies a claim that should be strengthened, weakened, or made more careful
- it creates a load-bearing relation between concepts, methods, tasks, or work packages
- it sets the agenda for an imminent high-stakes meeting or pilot

Do not promote a transcript only because it mentions a project keyword. Leave ordinary meeting chatter, personal logistics, and low-stakes reminders in the live meeting or task system.

## Promotion Ladder

Choose the smallest artifact that preserves the useful state change:

1. Live task only:
   use when the meeting creates an action but no durable project claim.
2. Meeting promotion note in `projects/<slug>/outputs/`:
   use when the meeting changes decisions, design state, collaborator context, or next agenda.
3. Human-attention artifact in `projects/<slug>/outputs/human-attention/`:
   use when the human should review a synthesis, decision table, next-meeting agenda, or risky interpretation.
4. Source note in `projects/<slug>/wiki/source-notes/`:
   use when the meeting functions as a source of expert evidence or citable project rationale.
5. Query or campaign update in `projects/<slug>/wiki/queries/`:
   use when the meeting updates an open question, source queue, protocol cockpit, or decision ledger.
6. Connection note in `projects/<slug>/wiki/connections/`:
   use when the meeting makes a bridge, tension, analogy, or method transfer important enough that a backlink is insufficient.

## Required Fields For A Promoted Meeting

Every promoted meeting note should include:

- meeting-system ID and link, when available
- meeting date
- participants when known
- project and work-package scope
- one-sentence crux
- decisions or strong recommendations
- what the meeting supports
- what the meeting only partially supports
- what it does not settle
- action items and owners when known
- affected project surfaces
- candidate concept or connection links
- next-meeting agenda if follow-up is expected

Use `templates/meeting-promotion-note.md` for new notes.

## Next-Meeting Agenda Flow

When a transcript creates a follow-up meeting, write the next agenda from the promoted note rather than from the raw transcript.

The agenda should contain:

- current agreed state
- decisions to confirm
- open technical or conceptual questions
- concrete resource asks
- risky assumptions to test
- decisions that should not be reopened unless new evidence appears
- follow-up owner and timing

If the next meeting is imminent or high-stakes, put the agenda under `projects/<slug>/outputs/human-attention/` and link it from the project control surface if it affects current next moves.

## Connection Pass

After promotion, run a short connection pass:

- Does the transcript constrain an existing concept page?
- Does it create a mechanism or method transfer?
- Does it expose a dangerous but tempting overclaim?
- Does it change how a draft or protocol should phrase a claim?
- Is a normal wikilink enough, or does the relation need its own connection note?

Create a connection note only when the relation itself needs explanation. Use normal wikilinks for ordinary relatedness.

## Completion Checklist

- raw transcript stays in the live meeting or task system
- promoted note links back to the original meeting record
- project surfaces link to the promoted note when it changes current state
- `wiki/log.md` records the promotion when it is meaningful
- affected hubs, concepts, queries, ledgers, or drafts are updated
- action items that belong in live execution are returned to the live task system
- connection notes are created only for load-bearing relations
