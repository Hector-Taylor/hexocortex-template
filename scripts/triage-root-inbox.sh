#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

run_codex="yes"
model_arg=""
inbox_args=()

usage() {
  cat <<'EOF'
usage: ./scripts/triage-root-inbox.sh [--brief-only] [--model MODEL] [--inbox PATH ...]

Route files from root capture lanes into project-local raw inboxes.

Default behavior:
1. Create a mechanical brief under .cache/root-inbox-triage/.
2. Invoke Codex to classify each inbox item against active projects.
3. Create one project inbox card per relevant project.
4. Move the original file into the primary project's raw/inbox/items/ when the route is clear.

Use --brief-only to prepare context without invoking Codex.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brief-only)
      run_codex="no"
      shift
      ;;
    --model)
      model_arg="$2"
      shift 2
      ;;
    --inbox)
      inbox_args+=(--inbox "$2")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

mkdir -p General_Inbox Clippings
for project_dir in projects/*(/N); do
  [[ -d "$project_dir/raw" ]] || continue
  mkdir -p "$project_dir/raw/inbox/items"
done

brief_file="$("$repo_root/scripts/root-inbox-brief.sh" "${inbox_args[@]}")"

if [[ "$run_codex" == "no" ]]; then
  echo "prepared root inbox brief only: $brief_file"
  exit 0
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "codex CLI not found; created brief only: $brief_file" >&2
  exit 1
fi

prompt_file="$(mktemp)"
cat > "$prompt_file" <<EOF
Work in this repository as a root inbox triage pass.

First read:
- CONSTITUTION.md
- AGENTS.md
- docs/agent-traversal-guide.md
- docs/project-boundary-governance.md
- docs/automation-patterns.md
- templates/project-inbox-card.md
- $brief_file

Also read each active project's AGENTS.md, PROJECT.md, WORKSPACE.md, and wiki/index.md if present before deciding routes.

Mode: tooling plus intake routing.

Task:
- Triage each eligible item summarized in the root inbox brief into the correct project-local raw inbox.
- For each item, decide a primary project owner and any secondary project matches.
- A source may belong to multiple projects. In that case, move the original only once, into the primary project's raw/inbox/items/, and create routing cards in the secondary project inboxes that point to the primary-owned item.
- If there is no defensible primary owner, leave the original in the root inbox and create a review card under General_Inbox/_triage-review/ explaining the ambiguity.
- Do not create source notes, concept notes, query notes, or wiki updates during this pass.
- Do not ingest into raw/sources/ yet. raw/inbox/ is a pre-intake waiting area.
- Preserve original source files. Move root drop-zone files into raw/inbox/items/ only; do not rewrite their contents.
- Avoid overwrites. If a destination item or card already exists, add a timestamp prefix or suffix.
- Use Obsidian wikilinks inside cards for project references.
- Use the template shape in templates/project-inbox-card.md.

Card placement:
- project card: projects/<slug>/raw/inbox/YYYY-MM-DD--<short-source-slug>.md
- primary item: projects/<primary-slug>/raw/inbox/items/<original-filename>
- ambiguity card: General_Inbox/_triage-review/YYYY-MM-DD--<short-source-slug>.md

Each project card must include:
- frontmatter with status: pending-intake, primary_project, related_projects, canonical_item, original_drop_path, triaged_at, triage_confidence, tags
- title
- why this project
- why not the other projects, when relevant
- suggested next processing command, usually:
  ./scripts/intake-source.sh --move <project-slug> <canonical-item-path>
- cross-project note if this item also matters elsewhere

When finished, print a compact summary:
- moved items
- project inbox cards created
- ambiguous items left in root review
- any item skipped and why
EOF

codex_args=(exec --full-auto -C "$repo_root")
if [[ -n "$model_arg" ]]; then
  codex_args+=(--model "$model_arg")
fi
codex_args+=(-)

cat "$prompt_file" | codex "${codex_args[@]}"
rm -f "$prompt_file"
