#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ $# -lt 1 ]]; then
  echo "usage: ./scripts/daily-bounty-brief.sh <project-slug>"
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
today="$(date +%F)"
brief_dir="$project_dir/outputs/daily-briefs"
brief_path="$brief_dir/${today}.md"

mkdir -p "$brief_dir"

list_today_files() {
  local target_dir="$1"
  if [[ ! -d "$target_dir" ]]; then
    return
  fi

  find "$target_dir" -type f -newermt "$today 00:00:00" ! -name '.gitkeep' ! -name '.DS_Store' 2>/dev/null | sort | sed "s#^$project_dir/##"
}

raw_today="$(list_today_files "$project_dir/raw")"
wiki_today="$(list_today_files "$project_dir/wiki")"
work_today="$(list_today_files "$project_dir/work")"
outputs_today="$(list_today_files "$project_dir/outputs")"

cat > "$brief_path" <<EOF
---
project: $project_slug
date: $today
status: draft
tags: [daily-brief]
---

# Daily Brief

This file is an automatically prepared handoff for refreshing:
- \`PROJECT.md\`
- \`wiki/index.md\`
- \`wiki/log.md\`
- any active drafts in \`work/\`

## Files Changed Today In Raw

${raw_today:-"- none"}

## Files Changed Today In Wiki

${wiki_today:-"- none"}

## Files Changed Today In Work

${work_today:-"- none"}

## Files Changed Today In Outputs

${outputs_today:-"- none"}

## Suggested Codex Prompt

\`\`\`text
Work in projects/$project_slug.

First read:
- CONSTITUTION.md
- AGENTS.md
- $project_dir/AGENTS.md
- $project_dir/PROJECT.md
- $project_dir/WORKSPACE.md
- $brief_path

Mode: lint.

Use today's changed files to verify and refresh:
- PROJECT.md
- wiki/index.md
- wiki/log.md
- any active drafts in work/

Keep the project surface lightweight.
Only make changes justified by today's work.
\`\`\`
EOF

echo "created daily brief: $brief_path"
