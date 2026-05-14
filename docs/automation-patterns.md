# Automation Patterns

This note describes lightweight automations that fit the simplified hexocortex model.

## Goal

Use automation to prepare work for Codex, not to replace Codex.

That means:
- scripts should gather context
- scripts should create or refresh lightweight scaffolds
- Codex should still do the interpretation and synthesis

## Best First Automation

The most useful automation right now is a daily project-and-wiki reconciliation pass.

The pattern is:
1. collect what changed today
2. prepare a small daily brief
3. use Codex to refresh `PROJECT.md`, `wiki/index.md`, `wiki/log.md`, draft reconciliation, and the internal wiki link graph around changed notes

## Daily Bounty Verification

Use:

```bash
./scripts/daily-bounty-brief.sh <project-slug>
```

This creates:

`projects/<slug>/outputs/daily-briefs/YYYY-MM-DD.md`

The brief contains:
- files changed today in `raw/`
- files changed today in `wiki/`
- files changed today in `work/`
- files changed today in `outputs/`
- a suggested Codex prompt for refreshing:
  - `PROJECT.md`
  - `wiki/index.md`
  - `wiki/log.md`
  - any active drafts in `work/`

## Why This Is The Right Level

It is lightweight because:
- the script does not try to think
- it does not invent priorities
- it only prepares context

Codex still does the actual synthesis.

## Daily Link Hygiene

The daily refresh should also maintain lightweight note-graph hygiene.

That means:
- changed source notes should link to the concept pages, project surface, or drafts they affect
- changed concept pages should link back to supporting source notes
- `wiki/index.md` should reflect the current high-signal notes and remain a useful project homepage rather than collapsing into a stub
- tags should stay sparse and coarse

This is a good automation target because it is bounded and reviewable.
It is not a license for broad autonomous ontology-building.

If you want a standalone graph check, use:

```bash
./scripts/link-health-check.sh <project-slug>
```

This reports:
- notes with zero outbound wikilinks
- notes with zero inbound links from the project graph
- source notes that are still barely attached
- concept pages that are not yet rooted in source notes
- connection notes that are not yet attached to enough source-side, target-side, or draft/project surfaces

## End-To-End Daily Refresh

If you want the digest refresh itself to run through Codex, use:

```bash
./scripts/refresh-project-digests.sh <project-slug>
```

This does two things:
1. creates the daily brief
2. invokes `codex exec` to refresh `PROJECT.md`, the wiki entry surfaces, and check active drafts in `work/`

If you only want the brief, use:

```bash
./scripts/refresh-project-digests.sh --brief-only <project-slug>
```

## Root Inbox Triage

Use this when the human wants to drop unsorted papers, website captures, notes, or
clippings into one loose capture lane and have Codex route them into the right
project before any source-note work begins.

Drop files into:

```bash
General_Inbox/
```

or:

```bash
Clippings/
```

Then run:

```bash
./scripts/triage-root-inbox.sh
```

This creates a mechanical brief under:

```bash
.cache/root-inbox-triage/
```

Then Codex classifies each item against the active projects and creates project
inbox cards under:

```bash
projects/<slug>/raw/inbox/
```

When the route is clear, the original file is moved into the primary project's
pre-intake item lane:

```bash
projects/<slug>/raw/inbox/items/
```

If a source plausibly belongs to multiple projects, the automation chooses one
primary owner for the original file and creates additional project inbox cards
that point back to the canonical item. This keeps overlap explicit without
duplicating source files before a project actually needs a different reading.

To prepare the context without invoking Codex:

```bash
./scripts/triage-root-inbox.sh --brief-only
```

To inspect pending cards and parked items:

```bash
./scripts/project-inbox-queue.sh --all
./scripts/project-inbox-queue.sh <project-slug>
```

When processing an item, start from the card and ingest one source at a time:

```bash
./scripts/intake-source.sh --move <project-slug> projects/<slug>/raw/inbox/items/<file>
```

This pattern is intentionally conservative:
- root inboxes are temporary drop zones
- project inboxes are pre-intake queues, not durable knowledge
- no source notes or wiki pages are created during routing
- ambiguous items get a review card instead of being silently forced into a project
- multi-project relevance is represented by cards and links before duplication

## Automated Lint Reports

If you want a single command that gathers the mechanical checks and then asks
Codex to write a semantic lint report, use:

```bash
./scripts/run-project-lint.sh <project-slug>
```

This creates a report in:

`projects/<slug>/outputs/lint-reports/YYYY-MM-DD--HHMMSS.md`

The report includes:
- intake coverage status
- graph-health status
- project-health output
- agent-written semantic findings
- open questions or assumptions
- recommended next actions

If you only want the mechanical scaffold without invoking Codex, use:

```bash
./scripts/run-project-lint.sh --report-only <project-slug>
```

This is the right automation level for linting because:
- the scripts gather evidence
- Codex interprets that evidence
- the result is a reviewable report rather than silent rewrites

