#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

count_files() {
  local dir="$1"
  find "$dir" -type f ! -name '.gitkeep' ! -name '.DS_Store' 2>/dev/null | wc -l | tr -d ' '
}

branch_name="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'not-a-git-repo')"
status_output="$(git status --short 2>/dev/null || true)"

if [[ -n "$status_output" ]]; then
  worktree_state="dirty"
else
  worktree_state="clean"
fi

project_dirs=()
while IFS= read -r project_dir; do
  project_dirs+=("$project_dir")
done < <(find projects -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

project_count="${#project_dirs[@]}"
project_summary=""

for project_dir in "${project_dirs[@]}"; do
  project_slug="${project_dir:t}"
  raw_count="$(count_files "$project_dir/raw")"
  commonplace_count="$(count_files "$project_dir/raw/commonplace")"
  note_count="$(count_files "$project_dir/wiki/source-notes")"
  wiki_count="$(find "$project_dir/wiki" -type f ! -name '.gitkeep' 2>/dev/null | wc -l | tr -d ' ')"
  output_count="$(find "$project_dir/outputs" -type f ! -name '.gitkeep' 2>/dev/null | wc -l | tr -d ' ')"
  project_summary+="- $project_slug | raw: $raw_count | commonplace: $commonplace_count | source-notes: $note_count | wiki: $wiki_count | outputs: $output_count"$'\n'
done

if [[ -d ".legacy" ]]; then
  legacy_root_source_count="$(find .legacy -type f ! -name '.gitkeep' ! -name '.DS_Store' | wc -l | tr -d ' ')"
else
  legacy_root_source_count="0"
fi

if [[ "$legacy_root_source_count" -gt 0 ]]; then
  legacy_warning="yes"
else
  legacy_warning="no"
fi

cat <<EOF
hexocortex bootstrap
====================

Repo root: $repo_root
Branch: $branch_name
Worktree: $worktree_state

Projects
- project corpora: $project_count
${project_summary:-"- none"}

Legacy drift
- files in deprecated top-level source folders: $legacy_root_source_count
- legacy cleanup needed: $legacy_warning

Read first
- SETUP.md
- START-HERE.md
- docs/lite-mode.md
- docs/quickstart.md

Session start
1. Open the repo root as an Obsidian vault
2. Run ./scripts/verify-template.sh
3. Read SETUP.md and docs/lite-mode.md
4. Open projects/demo-project to see the complete miniature
5. Pick one project, preferably example-project for scratch work
6. Run ./scripts/project-health-check.sh example-project
7. Make one small move only

Tiny hidden hello
- Hello Nathan! Greetings and eternal love from your pal, Hec.
EOF
