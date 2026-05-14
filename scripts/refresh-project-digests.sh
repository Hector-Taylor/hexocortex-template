#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

run_codex="yes"
model_arg=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brief-only)
      run_codex="no"
      shift
      ;;
    --model)
      model_arg="$2"
      shift 2
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -lt 1 ]]; then
  echo "usage: ./scripts/refresh-project-digests.sh [--brief-only] [--model MODEL] <project-slug>"
  exit 1
fi

project_arg="$1"

if [[ -d "$project_arg" ]]; then
  project_dir="$project_arg"
elif [[ -d "projects/$project_arg" ]]; then
  project_dir="projects/$project_arg"
else
  echo "project not found: $project_arg" >&2
  exit 1
fi

project_slug="${project_dir:t}"

"$repo_root/scripts/daily-bounty-brief.sh" "$project_slug"

brief_file="$(find "$project_dir/outputs/daily-briefs" -type f ! -name '.gitkeep' | sort | tail -n 1)"

if [[ "$run_codex" == "no" ]]; then
  echo "prepared daily brief only: $brief_file"
  exit 0
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "codex CLI not found; created daily brief only: $brief_file" >&2
  exit 1
fi

prompt_file="$(mktemp)"
cat > "$prompt_file" <<EOF
Work in $project_dir.

First read:
- CONSTITUTION.md
- AGENTS.md
- $project_dir/AGENTS.md
- $project_dir/PROJECT.md
- $project_dir/WORKSPACE.md
- $brief_file

Mode: lint.

Use today's changed files to verify and refresh:
- $project_dir/PROJECT.md
- $project_dir/wiki/index.md
- $project_dir/wiki/log.md
- any active drafts in $project_dir/work/

Keep the project surface lightweight.
Only make changes justified by today's work.
Prefer reconciliation notes over broad rewrites.
Use Obsidian wikilinks for internal note-to-note connections.
Strengthen weak backlinks when a note changed today.
Keep tags minimal and coarse; prefer links for conceptual structure.
EOF

codex_args=(exec --full-auto -C "$repo_root")
if [[ -n "$model_arg" ]]; then
  codex_args+=(--model "$model_arg")
fi
codex_args+=(-)

cat "$prompt_file" | codex "${codex_args[@]}"
rm -f "$prompt_file"
