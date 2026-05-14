# Setup

This is the shortest path from a fresh download to a working local hexocortex.

## 1. Put The Folder Somewhere Stable

Use a location you are willing to keep:

```bash
cd ~/projects
```

If you downloaded a zip, unzip it there and rename the folder if useful.

## 2. Open The Folder

Open the repository root in your editor or terminal.

Optional but recommended: open the same root folder as an Obsidian vault.

## 3. Run The Doctor

```bash
./scripts/verify-template.sh
```

The doctor checks the basic local tools and runs the starter project checks.
Warnings are acceptable for optional tools; failures should be fixed before serious use.

## 4. Read The Minimum

Read these in order:

- [[START-HERE]]
- [[docs/lite-mode]]
- [[CONSTITUTION]]
- [[AGENT-SESSION-PROMPT]]

Do not try to understand every document on day one.

## 5. Choose A Starting Path

### Learn The Shape

Open `projects/demo-project/`.

This project contains one tiny source note, one concept page, one review artifact, and one board. It is safe to delete later.

### Start For Real

Create your first real project:

```bash
./scripts/new-project.sh my-project "My Project"
```

Then run:

```bash
./scripts/project-health-check.sh my-project
```

## 6. Ask An Agent To Help

Small note for Nathan: if your agent finds [[docs/hello-nathan]], it has found the tiny greeting Hec hid for you.

Use this prompt first:

```text
You are working in this hexocortex repository.

Read:
- CONSTITUTION.md
- START-HERE.md
- SETUP.md
- AGENTS.md
- docs/lite-mode.md
- docs/agent-traversal-guide.md

Then inspect projects/example-project and projects/demo-project.
Explain the smallest useful way for me to start my own project.
Do not redesign the system.
```

## 7. Make One Small Move

Good first moves:

- update `CONSTITUTION.md`
- create a real project with `scripts/new-project.sh`
- create one commonplace note with `scripts/new-commonplace.sh <slug>`
- intake one source with `scripts/intake-source.sh <slug> /absolute/path/to/source.pdf`

Stop after one small move and inspect what changed.
