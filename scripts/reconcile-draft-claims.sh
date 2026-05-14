#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

source "$repo_root/scripts/lib/project-source-status.sh"

usage() {
  cat <<'EOF'
usage: ./scripts/reconcile-draft-claims.sh <project-slug> [draft-path]

Report a lightweight claim-ledger and draft-support reconciliation.

The script does not rewrite the manuscript. It checks:
- claim-ledger status counts
- programmatic or unsupported ledger claims
- whether ledger claim IDs appear in the active draft
- risky draft markers such as "need", "?]", "similar to", and strong terms
- source-note wikilinks used by both ledger and draft

Default draft path:
  projects/<slug>/work/active-draft.md
EOF
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  usage
  exit $([[ $# -lt 1 ]] && echo 1 || echo 0)
fi

project_dir="$(resolve_project_dir "$1")"
project_slug="${project_dir:t}"
ledger_path="$project_dir/work/claim-ledger.md"
draft_path="${2:-$project_dir/work/active-draft.md}"

if [[ ! -f "$ledger_path" ]]; then
  echo "missing claim ledger: $(repo_relative_path "$ledger_path")" >&2
  exit 1
fi

if [[ ! -f "$draft_path" ]]; then
  echo "missing draft: $(repo_relative_path "$draft_path")" >&2
  exit 1
fi

count_status() {
  local claim_status="$1"
  (rg -n -- "- status: $claim_status$" "$ledger_path" || true) | wc -l | tr -d ' '
}

extract_claim_ids() {
  rg -o 'CLAIM-[A-Z0-9-]+' "$ledger_path" | sort -u
}

extract_source_note_links() {
  local file_path="$1"
  rg -o '\[\[projects/[^]]+/wiki/source-notes/[^]]+\]\]' "$file_path" 2>/dev/null \
    | sed 's/^\[\[//; s/\]\]$//' \
    | sort -u
}

supported_count="$(count_status supported)"
partial_count="$(count_status 'partially supported')"
programmatic_count="$(count_status programmatic)"
unsupported_count="$(count_status unsupported)"

typeset -a missing_from_draft
while IFS= read -r claim_id; do
  if [[ -z "$claim_id" ]]; then
    continue
  fi

  if ! rg -q -- "$claim_id" "$draft_path"; then
    missing_from_draft+=("$claim_id")
  fi
done < <(extract_claim_ids)

typeset -a ledger_sources
typeset -a draft_sources
while IFS= read -r source_link; do
  [[ -n "$source_link" ]] && ledger_sources+=("$source_link")
done < <(extract_source_note_links "$ledger_path")

while IFS= read -r source_link; do
  [[ -n "$source_link" ]] && draft_sources+=("$source_link")
done < <(extract_source_note_links "$draft_path")

cat <<EOF
draft claim reconciliation
==========================

Project: $project_slug
Ledger: $(repo_relative_path "$ledger_path")
Draft: $(repo_relative_path "$draft_path")

Ledger status counts
- supported: $supported_count
- partially supported: $partial_count
- programmatic: $programmatic_count
- unsupported: $unsupported_count

High-risk ledger claims
EOF

if rg -n -C 2 -- '- status: (programmatic|unsupported)$' "$ledger_path"; then
  true
else
  echo "- none"
fi

echo
echo "Claim IDs not yet referenced in draft"

if [[ "${#missing_from_draft[@]}" -eq 0 ]]; then
  echo "- none"
else
  for claim_id in "${missing_from_draft[@]}"; do
    printf -- '- %s\n' "$claim_id"
  done
fi

cat <<EOF

Draft risk markers
EOF

if rg -n -i -- 'need|similar to|\?\]|precision tool|closed-loop|biomarker|sensitized window|framework|hypothesis|operational' "$draft_path"; then
  true
else
  echo "- none"
fi

cat <<EOF

Source-note links
- ledger source-note links: ${#ledger_sources[@]}
- draft source-note links: ${#draft_sources[@]}

Draft source-note links
EOF

if [[ "${#draft_sources[@]}" -eq 0 ]]; then
  echo "- none"
else
  for source_link in "${draft_sources[@]}"; do
    printf -- '- [[%s]]\n' "$source_link"
  done
fi

cat <<EOF

Suggested next action
- Add claim IDs near stable draft paragraphs as they are revised.
- Convert raw URL citations into source-note links or Zotero citation keys.
- Downgrade programmatic claims in the draft unless new source intake changes the ledger.
EOF
