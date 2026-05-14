#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

summary_only="no"

usage() {
  cat <<'EOF'
usage: ./scripts/link-health-check.sh [--summary] <project-slug>

Report lightweight Obsidian link-graph hygiene for durable project notes.

The check currently inspects:
- wiki/source-notes/
- wiki/concepts/
- wiki/queries/
- wiki/connections/

It flags:
- notes with zero outbound wikilinks
- notes with zero inbound links from the project graph
- source notes with fewer than 2 outbound wikilinks
- concept pages with no linked supporting source notes
- connection notes with fewer than 3 outbound wikilinks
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

typeset -a durable_note_files
typeset -a reference_markdown_files
typeset -a zero_outbound_notes
typeset -a zero_inbound_notes
typeset -a lightly_integrated_source_notes
typeset -a lightly_integrated_connection_notes
typeset -a unsupported_concept_notes

typeset -A note_kind_by_path
typeset -A alias_count
typeset -A alias_to_path
typeset -A alias_to_kind
typeset -A inbound_count_by_path
typeset -A outbound_count_by_path
typeset -A source_support_count_by_path

repo_relative_note_path() {
  repo_relative_path "$1"
}

note_kind_for_path() {
  local note_path="$1"

  case "$note_path" in
    */wiki/source-notes/*)
      printf 'source-note\n'
      ;;
    */wiki/concepts/*)
      printf 'concept\n'
      ;;
    */wiki/queries/*)
      printf 'query\n'
      ;;
    */wiki/connections/*)
      printf 'connection\n'
      ;;
    *)
      printf 'other\n'
      ;;
  esac
}

register_note_alias() {
  local note_path="$1"
  local note_kind="$2"
  local alias="$3"
  local current_count=0

  if [[ -z "$alias" ]]; then
    return
  fi

  current_count="${alias_count[$alias]-0}"
  alias_count[$alias]=$((current_count + 1))
  alias_to_path[$alias]="$note_path"
  alias_to_kind[$alias]="$note_kind"
}

register_note_aliases() {
  local note_path="$1"
  local note_kind="$2"
  local repo_relative_note
  local repo_relative_stem
  local project_relative_stem
  local base_name

  repo_relative_note="$(repo_relative_note_path "$note_path")"
  repo_relative_stem="${repo_relative_note%.md}"
  project_relative_stem="${repo_relative_stem#projects/$project_slug/}"
  base_name="${note_path:t:r}"

  register_note_alias "$note_path" "$note_kind" "$repo_relative_stem"
  register_note_alias "$note_path" "$note_kind" "$project_relative_stem"
  register_note_alias "$note_path" "$note_kind" "$base_name"
}

resolve_note_path() {
  local link_target="$1"
  local match_count

  if [[ -z "${alias_to_path[$link_target]-}" ]]; then
    return 1
  fi

  match_count="${alias_count[$link_target]-0}"

  if [[ "$match_count" -ne 1 ]]; then
    return 1
  fi

  printf '%s\n' "${alias_to_path[$link_target]}"
}

resolve_note_kind() {
  local link_target="$1"
  local match_count

  if [[ -z "${alias_to_kind[$link_target]-}" ]]; then
    return 1
  fi

  match_count="${alias_count[$link_target]-0}"

  if [[ "$match_count" -ne 1 ]]; then
    return 1
  fi

  printf '%s\n' "${alias_to_kind[$link_target]}"
}

collect_markdown_files() {
  local base_dir="$1"

  if [[ ! -d "$base_dir" ]]; then
    return
  fi

  while IFS= read -r file_path; do
    if [[ -n "$file_path" ]]; then
      durable_note_files+=("$file_path")
    fi
  done < <(find "$base_dir" -type f -name '*.md' ! -name '.gitkeep' ! -name '.DS_Store' | sort)
}

collect_reference_markdown_files() {
  local base_dir="$1"

  if [[ ! -d "$base_dir" ]]; then
    return
  fi

  while IFS= read -r file_path; do
    if [[ -n "$file_path" ]]; then
      reference_markdown_files+=("$file_path")
    fi
  done < <(find "$base_dir" -type f -name '*.md' ! -name '.gitkeep' ! -name '.DS_Store' | sort)
}

extract_normalized_wikilinks() {
  local file_path="$1"
  local raw_link
  local link_target

  if [[ ! -f "$file_path" ]]; then
    return
  fi

  while IFS= read -r raw_link; do
    link_target="${raw_link#\[\[}"
    link_target="${link_target%\]\]}"
    link_target="${link_target%%|*}"
    link_target="${link_target%%#*}"
    link_target="${link_target%.md}"

    if [[ -n "$link_target" ]]; then
      printf '%s\n' "$link_target"
    fi
  done < <(rg -o '\[\[[^]]+\]\]' "$file_path" 2>/dev/null | sort -u)
}

collect_markdown_files "$project_dir/wiki/source-notes"
collect_markdown_files "$project_dir/wiki/concepts"
collect_markdown_files "$project_dir/wiki/queries"
collect_markdown_files "$project_dir/wiki/connections"

if [[ "${#durable_note_files[@]}" -eq 0 ]]; then
  cat <<EOF
link health check
=================

Project: $project_slug
Path: $(repo_relative_path "$project_dir")

No durable wiki notes found.
EOF
  exit 0
fi

for note_path in "${durable_note_files[@]}"; do
  note_kind="$(note_kind_for_path "$note_path")"
  note_kind_by_path[$note_path]="$note_kind"
  inbound_count_by_path[$note_path]=0
  outbound_count_by_path[$note_path]=0
  source_support_count_by_path[$note_path]=0
  register_note_aliases "$note_path" "$note_kind"
done

if [[ -f "$project_dir/PROJECT.md" ]]; then
  reference_markdown_files+=("$project_dir/PROJECT.md")
fi

collect_reference_markdown_files "$project_dir/wiki"
collect_reference_markdown_files "$project_dir/work"
collect_reference_markdown_files "$project_dir/outputs"

source_note_total=0
concept_total=0
query_total=0
connection_total=0

for note_path in "${durable_note_files[@]}"; do
  note_kind="${note_kind_by_path[$note_path]}"

  case "$note_kind" in
    source-note)
      source_note_total=$((source_note_total + 1))
      ;;
    concept)
      concept_total=$((concept_total + 1))
      ;;
    query)
      query_total=$((query_total + 1))
      ;;
    connection)
      connection_total=$((connection_total + 1))
      ;;
  esac

  typeset -A outbound_target_set
  typeset -A supporting_source_set
  local_target=""

  while IFS= read -r local_target; do
    if [[ -n "$local_target" ]]; then
      outbound_target_set[$local_target]=1

      resolved_kind="$(resolve_note_kind "$local_target" || true)"
      resolved_path="$(resolve_note_path "$local_target" || true)"

      if [[ "$note_kind" == "concept" && -n "$resolved_path" && "$resolved_kind" == "source-note" ]]; then
        supporting_source_set[$resolved_path]=1
      fi
    fi
  done < <(extract_normalized_wikilinks "$note_path")

  outbound_count_by_path[$note_path]="${#outbound_target_set[@]}"
  source_support_count_by_path[$note_path]="${#supporting_source_set[@]}"

  if [[ "${#outbound_target_set[@]}" -eq 0 ]]; then
    zero_outbound_notes+=("$note_path")
  fi

  if [[ "$note_kind" == "source-note" && "${#outbound_target_set[@]}" -lt 2 ]]; then
    lightly_integrated_source_notes+=("$note_path")
  fi

  if [[ "$note_kind" == "connection" && "${#outbound_target_set[@]}" -lt 3 ]]; then
    lightly_integrated_connection_notes+=("$note_path")
  fi

  if [[ "$note_kind" == "concept" && "${#supporting_source_set[@]}" -eq 0 ]]; then
    unsupported_concept_notes+=("$note_path")
  fi
done

for reference_path in "${reference_markdown_files[@]}"; do
  typeset -A linked_note_paths
  local_target=""

  while IFS= read -r local_target; do
    if [[ -z "$local_target" ]]; then
      continue
    fi

    resolved_path="$(resolve_note_path "$local_target" || true)"

    if [[ -z "$resolved_path" ]]; then
      continue
    fi

    if [[ "$resolved_path" == "$reference_path" ]]; then
      continue
    fi

    linked_note_paths[$resolved_path]=1
  done < <(extract_normalized_wikilinks "$reference_path")

  for linked_note_path in "${(@k)linked_note_paths}"; do
    inbound_count_by_path[$linked_note_path]=$(( ${inbound_count_by_path[$linked_note_path]-0} + 1 ))
  done
done

for note_path in "${durable_note_files[@]}"; do
  if [[ "${inbound_count_by_path[$note_path]-0}" -eq 0 ]]; then
    zero_inbound_notes+=("$note_path")
  fi
done

if [[ "$summary_only" == "yes" ]]; then
  printf 'durable_notes=%s\n' "${#durable_note_files[@]}"
  printf 'source_notes=%s\n' "$source_note_total"
  printf 'concept_notes=%s\n' "$concept_total"
  printf 'query_notes=%s\n' "$query_total"
  printf 'connection_notes=%s\n' "$connection_total"
  printf 'zero_outbound=%s\n' "${#zero_outbound_notes[@]}"
  printf 'zero_inbound=%s\n' "${#zero_inbound_notes[@]}"
  printf 'light_source_notes=%s\n' "${#lightly_integrated_source_notes[@]}"
  printf 'light_connection_notes=%s\n' "${#lightly_integrated_connection_notes[@]}"
  printf 'unsupported_concepts=%s\n' "${#unsupported_concept_notes[@]}"
  exit 0
fi

cat <<EOF
link health check
=================

Project: $project_slug
Path: $(repo_relative_path "$project_dir")

Summary
- durable notes checked: ${#durable_note_files[@]}
- source notes: $source_note_total
- concept pages: $concept_total
- query pages: $query_total
- connection pages: $connection_total
- notes with zero outbound wikilinks: ${#zero_outbound_notes[@]}
- notes with zero inbound project links: ${#zero_inbound_notes[@]}
- source notes with fewer than 2 outbound wikilinks: ${#lightly_integrated_source_notes[@]}
- connection notes with fewer than 3 outbound wikilinks: ${#lightly_integrated_connection_notes[@]}
- concept pages without linked source-note support: ${#unsupported_concept_notes[@]}
EOF

print_note_section() {
  local heading="$1"
  shift
  local -a note_paths=("$@")

  if [[ "${#note_paths[@]}" -eq 0 ]]; then
    return
  fi

  echo
  echo "$heading"

  for note_path in "${note_paths[@]}"; do
    printf -- '- %s\n' "$(repo_relative_path "$note_path")"
  done
}

print_note_section "Zero outbound wikilinks" "${zero_outbound_notes[@]}"
print_note_section "Zero inbound project links" "${zero_inbound_notes[@]}"
print_note_section "Lightly integrated source notes" "${lightly_integrated_source_notes[@]}"
print_note_section "Lightly integrated connection notes" "${lightly_integrated_connection_notes[@]}"
print_note_section "Concept pages missing source-note support" "${unsupported_concept_notes[@]}"

echo
echo "Recommended next move"

if [[ "${#unsupported_concept_notes[@]}" -gt 0 ]]; then
  echo "- Ingest or write up more source notes before letting the concept canopy get ahead of the root system."
elif [[ "${#lightly_integrated_source_notes[@]}" -gt 0 ]]; then
  echo "- Attach each source note to at least one concept page and one project or draft surface."
elif [[ "${#lightly_integrated_connection_notes[@]}" -gt 0 ]]; then
  echo "- Attach each connection note to source-side notes, target-side notes, and at least one affected project or draft surface."
elif [[ "${#zero_inbound_notes[@]}" -gt 0 ]]; then
  echo "- Route PROJECT.md, wiki/index.md, or the relevant hub pages through the orphaned notes."
else
  echo "- Keep attaching new source notes directly to the existing hub pages as the garden grows."
fi
