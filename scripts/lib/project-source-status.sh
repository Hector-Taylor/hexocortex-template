resolve_project_dir() {
  local project_arg="$1"

  if [[ -d "$project_arg" ]]; then
    (cd "$project_arg" && pwd)
    return
  fi

  if [[ -d "projects/$project_arg" ]]; then
    (cd "projects/$project_arg" && pwd)
    return
  fi

  echo "project not found: $project_arg" >&2
  return 1
}

repo_relative_path() {
  local absolute_path="$1"

  if [[ "$absolute_path" == "$repo_root" ]]; then
    printf '.\n'
    return
  fi

  if [[ "$absolute_path" == "$repo_root/"* ]]; then
    printf '%s\n' "${absolute_path#$repo_root/}"
    return
  fi

  printf '%s\n' "$absolute_path"
}

list_top_level_raw_sources() {
  local project_dir="$1"

  find "$project_dir/raw/sources" -maxdepth 1 -type f ! -name '.gitkeep' ! -name '.DS_Store' | sort
}

source_artifact_paths() {
  local project_dir="$1"
  local source_name="$2"

  printf 'metadata=%s\n' "$project_dir/.cache/metadata/${source_name}.md"
  printf 'text=%s\n' "$project_dir/.cache/text/${source_name}.txt"
  printf 'note=%s\n' "$project_dir/wiki/source-notes/${source_name}.md"
}

source_has_any_exact_artifact() {
  local project_dir="$1"
  local source_name="$2"
  local artifact_path

  while IFS='=' read -r _ artifact_path; do
    if [[ -e "$artifact_path" ]]; then
      return 0
    fi
  done < <(source_artifact_paths "$project_dir" "$source_name")

  return 1
}

find_source_notes_for_asset() {
  local project_dir="$1"
  local source_path="$2"
  local asset_reference

  asset_reference="$(repo_relative_path "$source_path")"

  if [[ ! -d "$project_dir/wiki/source-notes" ]]; then
    return 0
  fi

  rg -l -F "source_asset: \"$asset_reference\"" "$project_dir/wiki/source-notes" -g '*.md' 2>/dev/null || true
}

read_source_note_status() {
  local note_path="$1"

  awk '
    NR == 1 && $0 == "---" {
      in_frontmatter = 1
      next
    }

    in_frontmatter && $0 == "---" {
      exit
    }

    in_frontmatter && $0 ~ /^status:[[:space:]]*/ {
      sub(/^status:[[:space:]]*/, "", $0)
      gsub(/^"/, "", $0)
      gsub(/"$/, "", $0)
      print $0
      exit
    }
  ' "$note_path"
}

source_coverage_state() {
  local project_dir="$1"
  local source_path="$2"
  local note_path
  local note_status
  local saw_note="no"
  local saw_working_note="no"

  while IFS= read -r note_path; do
    if [[ -z "$note_path" ]]; then
      continue
    fi

    saw_note="yes"
    note_status="$(read_source_note_status "$note_path")"

    if [[ -n "$note_status" && "$note_status" != "draft" ]]; then
      saw_working_note="yes"
    fi
  done < <(find_source_notes_for_asset "$project_dir" "$source_path")

  if [[ "$saw_working_note" == "yes" ]]; then
    printf 'working\n'
    return
  fi

  if [[ "$saw_note" == "yes" ]]; then
    printf 'draft\n'
    return
  fi

  if source_has_any_exact_artifact "$project_dir" "$(basename "$source_path")"; then
    printf 'artifacts-only\n'
    return
  fi

  printf 'untracked\n'
}

count_draft_source_notes() {
  local project_dir="$1"
  local note_path
  local count=0

  if [[ ! -d "$project_dir/wiki/source-notes" ]]; then
    printf '0\n'
    return
  fi

  while IFS= read -r note_path; do
    if [[ "$(read_source_note_status "$note_path")" == "draft" ]]; then
      ((count += 1))
    fi
  done < <(find "$project_dir/wiki/source-notes" -type f ! -name '.gitkeep' ! -name '.DS_Store' | sort)

  printf '%s\n' "$count"
}
