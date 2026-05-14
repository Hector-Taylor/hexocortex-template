#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

email_recipient=""

usage() {
  cat <<'EOF'
usage: ./scripts/install-daily-lint-launchd.sh <project-slug> [hour] [minute] [--email RECIPIENT]

Install and load a launchd job for the automated lint-and-delivery pipeline.
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

project_slug="$1"
shift

hour="7"
minute="30"

if [[ $# -gt 0 && "$1" != --* ]]; then
  hour="$1"
  shift
fi

if [[ $# -gt 0 && "$1" != --* ]]; then
  minute="$1"
  shift
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --email)
      email_recipient="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

render_args=("$project_slug" "$hour" "$minute")
if [[ -n "$email_recipient" ]]; then
  render_args+=(--email "$email_recipient")
fi

zsh "$repo_root/scripts/render-daily-lint-plist.sh" "${render_args[@]}"

plist_source="$repo_root/automations/launchd/com.hexocortex.daily-lint.${project_slug}.plist"
launch_agents_dir="$HOME/Library/LaunchAgents"
plist_target="$launch_agents_dir/com.hexocortex.daily-lint.${project_slug}.plist"

mkdir -p "$launch_agents_dir"
cp "$plist_source" "$plist_target"
launchctl unload "$plist_target" >/dev/null 2>&1 || true
launchctl load "$plist_target"

echo "installed launchd job: $plist_target"
