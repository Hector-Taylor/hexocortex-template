#!/usr/bin/env python3
"""Match project draft/source URLs against a local Zotero library.

This is a read-only bridge for paper work when the Zotero local HTTP API is not
available. It does not edit Zotero or project notes.
"""

from __future__ import annotations

import argparse
import os
import re
import sqlite3
from dataclasses import dataclass, field
from pathlib import Path
from urllib.parse import urlparse


URL_RE = re.compile(r"https?://[^\s)\]>\"']+")
DOI_RE = re.compile(r"10\.\d{4,9}/[-._;()/:A-Z0-9]+", re.IGNORECASE)
PMC_RE = re.compile(r"PMC\d+", re.IGNORECASE)
PMID_RE = re.compile(r"pubmed\.ncbi\.nlm\.nih\.gov[/\-](\d+)", re.IGNORECASE)
NATURE_ARTICLE_RE = re.compile(r"s\d{5}-\d{3}-\d{5}-\d", re.IGNORECASE)


@dataclass
class ZoteroItem:
    item_id: int
    key: str
    item_type: str
    fields: dict[str, list[str]] = field(default_factory=dict)
    creators: list[str] = field(default_factory=list)

    @property
    def title(self) -> str:
        return first(self.fields.get("title")) or "(untitled)"

    @property
    def url(self) -> str:
        return first(self.fields.get("url")) or ""

    @property
    def doi(self) -> str:
        return first(self.fields.get("DOI")) or ""

    @property
    def year(self) -> str:
        date = first(self.fields.get("date")) or ""
        match = re.search(r"\b(19|20)\d{2}\b", date)
        return match.group(0) if match else ""

    @property
    def select_uri(self) -> str:
        return f"zotero://select/library/items/{self.key}"


@dataclass
class Candidate:
    label: str
    path: str
    source_kind: str
    url: str = ""
    identifiers: set[str] = field(default_factory=set)


def first(values: list[str] | None) -> str:
    if not values:
        return ""
    return values[0]


def repo_root() -> Path:
    return Path(__file__).resolve().parents[1]


def normalize_url(url: str) -> str:
    parsed = urlparse(clean_url(url))
    host = parsed.netloc.lower().removeprefix("www.")
    path = parsed.path.rstrip("/").lower()
    return f"{host}{path}"


def clean_url(url: str) -> str:
    cleaned = url.strip().replace(r"\_", "_")
    cleaned = re.sub(r"(\*\*|[.,;?!])+$", "", cleaned)
    return cleaned


def identifiers_from_text(text: str) -> set[str]:
    identifiers: set[str] = set()

    cleaned_text = text.replace(r"\_", "_")

    for doi in DOI_RE.findall(cleaned_text):
        normalized_doi = doi.split("?")[0].split("#")[0].rstrip(".,);]").lower()
        identifiers.add(normalized_doi)

    for pmc in PMC_RE.findall(cleaned_text):
        identifiers.add(pmc.upper())

    for pmid in PMID_RE.findall(cleaned_text):
        identifiers.add(f"PMID:{pmid}")

    for article_id in NATURE_ARTICLE_RE.findall(cleaned_text):
        identifiers.add(article_id.lower())

    return identifiers


def connect_zotero(db_path: Path) -> sqlite3.Connection:
    uri = f"file:{db_path}?mode=ro&immutable=1"
    return sqlite3.connect(uri, uri=True)


