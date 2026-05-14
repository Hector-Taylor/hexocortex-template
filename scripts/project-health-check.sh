#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

if [[ $# -lt 1 ]]; then
  echo "usage: ./scripts/project-health-check.sh <project-slug>"
  echo
  echo "available projects:"
  find projects -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | sed 's#^projects/##'
  exit 1
fi

project_dir="$(resolve_project_dir "$1")"

count_files() {
  local dir="$1"
  find "$dir" -type f ! -name '.gitkeep' ! -name '.DS_Store' 2>/dev/null | wc -l | tr -d ' '
}

project_slug="${project_dir:t}"
raw_count="$(count_files "$project_dir/raw")"
source_count="$(count_files "$project_dir/raw/sources")"
asset_count="$(count_files "$project_dir/raw/assets")"
commonplace_count="$(count_files "$project_dir/raw/commonplace")"
source_note_count="$(count_files "$project_dir/wiki/source-notes")"
wiki_count="$(find "$project_dir/wiki" -type f ! -name '.gitkeep' 2>/dev/null | wc -l | tr -d ' ')"
work_count="$(find "$project_dir/work" -type f ! -name '.gitkeep' ! -name '.DS_Store' 2>/dev/null | wc -l | tr -d ' ')"
output_count="$(find "$project_dir/outputs" -type f ! -name '.gitkeep' 2>/dev/null | wc -l | tr -d ' ')"
queue_summary="$("$repo_root/scripts/source-intake-queue.sh" --summary "$project_dir")"
draft_source_notes=0
draft_sources=0
untracked_sources=0
artifact_only_sources=0

while IFS='=' read -r key value; do
  case "$key" in
    draft_source_notes)
      draft_source_notes="$value"
      ;;
    draft_sources)
      draft_sources="$value"
      ;;
    untracked_sources)
      untracked_sources="$value"
      ;;
    artifact_only_sources)
      artifact_only_sources="$value"
      ;;
  esac
done <<< "$queue_summary"

missing_files=()
for required_file in AGENTS.md WORKSPACE.md PROJECT.md; do
  if [[ ! -f "$project_dir/$required_file" ]]; then
    missing_files+=("$required_file")
  fi
done

if [[ "${#missing_files[@]}" -eq 0 ]]; then
  missing_files_display="none"
else
  missing_files_display="${(j:, :)missing_files}"
fi

if [[ "$commonplace_count" -eq 0 && "$source_count" -eq 0 && "$source_note_count" -eq 0 && "$work_count" -eq 0 ]]; then
  suggested_mode="commonplace"
  next_action="Start the daily context layer with one rough commonplace entry before optimizing anything else."
elif [[ "$untracked_sources" -gt 0 || "$artifact_only_sources" -gt 0 ]]; then
  suggested_mode="intake"
  next_action="Run the intake queue, process uncatalogued sources, and repair any incomplete artifact sets."
elif [[ "$draft_sources" -gt 0 || "$draft_source_notes" -gt 0 ]]; then
  suggested_mode="intake"
  next_action="Turn draft source notes into real notes before letting the draft or wiki outrun the evidence."
elif [[ "$work_count" -gt 0 ]]; then
  suggested_mode="lint"
  next_action="Reconcile PROJECT.md, the source-backed wiki, and the active draft in work/."
elif [[ "$source_note_count" -gt 0 ]]; then
  suggested_mode="synthesis"
  next_action="Review source notes, update PROJECT.md, and promote only durable knowledge."
else
  suggested_mode="setup"
  next_action="Build or refine the ingestion path for this project before scaling."
fi

cat <<EOF
project health check
====================

Project: $project_slug
Path: $project_dir

Content snapshot
- raw items: $raw_count
- commonplace entries: $commonplace_count
- raw sources: $source_count
- raw assets: $asset_count
- source notes: $source_note_count
- wiki pages: $wiki_count
- work files: $work_count
- output files: $output_count
- raw sources needing intake: $untracked_sources
- raw sources with draft-only coverage: $draft_sources
- raw sources with incomplete artifacts: $artifact_only_sources
- draft source notes needing write-up: $draft_source_notes

Required control files
- missing: $missing_files_display

Suggested mode: $suggested_mode
Next action: $next_action

Read first
- $project_dir/PROJECT.md
- $project_dir/AGENTS.md
- $project_dir/WORKSPACE.md
- scripts/source-intake-queue.sh $project_slug
- scripts/link-health-check.sh $project_slug
- scripts/run-project-lint.sh $project_slug
EOF
