#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

run_codex="yes"
model_arg=""

usage() {
  cat <<'EOF'
usage: ./scripts/run-project-lint.sh [--report-only] [--model MODEL] <project-slug>

Build a project lint report from the mechanical checks and, by default, invoke
Codex to add a semantic lint pass to that report.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --report-only)
      run_codex="no"
      shift
      ;;
    --model)
      model_arg="$2"
      shift 2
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
timestamp="$(date +%F--%H%M%S)"
report_dir="$project_dir/outputs/lint-reports"
report_path="$report_dir/${timestamp}.md"

mkdir -p "$report_dir"

parse_summary_value() {
  local summary_text="$1"
  local target_key="$2"
  local key
  local value

  while IFS='=' read -r key value; do
    if [[ "$key" == "$target_key" ]]; then
      printf '%s\n' "$value"
      return
    fi
  done <<< "$summary_text"

  printf '0\n'
}

count_files() {
  local target_dir="$1"

  if [[ ! -d "$target_dir" ]]; then
    printf '0\n'
    return
  fi

  find "$target_dir" -type f ! -name '.gitkeep' ! -name '.DS_Store' 2>/dev/null | wc -l | tr -d ' '
}

project_health_output="$("$repo_root/scripts/project-health-check.sh" "$project_dir")"
source_queue_output="$("$repo_root/scripts/source-intake-queue.sh" "$project_dir")"
link_health_output="$("$repo_root/scripts/link-health-check.sh" "$project_dir")"

source_queue_summary="$("$repo_root/scripts/source-intake-queue.sh" --summary "$project_dir")"
link_health_summary="$("$repo_root/scripts/link-health-check.sh" --summary "$project_dir")"

raw_sources="$(parse_summary_value "$source_queue_summary" "raw_sources")"
working_sources="$(parse_summary_value "$source_queue_summary" "working_sources")"
draft_sources="$(parse_summary_value "$source_queue_summary" "draft_sources")"
artifact_only_sources="$(parse_summary_value "$source_queue_summary" "artifact_only_sources")"
untracked_sources="$(parse_summary_value "$source_queue_summary" "untracked_sources")"
draft_source_notes="$(parse_summary_value "$source_queue_summary" "draft_source_notes")"

durable_notes="$(parse_summary_value "$link_health_summary" "durable_notes")"
source_notes="$(parse_summary_value "$link_health_summary" "source_notes")"
concept_notes="$(parse_summary_value "$link_health_summary" "concept_notes")"
query_notes="$(parse_summary_value "$link_health_summary" "query_notes")"
zero_outbound="$(parse_summary_value "$link_health_summary" "zero_outbound")"
zero_inbound="$(parse_summary_value "$link_health_summary" "zero_inbound")"
light_source_notes="$(parse_summary_value "$link_health_summary" "light_source_notes")"
unsupported_concepts="$(parse_summary_value "$link_health_summary" "unsupported_concepts")"

work_files="$(count_files "$project_dir/work")"
output_files="$(count_files "$project_dir/outputs")"

cat > "$report_path" <<EOF
---
project: $project_slug
date: $(date +%F)
generated_at: $(date +%F\ %T)
status: draft
tags: [lint-report]
automation: run-project-lint
---

# Project Lint Report

## Scope

- project: $project_slug
- path: $(repo_relative_path "$project_dir")
- mode: mechanical checks plus semantic lint report
- report file: $(repo_relative_path "$report_path")

## Mechanical Summary

### Intake

- raw sources: $raw_sources
- working source coverage: $working_sources
- draft-only source coverage: $draft_sources
- untracked raw sources: $untracked_sources
- artifact-only sources: $artifact_only_sources
- draft source notes: $draft_source_notes

### Graph

- durable notes checked: $durable_notes
- source notes: $source_notes
- concept pages: $concept_notes
- query pages: $query_notes
- zero outbound durable notes: $zero_outbound
- zero inbound durable notes: $zero_inbound
- lightly integrated source notes: $light_source_notes
- unsupported concept pages: $unsupported_concepts

### Work Layer

- active work files: $work_files
- output files: $output_files

## Agent Semantic Findings

Pending semantic lint.

## Open Questions Or Assumptions

Pending semantic lint.

## Recommended Next Actions

Pending semantic lint.

## Review Set

- $project_dir/PROJECT.md
- $project_dir/wiki/index.md
- $project_dir/wiki/log.md
- $project_dir/wiki/source-notes/
- $project_dir/wiki/concepts/
- $project_dir/wiki/queries/
- $project_dir/work/

## Mechanical Check Outputs

### project-health-check

\`\`\`text
$project_health_output
\`\`\`

### source-intake-queue

\`\`\`text
$source_queue_output
\`\`\`

### link-health-check

\`\`\`text
$link_health_output
\`\`\`
EOF

if [[ "$run_codex" == "no" ]]; then
  echo "created lint report scaffold: $report_path"
  exit 0
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "codex CLI not found; created lint report scaffold only: $report_path" >&2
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
- $project_dir/wiki/index.md
- $project_dir/wiki/log.md
- $report_path

Mode: lint.

This is a report-writing automation pass.
Edit only:
- $report_path

Use the existing mechanical check sections in the report as constraints.

Perform a semantic lint pass over:
- $project_dir/PROJECT.md
- $project_dir/wiki/source-notes/
- $project_dir/wiki/concepts/
- $project_dir/wiki/queries/
- any active drafts in $project_dir/work/

Fill these sections in the report:
- ## Agent Semantic Findings
- ## Open Questions Or Assumptions
- ## Recommended Next Actions
- ## Review Set

Requirements:
- findings first, ordered by severity or practical importance
- explicitly distinguish source-backed issues from inference
- flag unsupported or overstated claims
- flag stale, duplicated, or weakly linked pages when relevant
- flag draft/wiki conflicts when relevant
- keep the report concise and useful
- do not modify any file other than the lint report
EOF

codex_args=(exec --full-auto -C "$repo_root")
if [[ -n "$model_arg" ]]; then
  codex_args+=(--model "$model_arg")
fi
codex_args+=(-)

cat "$prompt_file" | codex "${codex_args[@]}"
rm -f "$prompt_file"

echo "created lint report: $report_path"
