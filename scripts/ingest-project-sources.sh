#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

dry_run="no"
force_regeneration="no"

usage() {
  cat <<'EOF'
usage: ./scripts/ingest-project-sources.sh [--dry-run] [--force] <project-slug>

Process every top-level file already present in projects/<slug>/raw/sources/.
This is the catch-up command for papers that were dumped into the project before
running the normal intake workflow.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      dry_run="yes"
      shift
      ;;
    --force)
      force_regeneration="yes"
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
source_root="$project_dir/raw/sources"

if [[ ! -d "$source_root" ]]; then
  echo "raw sources directory not found: $source_root" >&2
  exit 1
fi

sources=()

while IFS= read -r source_file; do
  sources+=("$source_file")
done < <(list_top_level_raw_sources "$project_dir")

if [[ "${#sources[@]}" -eq 0 ]]; then
  echo "no raw sources found in $source_root"
  exit 0
fi

processed_count=0
skipped_count=0
failed_count=0
covered_count=0

for source_file in "${sources[@]}"; do
  source_name="$(basename "$source_file")"
  coverage_state="$(source_coverage_state "$project_dir" "$source_file")"
  run_with_force="no"

  if [[ "$force_regeneration" != "yes" ]]; then
    if [[ "$coverage_state" == "working" || "$coverage_state" == "draft" ]]; then
      echo "skip: $source_name ($coverage_state)"
      ((skipped_count += 1))
      ((covered_count += 1))
      continue
    fi

    if [[ "$coverage_state" == "artifacts-only" ]]; then
      run_with_force="yes"
    fi
  fi

  if [[ "$coverage_state" == "artifacts-only" ]]; then
    echo "process: $source_name (repair artifacts)"
  else
    echo "process: $source_name"
  fi

  if [[ "$dry_run" == "yes" ]]; then
    ((processed_count += 1))
    continue
  fi

  command_args=()

  if [[ "$force_regeneration" == "yes" || "$run_with_force" == "yes" ]]; then
    command_args+=(--force)
  fi

  command_args+=(--in-place "$project_dir" "$source_file")

  if ./scripts/intake-source.sh "${command_args[@]}"; then
    ((processed_count += 1))
    continue
  fi

  echo "failed: $source_name" >&2
  ((failed_count += 1))
done

echo
echo "project ingestion summary"
echo "========================="
echo
echo "Project: $project_slug"
echo "Processed: $processed_count"
echo "Skipped: $skipped_count"
echo "Already covered: $covered_count"
echo "Failed: $failed_count"

if [[ "$dry_run" == "yes" ]]; then
  echo
  echo "dry run only: no files were written"
fi

if [[ "$failed_count" -gt 0 ]]; then
  exit 1
fi
