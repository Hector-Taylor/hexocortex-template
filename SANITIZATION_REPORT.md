# Sanitization Report

Export created: 2026-05-04

Last hardened: 2026-05-14

## Included

- reusable root instructions
- reusable workflow docs
- reusable templates and schema docs
- portable project scaffolding scripts
- one empty starter project at `projects/example-project/`
- one generic miniature demo project at `projects/demo-project/`
- first-run setup and verification docs
- minimal stable Obsidian config files

## Excluded

- all original project corpora
- raw source files
- commonplace notes
- generated research outputs
- extraction caches
- root inbox and clipping folders
- launchd logs and rendered plists
- machine-local Obsidian workspace files
- personal constitution content
- private local paths and email addresses

## Generalized

- the personal review lane became `outputs/human-attention/`
- project examples use `example-project`
- the complete miniature uses only generic demo content
- absolute local links were replaced with repository-relative links
- the human profile was replaced with a fill-in constitution template
- docs were adjusted to avoid assuming a specific domain, collaborator, or research program

## Intentional Public Easter Eggs

- `Nathan` and `Hec` greetings are intentional public trial-recipient easter eggs.
- They are not sanitization residue and do not indicate private project content.

## Verification

Run:

```bash
./scripts/verify-template.sh
```

This checks required tools, script syntax, starter project health, demo project health, link health, source queues, and obvious personal residue.

## Known Limits

- Some scripts invoke `codex exec` when using agent-assisted lint or refresh modes. Those commands require Codex to be installed and configured.
- Optional Zotero matching expects a local Zotero SQLite database unless a custom `--db-path` is supplied.
- Optional meeting workflows assume there may be a separate live meeting or task system; users can adapt that to their own tools.
