# Example Project Agent Instructions

Read root `AGENTS.md` first, then follow these project-local rules.

## Scope

This workspace is for: Example Project

Agents should:
- keep work inside this project
- treat `raw/` as the input layer
- treat `PROJECT.md` as the project control surface or cockpit
- treat `wiki/` as the compiled knowledge layer
- treat `wiki/index.md` as the compiled knowledge home and default content entry point
- treat `work/` as the draft and manuscript layer
- treat `outputs/` as the generated artifact layer
- use `wiki/queries/` for source campaigns when a source backlog needs prioritization
- keep `wiki/index.md` opinionated and useful rather than letting it collapse into a thin stub
- prefer small, reconcilable updates over broad restructures

## Local Workflow

1. Capture rough thoughts in `raw/commonplace/`.
2. Put source material into `raw/sources/`.
3. Put supporting images into `raw/assets/` when useful.
4. If the source queue is large, update a source campaign in `wiki/queries/`.
5. Create or update summaries in `wiki/source-notes/`.
6. Update `PROJECT.md` as the single control surface for aim, argument, and reconciliation.
7. Compile durable knowledge into `wiki/`.
8. Keep manuscript and draft work in `work/`.
9. Write reports, slides, or figures into `outputs/`.
