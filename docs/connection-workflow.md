# Connection Workflow

This workflow helps agents build better conceptual links without turning the vault into an overbuilt ontology.

Use it when an ingest, synthesis pass, manuscript revision, or question reveals a meaningful relation between existing notes.

## Goal

Connections should make reasoning easier.

A good connection note says:
- which ideas are connected
- how they are connected
- how strong the connection is
- what the connection helps explain
- what it does not justify
- where the draft or project should change

## When To Create A Connection Note

Create a connection note when at least one is true:

- two source-backed concepts share a mechanism
- one source constrains, sharpens, or weakens a manuscript claim
- an analogy is promising but could become an overclaim
- a method from one domain may transfer to another
- a recurring pattern appears across projects or source clusters
- a draft section depends on a bridge that should be made explicit

Do not create a connection note for every ordinary backlink. Use normal wikilinks for simple relatedness.

## Relation Types

Use a small typed vocabulary:

- `supports`
- `partially-supports`
- `constrains`
- `contradicts`
- `generalizes`
- `specializes`
- `analogizes`
- `mechanism-transfer`
- `method-transfer`
- `same-pattern`
- `dangerous-rhyme`
- `draft-opportunity`
- `needs-source`

Multiple relation types are allowed, but a connection note should have one main relation.

## Strength Levels

Use plain strength labels:

- `strong`: direct source-backed relation
- `medium`: plausible synthesis from multiple supported notes
- `weak`: speculative or under-sourced but worth tracking
- `dangerous`: tempting, useful, and likely to overclaim unless constrained

Strength is about evidential confidence, not importance.

## Connection Pass Questions

After a source ingest or draft synthesis, ask:

- What existing claim does this support?
- What existing claim does this constrain?
- What mechanism transfers from one note to another?
- What analogy is tempting but dangerous?
- What tension became clearer?
- What draft paragraph should change?
- What new source would strengthen or falsify the bridge?

## Where Connection Notes Live

Project-local connection notes live in:

`projects/<slug>/wiki/connections/`

Each project should have:

- `projects/<slug>/wiki/connections/index.md`
  living atlas of high-signal relations
- one note per durable bridge, tension, or analogy

Use `templates/connection-note.md` for new notes.

## Maintenance Rule

When a connection note becomes important:

- link it from `PROJECT.md` if it affects current next moves
- link it from `wiki/index.md` if it changes the main reading path
- link it from relevant concept, query, source-note, or draft pages
- append a short event to `wiki/log.md`

When a connection becomes stale, mark it `deprecated`, explain why, and link to the better note.

## Draft Discipline

Connection notes are allowed to be creative, but manuscript claims are not allowed to hide behind creativity.

For every draft-facing connection, include:

- what the bridge supports
- what it only suggests
- the most tempting overclaim
- how the manuscript should phrase the claim safely

