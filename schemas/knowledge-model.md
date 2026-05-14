# Knowledge Model

## Layers

### 1. Raw Sources

Raw sources are immutable artifacts:
- PDFs
- web captures
- exported notes
- transcripts

These live inside a project corpus and outside the synthesized knowledge layer.

### 2. Daily Commonplace

Daily commonplace entries are rough, high-context captures of your own thinking.

Properties:
- fast to write
- voice-transcript friendly
- intentionally messy
- should preserve uncertainty, hesitation, and partial ideas
- live in `projects/<slug>/raw/commonplace/`

### 3. Source Notes

Source notes are the first markdown representation of a single source.

Properties:
- one note per source
- source-backed
- includes metadata and extraction paths
- may include tentative interpretation

### 4. Project Surface

`PROJECT.md` is the single control surface for a project.

Properties:
- defines the project aim and target outputs
- holds the current argument spine
- tracks source priorities and open questions
- records what still needs to be reconciled between sources, wiki, and active drafts
- should stay concise enough to review in one sitting

### 5. Wiki Pages

Wiki pages are compiled project knowledge artifacts built from one or more source notes.

Properties:
- concept-centric
- reusable inside the project and potentially beyond it
- heavily linked
- revised over time
- `wiki/index.md` is the project's curated knowledge home
- `wiki/index.md` should tell a future reader what the project is about, what is currently well-supported, what remains open, and where to drill down next
- `wiki/log.md` is the append-oriented chronological record of what changed and why
- `wiki/concepts/` should be used for durable atomic notes and concept pages
- `wiki/queries/` should hold saved answers, active research questions, and source campaign notes
- `wiki/connections/` should hold typed bridge notes for high-signal conceptual relations, tensions, analogies, and mechanism transfers
- should connect to each other with Obsidian wikilinks, not only live as isolated files

### Source Campaigns

Source campaigns are lightweight query notes for managing a source backlog around one question or draft gap.

Properties:
- live in `projects/<slug>/wiki/queries/`
- name the question or claim being tested
- classify sources as `next`, `later`, `drop`, or `already covered`
- prevent raw source bundles from turning into passive backlog
- should be updated after each source ingest

Use campaigns when the raw source queue is larger than the current session can responsibly process.

### Connection Notes

Connection notes are durable relation records.

Properties:
- live in `projects/<slug>/wiki/connections/`
- explain how two or more source-backed ideas relate
- use a small relation vocabulary such as `supports`, `constrains`, `analogizes`, `mechanism-transfer`, `dangerous-rhyme`, or `draft-opportunity`
- include a strength label and support boundary
- name the dangerous overclaim when the connection is tempting but not yet established
- link back to source notes, concept pages, queries, drafts, and claim ledgers affected by the bridge

Use connection notes when the relation itself is important enough to reason about.
Do not use them for ordinary "also related" links.

### 6. Work Layer

`work/` contains active writing and draft material.

Properties:
- manuscript drafts belong here
- this layer can be messy and provisional
- it should be checked against the wiki and source base
- conflicts between `work/` and the source-backed wiki should be surfaced explicitly

### 7. Outputs

`outputs/` is where generated artifacts should go.

Properties:
- reports, slide decks, figures, and query results belong here
- useful outputs can be filed back into `wiki/`
- this is the easiest place to materialize answers instead of keeping them in chat

## Promotion Rule

Promote material from source notes into a project wiki only when at least one of these is true:
- it captures a reusable concept
- it resolves or frames an important question
- it links multiple sources together
- it becomes part of the local project ontology

## Linking Rule

The knowledge web should be maintained with internal wikilinks.

Use:
- wikilinks for note-to-note connections inside the vault
- tags for coarse filtering only

The minimum expectation is:
- each source note links to the concept pages, project surface, or drafts it affects
- each concept page links back to its supporting source notes
- `PROJECT.md` links to the currently active source notes, concept pages, and drafts
- `wiki/index.md` exposes the current entry points into the note graph and acts as the default content-side starting surface

If a durable note has no meaningful internal links, it is probably not fully integrated yet.

## Ingest Rule

The default ingest unit is one source at a time.

The intended loop is:
1. archive the source into `raw/sources/`
2. generate a draft source note
3. read the source and discuss key takeaways with the human when useful
4. state the support boundary: supported, partially supported, and not supported
5. replace the draft with a real source note
6. update `PROJECT.md`
7. update `wiki/index.md`
8. append an entry to `wiki/log.md`
9. update any relevant concept or query pages already affected by the source, and connect them with wikilinks
10. check whether anything in `work/` now needs to be revised, supported, or challenged

One source may touch many wiki pages.

That is expected when the edits are evidence-backed and structurally useful.

The default human-facing style is:
- ingest one source
- review the summaries and changed pages
- steer emphasis before moving on

Batch ingest is allowed, but it should be explicit.
When a batch exists, create or update a source campaign before processing more than one source.

## Git And Cache Rule

The tracked layer should normally be:
- project surfaces
- wiki source notes, concepts, queries, indexes, and logs
- work files
- durable outputs
- shared docs, scripts, templates, and schemas

The untracked or separately synced layer should normally be:
- raw source files
- extracted text and metadata caches
- machine-local launchd plists and logs
- temporary root inbox captures

## Review Rule

Send material to a note or output that explicitly marks uncertainty when:
- extraction quality is poor
- the claim is surprising and weakly supported
- two sources disagree
- the PDF appears malformed or incomplete
- a commonplace thread feels important but is still too ambiguous to promote

## Layout Rule

The repository has one shared layer and many project-local corpora.

Shared once:
- `scripts/`
- `templates/`
- `schemas/`
- `docs/`

Duplicated per project:
- `PROJECT.md`
- `raw/`
- `wiki/`
- `work/`
- `outputs/`
