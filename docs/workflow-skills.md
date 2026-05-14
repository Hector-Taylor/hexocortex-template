# Workflow Skills

These are repo-local operating skills for future agents.

They are not global Codex skills. Keep them here so the workflow stays visible inside the vault and can be revised with the rest of the project.

## 1. Project Bounding

Use this whenever a task touches project material.

- identify the target project before editing
- use `docs/agent-traversal-guide.md` as the quick route for project, mode, read stack, breadcrumbs, and completion checks
- read `CONSTITUTION.md`, root `AGENTS.md`, project `AGENTS.md`, project `PROJECT.md`, and project `WORKSPACE.md`
- for synthesis or lint work, read `wiki/index.md` before deeper notes
- avoid cross-project edits unless the task explicitly requires comparison or migration

## 2. Source Campaign Triage

Use this when a project has more raw sources than can be responsibly ingested one by one in the current session.

- create or update a campaign note under `projects/<slug>/wiki/queries/`
- name the question the source batch is meant to answer
- classify candidate sources as `next`, `later`, `drop`, or `already covered`
- ingest only the next source unless the human explicitly asks for a batch
- update the campaign note after each ingest so the queue stays honest

Use [templates/source-campaign.md](../templates/source-campaign.md) for new campaign notes.

## 3. Support Boundary Writing

Use this for every working source note and concept update.

- state what the source supports
- state what it does not support
- distinguish direct evidence from interpretation
- flag whether a draft claim is supported, partially supported, or still programmatic
- avoid promoting a claim just because it sounds useful for the manuscript

## 4. Connection Writing

Use this when a relation between ideas becomes important enough that a plain backlink is not enough.

- read `docs/connection-workflow.md`
- create or update a note in `projects/<slug>/wiki/connections/`
- use a typed relation such as `mechanism-transfer`, `constrains`, `dangerous-rhyme`, or `draft-opportunity`
- state the bridge, strength, mechanism, support boundary, dangerous overclaim, and draft implications
- link source-side notes, target-side notes, affected claims, and active drafts
- update the project's connection atlas at `wiki/connections/index.md`

## 5. Meeting Transcript Promotion

Use this when a meeting, transcript, AI chat summary, or voice note may need to become project memory.

- read `docs/meeting-transcript-workflow.md`
- leave the raw transcript in the live meeting or task system
- promote only meetings that change project state, support boundaries, connection structure, or a next-meeting agenda
- preserve the original ID and URL as provenance when available
- choose the smallest durable artifact: live task, meeting note, human-attention artifact, source note, query update, or connection note
- update `PROJECT.md`, `wiki/index.md`, `wiki/log.md`, and affected hubs only when the meeting changes current state
- put live execution tasks back into the live task system

Use [templates/meeting-promotion-note.md](../templates/meeting-promotion-note.md) for new meeting promotion notes.

## 6. Root Hygiene

Use this when files appear at the vault root.

- the root is for shared control surfaces, docs, scripts, templates, schemas, and project folders
- root inboxes are temporary capture lanes, not durable knowledge locations
- move valuable source material into `projects/<slug>/raw/sources/`
- move manuscript material into `projects/<slug>/work/`
- move obsolete scratch into `.trash/` or leave it ignored until the human decides

Do not let root notes become a parallel project system.

## 7. Git Hygiene

Use this before commits or pushes.

- check `git status --short`
- separate user or previous-agent changes from current-session changes
- commit only coherent units
- raw sources and extraction caches should stay out of git unless the human explicitly wants an exception
- source notes, concept pages, project surfaces, templates, scripts, and durable docs are the normal tracked layer

When the worktree is already dirty, prefer a scoped commit that stages only the files changed for the current task.

## 8. Human Attention Artifacts

Use this when heavy agent work produces something the human should be able to read without traversing the whole vault.

- read `docs/human-attention-lane.md`
- write the artifact to `projects/<slug>/outputs/human-attention/`
- update that folder's `README.md`
- link the artifact from `PROJECT.md` if it affects current decisions or next moves
- keep the artifact standalone enough that it can be read without opening every support file
