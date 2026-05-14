# Demo Project Workspace

## Purpose

Show the smallest complete project pattern:

- one project cockpit
- one human home
- one source note
- one concept page
- one wiki log
- one review board
- one human-facing output

## Working Model

- `raw/` holds source material and rough captures.
- `PROJECT.md` is the project control surface.
- `HOME.md` is the human re-entry page.
- `wiki/` is the compiled knowledge layer.
- `work/` holds drafts if the project needs them.
- `outputs/human-attention/BOARD.md` is the review board.

## Starter Prompt

```text
Work in projects/demo-project.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/demo-project/AGENTS.md
- projects/demo-project/PROJECT.md
- projects/demo-project/HOME.md
- projects/demo-project/WORKSPACE.md
- projects/demo-project/wiki/index.md

Mode: synthesis.

Explain how this demo project is structured.
Do not add new files unless asked.
```
