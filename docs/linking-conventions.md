# Linking Conventions

This note defines the lightweight Obsidian linking standard for the hexocortex.

## Goal

Use links as the main connective tissue of the knowledge web.

That means:
- links carry conceptual structure
- tags carry coarse filtering
- index and project surfaces route attention

## Default Rule

For internal vault notes, prefer Obsidian wikilinks.

Use:
- `[[projects/<slug>/PROJECT]]`
- `[[projects/<slug>/wiki/source-notes/<note-name>]]`
- `[[projects/<slug>/wiki/concepts/<concept-name>]]`
- `[[projects/<slug>/wiki/connections/<connection-name>]]`
- `[[projects/<slug>/wiki/queries/<query-name>]]`
- `[[projects/<slug>/work/<draft-name>]]`

Keep markdown links for:
- external URLs
- raw binary files
- explicit provenance paths quoted as paths

## Minimum Link Standard

### Source notes

Source notes should usually link to:
- at least one concept page
- and at least one project or draft page when relevant

This is the minimum needed for backlinks to become useful.

### Concept pages

Concept pages should usually link to:
- at least one supporting source note
- at least one related project or draft page
- any clearly related concept pages

### Source campaign notes

Source campaigns in `wiki/queries/` should usually link to:
- the project cockpit
- the draft gap or query they are meant to resolve
- source notes already covering part of the question
- active drafts affected by the campaign

### Connection notes

Connection notes in `wiki/connections/` should usually link to:
- the source-side concept or source notes
- the target-side concept or source notes
- any affected query page, claim ledger, citation map, or active draft
- the project's connection atlas at `wiki/connections/index.md`

Use connection notes only when the relation itself needs explanation.
For simple relatedness, use normal wikilinks.

### `PROJECT.md`

`PROJECT.md` should link to:
- the current key source notes
- the current key concept pages
- the active drafts

### `wiki/index.md`

`wiki/index.md` should be the project's curated knowledge home.

It should usually tell a future reader:
- what the project is about
- what is currently well-supported
- what is still open or weakly supported
- where to read next

It should not be:
- a dump of every file
- a dead stub
- a prose note with no routes into the graph
- a bare index that forgets the current argument shape

### `wiki/connections/index.md`

`wiki/connections/index.md` should surface the current high-signal bridges, tensions, analogies, and mechanism transfers when a project has enough synthesis to need one.

It should not become a duplicate concept index.

## Tag Standard

Tags should stay sparse.

Use them for:
- note type: `source-note`, `concept`, `query`
- source campaign status: `source-campaign`
- status: `draft`, `working`, `core`
- work package: `wp1`, `wp2`, `wp3`

Do not use large tag clouds to represent conceptual structure that would be clearer as links.

## Why This Matters In Obsidian

Obsidian backlinks become useful only when note-to-note links are maintained consistently.

The practical payoff is:
- the backlinks pane starts surfacing real related notes
- graph view becomes less decorative and more informative
- unlinked-mention cleanup becomes a real maintenance task
- future agents can navigate the wiki faster by following the existing graph

## Working Principle

If a durable note has no meaningful inbound or outbound links, it is probably not integrated yet.
