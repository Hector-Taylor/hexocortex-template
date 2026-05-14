#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ $# -lt 1 ]]; then
  echo "usage: ./scripts/install-daily-refresh-launchd.sh <project-slug> [hour] [minute]"
  exit 1
fi

project_slug="$1"
hour="${2:-18}"
minute="${3:-0}"

"$repo_root/scripts/render-daily-refresh-plist.sh" "$project_slug" "$hour" "$minute"

plist_source="$repo_root/automations/launchd/com.hexocortex.daily-refresh.${project_slug}.plist"
launch_agents_dir="$HOME/Library/LaunchAgents"
plist_target="$launch_agents_dir/com.hexocortex.daily-refresh.${project_slug}.plist"

mkdir -p "$launch_agents_dir"
cp "$plist_source" "$plist_target"
launchctl unload "$plist_target" >/dev/null 2>&1 || true
launchctl load "$plist_target"

echo "installed launchd job: $plist_target"
