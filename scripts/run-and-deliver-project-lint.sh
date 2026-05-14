#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

model_arg=""
email_recipient=""
send_notification="yes"

usage() {
  cat <<'EOF'
usage: ./scripts/run-and-deliver-project-lint.sh [--model MODEL] [--email RECIPIENT] [--no-notify] <project-slug>

Run the automated lint pipeline, then deliver the newest report with a local
notification and, optionally, an email through Apple Mail.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model)
      model_arg="$2"
      shift 2
      ;;
    --email)
      email_recipient="$2"
      shift 2
      ;;
    --no-notify)
      send_notification="no"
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

project_slug="$1"
project_dir="$repo_root/projects/$project_slug"
report_dir="$project_dir/outputs/lint-reports"

if [[ ! -d "$project_dir" ]]; then
  echo "project not found: $project_slug" >&2
  exit 1
fi

lint_args=()
if [[ -n "$model_arg" ]]; then
  lint_args+=(--model "$model_arg")
fi
lint_args+=("$project_slug")

zsh "$repo_root/scripts/run-project-lint.sh" "${lint_args[@]}"

latest_report="$(find "$report_dir" -type f -name '*.md' ! -name '.gitkeep' | sort | tail -n 1)"

if [[ -z "$latest_report" ]]; then
  echo "no lint report found in $report_dir" >&2
  exit 1
fi

deliver_args=()
if [[ "$send_notification" == "no" ]]; then
  deliver_args+=(--no-notify)
fi
if [[ -n "$email_recipient" ]]; then
  deliver_args+=(--email "$email_recipient")
fi
deliver_args+=("$project_slug" "$latest_report")

zsh "$repo_root/scripts/deliver-lint-report.sh" "${deliver_args[@]}"

echo "completed lint delivery: $latest_report"
