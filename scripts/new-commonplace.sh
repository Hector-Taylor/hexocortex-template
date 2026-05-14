#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

dry_run="no"

if [[ "${1:-}" == "--dry-run" ]]; then
  dry_run="yes"
  shift
fi

if [[ $# -lt 1 ]]; then
  echo 'usage: ./scripts/new-commonplace.sh [--dry-run] <project-slug> [title-slug]'
  exit 1
fi

project_arg="$1"
title_slug="${2:-}"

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
timestamp="$(date +%H%M)"

if [[ -n "$title_slug" ]]; then
  file_name="${today}--${title_slug}.md"
else
  file_name="${today}--${timestamp}.md"
fi

target_path="$project_dir/raw/commonplace/$file_name"

if [[ -e "$target_path" ]]; then
  echo "commonplace note already exists: $target_path" >&2
  exit 1
fi

if [[ "$dry_run" == "yes" ]]; then
  cat <<EOF
dry run
=======

Would create:
- $target_path
EOF
  exit 0
fi

cat > "$target_path" <<EOF
---
date: $today
project: $project_slug
status: raw
tags: [commonplace]
---

# Context Dump

- 

# Questions

- 

# Tensions

- 

# Half-Formed Ideas

- 

# Decisions Or Inclinations

- 

# Candidate Atomic Notes

- 

# Follow-Up

- 
EOF

echo "created commonplace note: $target_path"