def load_zotero_items(db_path: Path) -> list[ZoteroItem]:
    conn = connect_zotero(db_path)
    conn.row_factory = sqlite3.Row

    rows = conn.execute(
        """
        select i.itemID, i.key, it.typeName, f.fieldName, v.value
        from items i
        join itemTypes it on it.itemTypeID = i.itemTypeID
        left join itemData d on d.itemID = i.itemID
        left join fieldsCombined f on f.fieldID = d.fieldID
        left join itemDataValues v on v.valueID = d.valueID
        order by i.itemID
        """
    )

    items: dict[int, ZoteroItem] = {}
    for row in rows:
        item_id = int(row["itemID"])
        item = items.setdefault(
            item_id,
            ZoteroItem(
                item_id=item_id,
                key=row["key"],
                item_type=row["typeName"],
            ),
        )

        field_name = row["fieldName"]
        value = row["value"]
        if field_name and value:
            item.fields.setdefault(field_name, []).append(str(value))

    creator_rows = conn.execute(
        """
        select ic.itemID, c.firstName, c.lastName
        from itemCreators ic
        join creators c on c.creatorID = ic.creatorID
        order by ic.itemID, ic.orderIndex
        """
    )

    for row in creator_rows:
        item = items.get(int(row["itemID"]))
        if not item:
            continue

        first_name = row["firstName"] or ""
        last_name = row["lastName"] or ""
        creator = " ".join(part for part in [first_name, last_name] if part).strip()
        if creator:
            item.creators.append(creator)

    conn.close()
    return list(items.values())


def collect_project_candidates(project_dir: Path) -> list[Candidate]:
    candidates: list[Candidate] = []
    draft_dir = project_dir / "work"
    wiki_dir = project_dir / "wiki"

    for md_path in sorted(draft_dir.glob("*.md")):
        text = md_path.read_text(encoding="utf-8", errors="replace")
        urls_by_normalized_value = {
            normalize_url(url): clean_url(url)
            for url in URL_RE.findall(text)
            if normalize_url(url)
        }
        for url in sorted(urls_by_normalized_value.values()):
            candidates.append(
                Candidate(
                    label=url,
                    path=str(md_path.relative_to(repo_root())),
                    source_kind="draft-url",
                    url=url,
                    identifiers=identifiers_from_text(url),
                )
            )

    for md_path in sorted((wiki_dir / "source-notes").glob("*.md")):
        text = md_path.read_text(encoding="utf-8", errors="replace")
        title = extract_note_title(text) or md_path.stem
        source_paths = extract_source_paths(text)
        identifiers = identifiers_from_text(text + "\n" + md_path.name)
        candidates.append(
            Candidate(
                label=title,
                path=str(md_path.relative_to(repo_root())),
                source_kind="source-note",
                url=first(source_paths),
                identifiers=identifiers,
            )
        )

    return candidates


def extract_note_title(text: str) -> str:
    frontmatter_match = re.search(r'^title:\s*["\']?(.+?)["\']?\s*$', text, re.MULTILINE)
    if frontmatter_match:
        return frontmatter_match.group(1).strip().strip('"').strip("'")

    for line in text.splitlines():
        if line.startswith("# ") and line.strip().lower() != "# summary":
            return line[2:].strip()
    return ""


def extract_source_paths(text: str) -> list[str]:
    paths: list[str] = []
    for line in text.splitlines():
        if "source path" not in line.lower() and "source:" not in line.lower():
            continue
        paths.extend(URL_RE.findall(line))
        paths.extend(re.findall(r"projects/[^\s)>]+", line))
    return paths


def score_item(candidate: Candidate, item: ZoteroItem) -> tuple[int, list[str]]:
    score = 0
    reasons: list[str] = []

    candidate_url = normalize_url(candidate.url) if candidate.url.startswith("http") else ""
    item_url = normalize_url(item.url) if item.url else ""

    if candidate_url and item_url and candidate_url == item_url:
        score += 100
        reasons.append("url")

    item_text = "\n".join(
        [
            item.title,
            item.url,
            item.doi,
            " ".join(item.creators),
        ]
    ).lower()

    for identifier in candidate.identifiers:
        normalized = identifier.lower()
        if normalized and normalized in item_text:
            score += 60
            reasons.append(identifier)

    label_words = significant_words(candidate.label)
    title_words = significant_words(item.title)
    overlap = label_words & title_words
    if len(overlap) >= 4:
        score += min(40, len(overlap) * 5)
        reasons.append(f"title-overlap:{len(overlap)}")

    if item.item_type in {"attachment", "annotation", "note"} and score > 0:
        score = max(1, score - 30)
        reasons.append(f"demote:{item.item_type}")

    return score, reasons


