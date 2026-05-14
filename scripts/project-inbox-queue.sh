#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

usage() {
  cat <<'EOF'
usage: ./scripts/project-inbox-queue.sh [--all | <project-slug>]

List pending project-local inbox cards and parked inbox items.
Use this before processing one source at a time with scripts/intake-source.sh.
EOF
}

project_args=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      project_args=()
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      project_args+=("$1")
      shift
      ;;
  esac
done

resolve_project_dir() {
  local project_arg="$1"

  if [[ -d "$project_arg" ]]; then
    printf '%s\n' "$project_arg"
    return
  fi

  if [[ -d "projects/$project_arg" ]]; then
    printf '%s\n' "projects/$project_arg"
    return
  fi

  echo "project not found: $project_arg" >&2
  exit 1
}

list_project_queue() {
  local project_dir="$1"
  local project_slug="${project_dir:t}"
  local underline=""
  local card_count=0
  local item_count=0
  local queue_path

  echo
  echo "$project_slug"
  repeat ${#project_slug} do
    underline="${underline}="
  done
  echo "$underline"

  if [[ -d "$project_dir/raw/inbox" ]]; then
    while IFS= read -r queue_path; do
      [[ -n "$queue_path" ]] || continue
      ((card_count += 1))
      printf -- '- card: %s\n' "$queue_path"
    done < <(find "$project_dir/raw/inbox" -maxdepth 1 -type f ! -name '.gitkeep' ! -name '.DS_Store' | sort)
  fi

  if [[ "$card_count" -eq 0 ]]; then
    echo "- cards: none"
  fi

  if [[ -d "$project_dir/raw/inbox/items" ]]; then
    while IFS= read -r queue_path; do
      [[ -n "$queue_path" ]] || continue
      ((item_count += 1))
      printf -- '- item: %s\n' "$queue_path"
    done < <(find "$project_dir/raw/inbox/items" -maxdepth 1 -type f ! -name '.gitkeep' ! -name '.DS_Store' | sort)
  fi

  if [[ "$item_count" -eq 0 ]]; then
    echo "- items: none"
  fi
}

if [[ "${#project_args[@]}" -eq 0 ]]; then
  for project_dir in projects/*(/N); do
    [[ -d "$project_dir/raw" ]] || continue
    list_project_queue "$project_dir"
  done
  exit 0
fi

for project_arg in "${project_args[@]}"; do
  list_project_queue "$(resolve_project_dir "$project_arg")"
done
