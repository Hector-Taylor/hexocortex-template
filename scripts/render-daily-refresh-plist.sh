#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

if [[ $# -lt 1 ]]; then
  echo "usage: ./scripts/render-daily-refresh-plist.sh <project-slug> [hour] [minute]"
  exit 1
fi

project_slug="$1"
hour="${2:-18}"
minute="${3:-0}"

if [[ ! -d "projects/$project_slug" ]]; then
  echo "project not found: $project_slug" >&2
  exit 1
fi

mkdir -p automations/launchd
plist_path="automations/launchd/com.hexocortex.daily-refresh.${project_slug}.plist"

cat > "$plist_path" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.hexocortex.daily-refresh.${project_slug}</string>

  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>-lc</string>
    <string>cd $repo_root &amp;&amp; ./scripts/refresh-project-digests.sh $project_slug</string>
  </array>

  <key>StartCalendarInterval</key>
  <dict>
    <key>Hour</key>
    <integer>$hour</integer>
    <key>Minute</key>
    <integer>$minute</integer>
  </dict>

  <key>StandardOutPath</key>
  <string>$repo_root/automations/launchd/${project_slug}.stdout.log</string>

  <key>StandardErrorPath</key>
  <string>$repo_root/automations/launchd/${project_slug}.stderr.log</string>

  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
EOF

echo "rendered launchd plist: $plist_path"
