#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

failed=0

section() {
  printf '\n%s\n' "$1"
  printf '%s\n' "${1//?/=}"
}

pass() {
  printf 'PASS  %s\n' "$1"
}

warn() {
  printf 'WARN  %s\n' "$1"
}

fail() {
  printf 'FAIL  %s\n' "$1"
  failed=1
}

need_command() {
  local command_name="$1"
  local required="$2"

  if command -v "$command_name" >/dev/null 2>&1; then
    pass "command available: $command_name"
    return
  fi

  if [[ "$required" == "required" ]]; then
    fail "missing required command: $command_name"
  else
    warn "missing optional command: $command_name"
  fi
}

run_check() {
  local label="$1"
  shift

  if "$@" >/tmp/hexocortex-template-check.out 2>/tmp/hexocortex-template-check.err; then
    pass "$label"
    return
  fi

  fail "$label"
  sed 's/^/      /' /tmp/hexocortex-template-check.err
}

section "Tooling"
need_command zsh required
need_command python3 required
need_command find required
need_command awk required
need_command sed required
need_command rg optional
need_command git optional
need_command codex optional
need_command pdfinfo optional
need_command pdftotext optional
need_command tesseract optional

section "Scripts"
run_check "shell syntax" zsh -n scripts/*.sh scripts/lib/*.sh
run_check "python syntax" python3 -m py_compile scripts/zotero-source-match.py

section "Starter Projects"
run_check "bootstrap" zsh scripts/bootstrap-openclaw.sh
run_check "example project health" zsh scripts/project-health-check.sh example-project
run_check "example link health" zsh scripts/link-health-check.sh example-project --summary
run_check "example source queue" zsh scripts/source-intake-queue.sh example-project
run_check "demo project health" zsh scripts/project-health-check.sh demo-project
run_check "demo link health" zsh scripts/link-health-check.sh demo-project --summary

section "Privacy Scan"
# Nathan/Hec greetings are intentional public easter eggs for the first trial.
# Keep this scan focused on private paths, old project residue, and full personal names.
privacy_patterns='Hector|/Users/hector|sinergia|swt-vr-methodology|engineered-experiences-thesis|PROZ|UZH|PUK|attn-hector'

if command -v rg >/dev/null 2>&1; then
  if rg -n "$privacy_patterns" . -g '!scripts/verify-template.sh' >/tmp/hexocortex-template-privacy.out 2>/dev/null; then
    fail "possible personal residue found"
    sed 's/^/      /' /tmp/hexocortex-template-privacy.out
  else
    pass "no obvious personal residue"
  fi
else
  warn "skipped privacy scan because rg is not installed"
fi

section "Result"
if [[ "$failed" -eq 0 ]]; then
  pass "template is ready for a first user trial"
  printf 'HELLO Nathan. Hec sends greetings and eternal love.\n'
  exit 0
fi

fail "template needs fixes before distribution"
exit 1
