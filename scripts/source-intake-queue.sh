#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

summary_only="no"

usage() {
  cat <<'EOF'
usage: ./scripts/source-intake-queue.sh [--summary] <project-slug>

Show which raw sources still need intake work, which are only covered by draft
source notes, and which are already backed by working notes.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --summary)
      summary_only="yes"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

project_dir="$(resolve_project_dir "$1")"
project_slug="${project_dir:t}"

raw_sources=()
working_sources=()
draft_sources=()
artifact_only_sources=()
untracked_sources=()

while IFS= read -r source_path; do
  if [[ -z "$source_path" ]]; then
    continue
  fi

  raw_sources+=("$source_path")

  case "$(source_coverage_state "$project_dir" "$source_path")" in
    working)
      working_sources+=("$source_path")
      ;;
    draft)
      draft_sources+=("$source_path")
      ;;
    artifacts-only)
      artifact_only_sources+=("$source_path")
      ;;
    *)
      untracked_sources+=("$source_path")
      ;;
  esac
done < <(list_top_level_raw_sources "$project_dir")

draft_source_note_count="$(count_draft_source_notes "$project_dir")"

if [[ "$summary_only" == "yes" ]]; then
  printf 'raw_sources=%s\n' "${#raw_sources[@]}"
  printf 'working_sources=%s\n' "${#working_sources[@]}"
  printf 'draft_sources=%s\n' "${#draft_sources[@]}"
  printf 'artifact_only_sources=%s\n' "${#artifact_only_sources[@]}"
  printf 'untracked_sources=%s\n' "${#untracked_sources[@]}"
  printf 'draft_source_notes=%s\n' "$draft_source_note_count"
  exit 0
fi

cat <<EOF
source intake queue
==================

Project: $project_slug
Path: $(repo_relative_path "$project_dir")

Summary
- raw sources: ${#raw_sources[@]}
- covered by working source notes: ${#working_sources[@]}
- covered only by draft source notes: ${#draft_sources[@]}
- untracked raw sources: ${#untracked_sources[@]}
- artifact-only sources: ${#artifact_only_sources[@]}
- total draft source notes: $draft_source_note_count
EOF

if [[ "${#untracked_sources[@]}" -gt 0 ]]; then
  echo
  echo "Need intake"

  for source_path in "${untracked_sources[@]}"; do
    printf -- '- %s\n' "$(repo_relative_path "$source_path")"
  done
fi

if [[ "${#draft_sources[@]}" -gt 0 ]]; then
  echo
  echo "Need write-up"

  for source_path in "${draft_sources[@]}"; do
    printf -- '- %s\n' "$(repo_relative_path "$source_path")"
  done
fi

if [[ "${#artifact_only_sources[@]}" -gt 0 ]]; then
  echo
  echo "Need artifact repair"

  for source_path in "${artifact_only_sources[@]}"; do
    printf -- '- %s\n' "$(repo_relative_path "$source_path")"
  done
fi

if [[ "${#working_sources[@]}" -eq 0 && "${#draft_sources[@]}" -eq 0 && "${#artifact_only_sources[@]}" -eq 0 && "${#untracked_sources[@]}" -eq 0 ]]; then
  echo
  echo "No raw sources found."
fi
