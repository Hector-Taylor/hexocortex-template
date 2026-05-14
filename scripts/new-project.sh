#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ $# -lt 2 ]]; then
  echo 'usage: ./scripts/new-project.sh <project-slug> "<Project Title>"'
  exit 1
fi

project_slug="$1"
project_title="$2"
project_dir="projects/$project_slug"
today="$(date +%F)"

if [[ -e "$project_dir" ]]; then
  echo "project already exists: $project_dir" >&2
  exit 1
fi

mkdir -p \
  "$project_dir/raw/commonplace" \
  "$project_dir/raw/sources" \
  "$project_dir/raw/assets" \
  "$project_dir/wiki/source-notes" \
  "$project_dir/wiki/concepts" \
  "$project_dir/wiki/queries" \
  "$project_dir/wiki/connections" \
  "$project_dir/work" \
  "$project_dir/outputs/human-attention" \
  "$project_dir/outputs/reports" \
  "$project_dir/outputs/slides" \
  "$project_dir/outputs/figures" \
  "$project_dir/.cache/text" \
  "$project_dir/.cache/metadata"

touch \
  "$project_dir/raw/commonplace/.gitkeep" \
  "$project_dir/raw/sources/.gitkeep" \
  "$project_dir/raw/assets/.gitkeep" \
  "$project_dir/wiki/source-notes/.gitkeep" \
  "$project_dir/wiki/concepts/.gitkeep" \
  "$project_dir/wiki/queries/.gitkeep" \
  "$project_dir/wiki/connections/.gitkeep" \
  "$project_dir/work/.gitkeep" \
  "$project_dir/outputs/human-attention/.gitkeep" \
  "$project_dir/outputs/reports/.gitkeep" \
  "$project_dir/outputs/slides/.gitkeep" \
  "$project_dir/outputs/figures/.gitkeep" \
  "$project_dir/.cache/text/.gitkeep" \
  "$project_dir/.cache/metadata/.gitkeep"

cat > "$project_dir/wiki/index.md" <<EOF
# ${project_title} Wiki Home

This file is the project's compiled knowledge home.