## Project Boundary Health Checks

Use this when adding a new project or when several projects start to overlap.

For each active project, run:

```bash
./scripts/project-health-check.sh <project-slug>
./scripts/link-health-check.sh <project-slug> --summary
./scripts/source-intake-queue.sh <project-slug>
```

Then interpret the results against `docs/project-boundary-governance.md`.

This check should answer:
- does each project still have a distinct deliverable or workflow?
- does each `PROJECT.md` name a current next move?
- are raw-source backlogs controlled by campaigns?
- are source notes attached to the graph?
- is overlap handled through links or connection notes rather than duplication?

This is deliberately not a merge script. If projects overlap, decide whether to link, create a connection note, or archive a project in a separate reviewable pass.

If you also want delivery, use:

```bash
zsh scripts/run-and-deliver-project-lint.sh <project-slug>
```

By default this:
- runs the lint automation
- writes the report into `projects/<slug>/outputs/lint-reports/`
- sends a local macOS notification with the top finding

If you want Apple Mail delivery too, pass:

```bash
zsh scripts/run-and-deliver-project-lint.sh --email you@example.com <project-slug>
```

That path assumes Apple Mail is configured on the machine.

Generated launchd plists and logs are machine-local artifacts.
The workflow is documented here and implemented in scripts; rendered files under `automations/launchd/` should normally stay out of git.

## How To Run It Daily

### Manual

Run it at the end of the day:

```bash
./scripts/daily-bounty-brief.sh example-project
```

Then paste the generated prompt into Codex.

### Scheduled

If you want daily automation on macOS, render a launchd file with:

```bash
./scripts/render-daily-refresh-plist.sh example-project 18 0
```

This writes a plist into:

`automations/launchd/com.hexocortex.daily-refresh.example-project.plist`

To install and load it, use:

```bash
./scripts/install-daily-refresh-launchd.sh example-project 18 0
```

That will schedule:

```bash
./scripts/refresh-project-digests.sh example-project
```

every day at 18:00 local time, and also run it once when the job is loaded.

Logs land in:
- `automations/launchd/<project>.stdout.log`
- `automations/launchd/<project>.stderr.log`

### Scheduled Lint Delivery

If you want a morning lint report delivered automatically, render a launchd file with:

```bash
zsh scripts/render-daily-lint-plist.sh example-project 7 30
```

To install and load it:

```bash
zsh scripts/install-daily-lint-launchd.sh example-project 7 30
```

This schedules:

```bash
zsh scripts/run-and-deliver-project-lint.sh example-project
```

every day at `07:30` local time, and also runs it once when the job is loaded.

If you want Mail delivery as well:

```bash
zsh scripts/install-daily-lint-launchd.sh example-project 7 30 --email you@example.com
```

## Draft Claim Reconciliation

Use this before substantial manuscript revision:

```bash
./scripts/reconcile-draft-claims.sh <project-slug>
```

This checks the project-local claim ledger at:

`projects/<slug>/work/claim-ledger.md`

against the active draft, defaulting to:

`projects/<slug>/work/active-draft.md`

The report includes:
- status counts for supported, partially supported, programmatic, and unsupported claims
- programmatic or unsupported claims that need special care
- claim IDs not yet referenced in the draft
- risky draft markers such as `need`, `similar to`, `precision tool`, `closed-loop`, `biomarker`, and `sensitized window`
- source-note wikilinks used by the ledger and draft

This is the right automation level because the script does not decide whether a claim is true. It only gathers the friction points so Codex and the human can revise the argument with the support boundary visible.

## Zotero Source Matching

Use this when the Zotero MCP or local HTTP API is not available but the local Zotero database is present:

```bash
./scripts/zotero-source-match.py <project-slug> --output projects/<slug>/outputs/reports/YYYY-MM-DD--zotero-source-match.md
```

This reads `~/Zotero/zotero.sqlite` by default in read-only mode, scans the active project draft and source notes, and reports candidate Zotero item keys using URL, DOI, PMID, PMC ID, and title-overlap matching.

This is a triage tool, not a citation authority. Use it to build or update `projects/<slug>/work/citation-map.md`, then verify the Zotero items before replacing manuscript citations.

Lint logs land in:
- `automations/launchd/<project>.lint.stdout.log`
- `automations/launchd/<project>.lint.stderr.log`

## Good Automation Candidates

- daily brief generation
- source intake scaffolding
- commonplace note creation
- changed-file summaries
- wiki health-check reports
- link-health reports
- semantic lint reports
- small human-attention briefs that surface claim gaps, citation gaps, and connection prompts for review

## Bad Automation Candidates

- broad autonomous wiki rewrites without review
- ontology expansion without evidence
- scheduled changes that bypass human oversight

## Recommended Daily Loop

1. Add raw thoughts or sources during the day.
2. Run `refresh-project-digests.sh`.
3. Review the changes to `PROJECT.md` and any flagged draft reconciliation points.

That gives you a single update surface without making the system feel heavyweight.
