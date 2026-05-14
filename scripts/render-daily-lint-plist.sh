#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

email_recipient=""

usage() {
  cat <<'EOF'
usage: ./scripts/render-daily-lint-plist.sh <project-slug> [hour] [minute] [--email RECIPIENT]

Render a launchd plist that runs the automated lint-and-delivery pipeline.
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

if [[ ! -d "projects/$project_slug" ]]; then
  echo "project not found: $project_slug" >&2
  exit 1
fi

mkdir -p automations/launchd
plist_path="automations/launchd/com.hexocortex.daily-lint.${project_slug}.plist"
command_string="cd $repo_root && ./scripts/run-and-deliver-project-lint.sh"
command_string="cd $repo_root && zsh scripts/run-and-deliver-project-lint.sh"

if [[ -n "$email_recipient" ]]; then
  command_string="$command_string --email ${(q)email_recipient}"
fi

command_string="$command_string $project_slug"

cat > "$plist_path" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.hexocortex.daily-lint.${project_slug}</string>

  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>-lc</string>
    <string>${command_string}</string>
  </array>

  <key>StartCalendarInterval</key>
  <dict>
    <key>Hour</key>
    <integer>$hour</integer>
    <key>Minute</key>
    <integer>$minute</integer>
  </dict>

  <key>StandardOutPath</key>
  <string>$repo_root/automations/launchd/${project_slug}.lint.stdout.log</string>

  <key>StandardErrorPath</key>
  <string>$repo_root/automations/launchd/${project_slug}.lint.stderr.log</string>

  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
EOF

echo "rendered launchd plist: $plist_path"