Keep it useful to both humans and future agents.
It should explain what the project is about, what is currently well-supported, what is still open, and where to read next.
Use \`wiki/queries/\` for saved answers, active research questions, and source campaigns when the raw source queue is large.

## Start Here

- [[projects/$project_slug/PROJECT]]
  project cockpit for aim, argument spine, reconciliation queue, and next moves
- [[projects/$project_slug/HOME]]
  short human re-entry page
- [[projects/$project_slug/outputs/human-attention/BOARD]]
  review board for generated artifacts

## Current Shape

- state the current project frame here

## Best Next Reading

- route readers to the first important source note, concept page, or draft here
EOF

cat > "$project_dir/wiki/log.md" <<EOF
# ${project_title} Wiki Log

## [${today}] setup | ${project_slug}

- initialized project workspace
EOF

cat > "$project_dir/PROJECT.md" <<EOF
---
project: $project_slug
updated: $today
status: working
tags: [project]
---

# ${project_title}

## Aim

- define the project aim here

## Target Outputs

- paper or manuscript:
- supporting outputs:

## Argument Spine

- central claim:
- current subclaims:
- what this project is trying to clarify:

## Current Source Base

- key raw sources:
- key source notes:
- key concept pages:

## Reconciliation Queue

- draft claims that need stronger support:
- wiki claims that should reach the draft:
- tensions or conflicts to resolve:
- missing sources:

## Next Moves

- ingest the first source
- create the first source note

## Session Log

- $today: initialized project workspace
EOF

cat > "$project_dir/HOME.md" <<EOF
---
project: $project_slug
status: human-home
updated: $today
tags: [project-home]
---

# ${project_title} Home

Use this page when returning as a human and wanting the shortest route back in.

## Start Here

- [[projects/$project_slug/PROJECT]]
  Project control surface for current state, tensions, and next moves.
- [[projects/$project_slug/outputs/human-attention/BOARD]]
  Human review board for generated artifacts that need attention.
- [[projects/$project_slug/wiki/index]]
  Knowledge map for source notes, concepts, queries, and work surfaces.

## Current Human Focus

- state the current focus here

## Read Next

- add the first few high-signal links here

## Open Decisions

- add open decisions here

## Agent Notes

- \`PROJECT.md\` remains the agent control surface.
- Keep this page short and human-facing.
EOF

cat > "$project_dir/outputs/human-attention/README.md" <<EOF
# ${project_title} Human Review Lane

Start here:

- [[projects/$project_slug/outputs/human-attention/BOARD]]

The board is the maintained attention surface. Individual artifacts can stay in this folder, but they should not compete for attention unless they appear on the board under \`Read Now\` or \`Decision Needed\`.
EOF

cat > "$project_dir/outputs/human-attention/BOARD.md" <<EOF
---
project: $project_slug
status: active
updated: $today
tags: [human-review-board]
---

# ${project_title} Review Board

This is the human entry point for generated review artifacts.

## Read Now

- 

## Decision Needed

- 

## Reference Shelf

- 

## Superseded Or Parked

- 

## Agent Notes

- Keep \`Read Now\` short.
- Put source routing, command traces, and provenance notes at the bottom of new artifacts.
- Prefer topic-first filenames such as \`clear-human-title--YYYY-MM-DD.md\`.
EOF

cat > "$project_dir/AGENTS.md" <<EOF
# ${project_title} Agent Instructions

Read root \`AGENTS.md\` first, then follow these project-local rules.

## Scope

This workspace is for: ${project_title}

Agents should:
- keep work inside this project
- treat \`raw/\` as the input layer
- treat \`PROJECT.md\` as the project control surface or cockpit
- treat \`HOME.md\` as the human re-entry page
- treat \`wiki/\` as the compiled knowledge layer
- treat \`wiki/index.md\` as the compiled knowledge home and default content entry point
- treat \`work/\` as the draft and manuscript layer
- treat \`outputs/\` as the generated artifact layer
- treat \`outputs/human-attention/BOARD.md\` as the human review board
- use \`wiki/queries/\` for source campaigns when a source backlog needs prioritization
- keep \`wiki/index.md\` opinionated and useful rather than letting it collapse into a thin stub
- prefer small, reconcilable updates over broad restructures

## Local Workflow

1. Capture rough thoughts in \`raw/commonplace/\`.
2. Put source material into \`raw/sources/\`.
3. Put supporting images into \`raw/assets/\` when useful.
4. If the source queue is large, update a source campaign in \`wiki/queries/\`.
5. Create or update summaries in \`wiki/source-notes/\`.
6. Update \`PROJECT.md\` as the single control surface for aim, argument, and reconciliation.
7. Compile durable knowledge into \`wiki/\`.
8. Keep manuscript and draft work in \`work/\`.
9. Write reports, slides, or figures into \`outputs/\`.
EOF

cat > "$project_dir/WORKSPACE.md" <<EOF
# ${project_title} Workspace

## Purpose

Describe the scope of this workspace here.

## Working Model

- \`raw/\` holds source material and rough captures
- \`PROJECT.md\` is the single living control surface for the project
- \`wiki/\` is maintained by the LLM as the evidence and concept layer
- \`wiki/index.md\` is the project's knowledge home
- \`work/\` holds manuscript drafts and other active writing
- \`outputs/\` holds generated artifacts you want to view in Obsidian

## Starter Prompt

\`\`\`text
Work in projects/$project_slug.

First read:
- CONSTITUTION.md
- AGENTS.md
- projects/$project_slug/AGENTS.md
- projects/$project_slug/PROJECT.md
- projects/$project_slug/HOME.md
- projects/$project_slug/WORKSPACE.md
- projects/$project_slug/wiki/index.md

Mode: commonplace, intake, synthesis, or lint.

Keep it lightweight.
Make the smallest useful update.
Keep \`PROJECT.md\` as the cockpit, \`HOME.md\` as the human re-entry page, and \`wiki/index.md\` as the knowledge home.
\`\`\`
EOF

echo "created project workspace: $project_dir"