def significant_words(text: str) -> set[str]:
    words = {
        word.lower()
        for word in re.findall(r"[A-Za-z][A-Za-z0-9-]{3,}", text)
    }
    stop = {
        "with",
        "from",
        "that",
        "this",
        "into",
        "using",
        "toward",
        "towards",
        "articles",
        "source",
        "notes",
        "html",
    }
    return words - stop


def best_matches(candidate: Candidate, items: list[ZoteroItem], limit: int = 3) -> list[tuple[int, list[str], ZoteroItem]]:
    matches: list[tuple[int, list[str], ZoteroItem]] = []
    for item in items:
        score, reasons = score_item(candidate, item)
        if score > 0:
            matches.append((score, reasons, item))

    matches.sort(key=lambda match: match[0], reverse=True)
    return matches[:limit]


def render_report(project_slug: str, db_path: Path, candidates: list[Candidate], items: list[ZoteroItem]) -> str:
    matched = 0
    sections: list[str] = []

    for candidate in candidates:
        matches = best_matches(candidate, items)
        if matches and matches[0][0] >= 40:
            matched += 1
            match_lines = []
            for score, reasons, item in matches:
                if score < 30:
                    continue
                creator = item.creators[0] if item.creators else ""
                label_bits = [item.key, item.title]
                if creator or item.year:
                    label_bits.append(f"{creator} {item.year}".strip())
                if item.doi:
                    label_bits.append(f"doi:{item.doi}")
                label_bits.append(item.select_uri)
                match_lines.append(
                    f"  - score {score} ({', '.join(reasons)}): " + " | ".join(label_bits)
                )

            sections.append(
                "\n".join(
                    [
                        f"- {candidate.source_kind}: `{candidate.label}`",
                        f"  - path: `{candidate.path}`",
                        *match_lines,
                    ]
                )
            )
        else:
            sections.append(
                "\n".join(
                    [
                        f"- {candidate.source_kind}: `{candidate.label}`",
                        f"  - path: `{candidate.path}`",
                        "  - match: none above threshold",
                    ]
                )
            )

    return "\n".join(
        [
            "# Zotero Source Match Report",
            "",
            f"- project: `{project_slug}`",
            f"- zotero database: `{db_path}`",
            f"- zotero items scanned: `{len(items)}`",
            f"- project candidates scanned: `{len(candidates)}`",
            f"- candidates with likely matches: `{matched}`",
            "",
            "## Matches",
            "",
            *sections,
            "",
            "## How To Use",
            "",
            "- Treat this as a triage report, not a citation authority.",
            "- Prefer exact URL, DOI, PMID, or PMC matches over title-overlap matches.",
            "- Use the Zotero key and `zotero://select/...` URI to inspect the item before changing manuscript citations.",
            "- Once Zotero's local API or MCP is live, verify metadata and full text through Zotero before final citation cleanup.",
        ]
    )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project_slug", help="Project slug under projects/")
    parser.add_argument(
        "--zotero-db",
        default=os.path.expanduser("~/Zotero/zotero.sqlite"),
        help="Path to zotero.sqlite",
    )
    parser.add_argument("--output", help="Optional report path")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    root = repo_root()
    project_dir = root / "projects" / args.project_slug
    db_path = Path(args.zotero_db).expanduser()

    if not project_dir.is_dir():
        raise SystemExit(f"missing project directory: {project_dir}")
    if not db_path.is_file():
        raise SystemExit(f"missing Zotero database: {db_path}")

    items = load_zotero_items(db_path)
    candidates = collect_project_candidates(project_dir)
    report = render_report(args.project_slug, db_path, candidates, items)

    if args.output:
        output_path = Path(args.output)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        output_path.write_text(report + "\n", encoding="utf-8")
    else:
        print(report)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
