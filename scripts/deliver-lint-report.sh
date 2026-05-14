#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

send_notification="yes"
email_recipient=""

usage() {
  cat <<'EOF'
usage: ./scripts/deliver-lint-report.sh [--no-notify] [--email RECIPIENT] <project-slug> <report-path>

Deliver a generated lint report with a local macOS notification and, optionally,
an email sent through Apple Mail.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-notify)
      send_notification="no"
      shift
      ;;
    --email)
      email_recipient="$2"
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

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

project_slug="$1"
report_path="$2"

if [[ ! -f "$report_path" ]]; then
  echo "report not found: $report_path" >&2
  exit 1
fi

report_name="$(basename "$report_path")"

extract_section_bullets() {
  local file_path="$1"
  local section_name="$2"

  awk -v section_name="$section_name" '
    $0 == "## " section_name {
      in_section = 1
      next
    }

    in_section && /^## / {
      exit
    }

    in_section && /^- / {
      print
    }
  ' "$file_path"
}

clean_first_finding() {
  local first_line="$1"

  first_line="${first_line#- }"
  first_line="${first_line//$'\r'/}"
  printf '%s\n' "$first_line"
}

summary_lines="$(extract_section_bullets "$report_path" "Agent Semantic Findings" | sed -n '1,3p')"
first_finding="$(printf '%s\n' "$summary_lines" | sed -n '1p')"
first_finding="$(clean_first_finding "$first_finding")"

if [[ -z "$first_finding" ]]; then
  first_finding="Lint report generated. Open the report for detailed findings."
fi

notification_title="Hexocortex Lint"
notification_subtitle="$project_slug"
notification_body="$first_finding"

if [[ "$send_notification" == "yes" ]]; then
  osascript - "$notification_title" "$notification_subtitle" "$notification_body" <<'APPLESCRIPT'
on run argv
  set notificationTitle to item 1 of argv
  set notificationSubtitle to item 2 of argv
  set notificationBody to item 3 of argv
  display notification notificationBody with title notificationTitle subtitle notificationSubtitle
end run
APPLESCRIPT
fi

if [[ -n "$email_recipient" ]]; then
  email_subject="Hexocortex lint | ${project_slug} | ${report_name:r}"
  email_body="Hexocortex generated a new lint report for ${project_slug}.\n\nReport path:\n${report_path}\n\nTop findings:\n${summary_lines:-"- none"}\n"

  osascript - "$email_recipient" "$email_subject" "$email_body" <<'APPLESCRIPT'
on run argv
  set recipientAddress to item 1 of argv
  set subjectLine to item 2 of argv
  set bodyText to item 3 of argv

  tell application "Mail"
    set outgoingMessage to make new outgoing message with properties {subject:subjectLine, content:bodyText, visible:false}
    tell outgoingMessage
      make new to recipient at end of to recipients with properties {address:recipientAddress}
      send
    end tell
  end tell
end run
APPLESCRIPT
fi

echo "delivered lint report: $report_path"
