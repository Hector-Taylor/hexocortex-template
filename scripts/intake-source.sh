#!/bin/zsh

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

dry_run="no"
force_regeneration="no"
move_source="no"
process_in_place="no"
ocr_languages="${HEXOCORTEX_TESSERACT_LANGS:-eng}"
current_year="$(date +%Y)"

usage() {
  cat <<'EOF'
usage: ./scripts/intake-source.sh [--dry-run] [--force] [--move] [--in-place] <project-slug> <source-file>

Options:
- --dry-run   show what would happen without writing files
- --force     recreate metadata, text, and source-note artifacts when they already exist
- --move      remove the original file after copying it into raw/sources
- --in-place  process a file that is already inside projects/<slug>/raw/sources/
EOF
}

slugify() {
  local raw_value="$1"
  local lowered

  lowered="$(printf '%s' "$raw_value" | tr '[:upper:]' '[:lower:]')"
  lowered="$(printf '%s' "$lowered" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/-{2,}/-/g')"

  if [[ -z "$lowered" ]]; then
    lowered="source"
  fi

  printf '%s' "$lowered"
}

yaml_quote() {
  local value="$1"

  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  printf '"%s"' "$value"
}

yaml_inline_list_from_array() {
  local -a values=("$@")
  local -a quoted_values=()
  local value

  for value in "${values[@]}"; do
    quoted_values+=("$(yaml_quote "$value")")
  done

  printf '%s' "${(j:, :)quoted_values}"
}

trim_whitespace() {
  printf '%s' "$1" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//'
}

normalize_space() {
  printf '%s' "$1" | tr '\n' ' ' | sed -E 's/[[:space:]]+/ /g; s/^[[:space:]]+//; s/[[:space:]]+$//'
}

strip_wrapping_markup() {
  local value="$1"

  value="$(printf '%s' "$value" | sed -E 's/\[\[([^][]+)\]\]/\1/g')"
  value="$(printf '%s' "$value" | sed -E 's/\[([^][]+)\]\([^)]+\)/\1/g')"
  value="$(printf '%s' "$value" | sed -E 's/^"(.*)"$/\1/; s/^'"'"'(.*)'"'"'$/\1/')"

  printf '%s' "$value"
}

normalize_title_candidate() {
  local raw_title="$1"
  local normalized_title

  normalized_title="$(strip_wrapping_markup "$raw_title")"
  normalized_title="$(printf '%s' "$normalized_title" | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}--[0-9]{6}--//')"
  normalized_title="$(printf '%s' "$normalized_title" | sed -E 's/_+/ /g')"

  if [[ "$normalized_title" != *" "* && "$normalized_title" == *-* ]]; then
    normalized_title="$(printf '%s' "$normalized_title" | sed -E 's/-+/ /g')"
  fi

  normalized_title="$(normalize_space "$normalized_title")"
  printf '%s' "$normalized_title"
}

normalize_author_candidate() {
  local raw_author="$1"
  local normalized_author

  normalized_author="$(strip_wrapping_markup "$raw_author")"
  normalized_author="$(printf '%s' "$normalized_author" | sed -E 's/^[[:space:]]*-[[:space:]]*//')"
  normalized_author="$(printf '%s' "$normalized_author" | sed -E 's/[[:space:]]*<sup>[^<]*<\/sup>//g')"
  normalized_author="$(printf '%s' "$normalized_author" | sed -E 's/[[:space:]]*[✉*]+$//')"
  normalized_author="$(normalize_space "$normalized_author")"

  printf '%s' "$normalized_author"
}

normalize_document_type() {
  local extension="$1"

  case "$extension" in
    md|markdown)
      printf 'markdown'
      ;;
    htm)
      printf 'html'
      ;;
    *)
      printf '%s' "${extension:-file}"
      ;;
  esac
}

python_cmd() {
  if command -v python3 >/dev/null 2>&1; then
    printf 'python3'
    return 0
  fi

  if command -v python >/dev/null 2>&1; then
    printf 'python'
    return 0
  fi

  return 1
}

normalize_doi_candidate() {
  local doi_value="$1"

  doi_value="$(printf '%s' "$doi_value" | tr '[:upper:]' '[:lower:]')"
  doi_value="$(printf '%s' "$doi_value" | sed -E 's#^https?://(dx\.)?doi\.org/##; s#^doi:[[:space:]]*##')"
  doi_value="$(printf '%s' "$doi_value" | sed -E 's#^[<( \[]+##; s#[>),.;:]+$##')"
  doi_value="$(trim_whitespace "$doi_value")"

  printf '%s' "$doi_value"
}

extract_first_doi_from_text() {
  local raw_text="$1"
  local doi_match

  doi_match="$(printf '%s' "$raw_text" | grep -Eio '((https?://(dx\.)?doi\.org/)?10\.[0-9]{4,9}/[-._;()/:A-Za-z0-9]+)' | head -n 1 || true)"

  if [[ -z "$doi_match" ]]; then
    return 0
  fi

  normalize_doi_candidate "$doi_match"
}

extract_first_year_from_text() {
  local raw_text="$1"
  local year_match

  year_match="$(printf '%s' "$raw_text" | grep -Eo '(19|20)[0-9]{2}' | head -n 1 || true)"

  if [[ -z "$year_match" ]]; then
    return 0
  fi

  if [[ "$year_match" -lt 1900 || "$year_match" -gt $((current_year + 1)) ]]; then
    return 0
  fi

  printf '%s' "$year_match"
}

extract_year_from_date_like_value() {
  local raw_value="$1"
  local year_match

  year_match="$(printf '%s' "$raw_value" | grep -Eo '(19|20)[0-9]{2}' | head -n 1 || true)"

  if [[ -z "$year_match" ]]; then
    return 0
  fi

  if [[ "$year_match" -lt 1900 || "$year_match" -gt $((current_year + 1)) ]]; then
    return 0
  fi

  printf '%s' "$year_match"
}

extract_year_from_filename() {
  local file_stem="$1"
  local year_match

  year_match="$(printf '%s' "$file_stem" | grep -Eo '(19|20)[0-9]{2}' | head -n 1 || true)"

  if [[ -z "$year_match" ]]; then
    return 0
  fi

  if [[ "$year_match" -lt 1900 || "$year_match" -gt $((current_year + 1)) ]]; then
    return 0
  fi

  printf '%s' "$year_match"
}

resolve_project_dir() {
  local project_arg="$1"

  if [[ -d "$project_arg" ]]; then
    (cd "$project_arg" && pwd)
    return
  fi

  if [[ -d "projects/$project_arg" ]]; then
    (cd "projects/$project_arg" && pwd)
    return
  fi

  echo "project not found: $project_arg" >&2
  exit 1
}

resolve_source_path() {
  local source_path_input="$1"
  local source_dir
  local source_name

  if [[ ! -f "$source_path_input" ]]; then
    echo "source file not found: $source_path_input" >&2
    exit 1
  fi

  source_dir="$(cd "$(dirname "$source_path_input")" && pwd)"
  source_name="$(basename "$source_path_input")"

  printf '%s/%s\n' "$source_dir" "$source_name"
}

path_is_within_dir() {
  local candidate="$1"
  local root_dir="$2"

  [[ "$candidate" == "$root_dir" || "$candidate" == "$root_dir/"* ]]
}

display_path() {
  local absolute_path="$1"

  if path_is_within_dir "$absolute_path" "$repo_root"; then
    printf '%s' "${absolute_path#$repo_root/}"
    return
  fi

  printf '%s' "$absolute_path"
}

extract_pdfinfo_field() {
  local info_file="$1"
  local key="$2"

  awk -v key="$key" '
    index($0, key ":") == 1 {
      sub("^[^:]*:[[:space:]]*", "")
      print
      exit
    }
  ' "$info_file"
}

has_yaml_frontmatter() {
  local source_file="$1"
  local first_line

  first_line="$(sed -n '1p' "$source_file" 2>/dev/null || true)"
  [[ "$first_line" == "---" ]]
}

extract_frontmatter_scalar() {
  local source_file="$1"
  local key="$2"

  awk -v key="$key" '
    NR == 1 && $0 == "---" {
      in_frontmatter = 1
      next
    }

    in_frontmatter && $0 == "---" {
      exit
    }

    in_frontmatter && $0 ~ ("^" key ":[[:space:]]*") {
      sub("^" key ":[[:space:]]*", "", $0)
      print
      exit
    }
  ' "$source_file"
}

extract_frontmatter_list() {
  local source_file="$1"
  local key="$2"

  awk -v key="$key" '
    NR == 1 && $0 == "---" {
      in_frontmatter = 1
      next
    }

    in_frontmatter && $0 == "---" {
      exit
    }

    in_frontmatter && $0 ~ ("^" key ":[[:space:]]*$") {
      in_list = 1
      next
    }

    in_list && $0 ~ /^[[:space:]]*-[[:space:]]*/ {
      sub(/^[[:space:]]*-[[:space:]]*/, "", $0)
      print
      next
    }

    in_list {
      exit
    }
  ' "$source_file"
}

extract_markdown_heading_title() {
  local source_file="$1"

  awk '
    NR == 1 && $0 == "---" {
      in_frontmatter = 1
      next
    }

    in_frontmatter && $0 == "---" {
      in_frontmatter = 0
      next
    }

    !in_frontmatter && $0 ~ /^# / {
      sub(/^# /, "", $0)
      print
      exit
    }
  ' "$source_file"
}

extract_html_metadata_lines() {
  local source_file="$1"
  local py

  py="$(python_cmd)" || return 1

  "$py" - "$source_file" <<'PY'
import sys
from html.parser import HTMLParser

path = sys.argv[1]

class Parser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_title = False
        self.title_parts = []
        self.meta = {}

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag.lower() == "title":
            self.in_title = True
            return

        if tag.lower() != "meta":
            return

        content = attrs.get("content")
        if not content:
            return

        for key in ("name", "property"):
            meta_name = attrs.get(key)
            if not meta_name:
                continue
            self.meta.setdefault(meta_name.lower(), []).append(content)

    def handle_endtag(self, tag):
        if tag.lower() == "title":
            self.in_title = False

    def handle_data(self, data):
        if self.in_title:
            self.title_parts.append(data)

parser = Parser()
with open(path, "r", encoding="utf-8", errors="ignore") as handle:
    parser.feed(handle.read())

title = " ".join(part.strip() for part in parser.title_parts if part.strip())
if title:
    print(f"title={title}")

for key in ("citation_title", "dc.title", "og:title"):
    for value in parser.meta.get(key, []):
        print(f"{key}={value}")

for value in parser.meta.get("citation_author", []):
    print(f"author={value}")

for key in ("citation_publication_date", "citation_date", "article:published_time"):
    for value in parser.meta.get(key, []):
        print(f"published={value}")

for key in ("citation_doi",):
    for value in parser.meta.get(key, []):
        print(f"doi={value}")

for key in ("citation_public_url", "og:url", "citation_full_html_url", "citation_abstract_html_url"):
    for value in parser.meta.get(key, []):
        print(f"url={value}")
PY
}

extract_text_from_html_with_python() {
  local source_path="$1"
  local text_path="$2"
  local py

  py="$(python_cmd)" || return 1

  "$py" - "$source_path" "$text_path" <<'PY'
import re
import sys
from html import unescape
from html.parser import HTMLParser

source_path, text_path = sys.argv[1], sys.argv[2]

class TextExtractor(HTMLParser):
    block_tags = {
        "p", "div", "section", "article", "br", "li", "ul", "ol", "h1", "h2", "h3",
        "h4", "h5", "h6", "tr", "table", "header", "footer", "main", "aside"
    }

    def __init__(self):
        super().__init__()
        self.skip_depth = 0
        self.parts = []

    def handle_starttag(self, tag, attrs):
        tag = tag.lower()
        if tag in {"script", "style", "noscript"}:
            self.skip_depth += 1
            return
        if self.skip_depth == 0 and tag in self.block_tags:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        tag = tag.lower()
        if tag in {"script", "style", "noscript"} and self.skip_depth > 0:
            self.skip_depth -= 1
            return
        if self.skip_depth == 0 and tag in self.block_tags:
            self.parts.append("\n")

    def handle_data(self, data):
        if self.skip_depth == 0:
            self.parts.append(data)

extractor = TextExtractor()
with open(source_path, "r", encoding="utf-8", errors="ignore") as handle:
    extractor.feed(handle.read())

text = unescape("".join(extractor.parts))
text = re.sub(r"\r", "\n", text)
text = re.sub(r"\n{3,}", "\n\n", text)
text = re.sub(r"[ \t]+", " ", text)
text = re.sub(r" *\n *", "\n", text)
text = text.strip()

with open(text_path, "w", encoding="utf-8") as handle:
    handle.write(text)
    if text:
        handle.write("\n")
PY
}

read_text_without_frontmatter() {
  local source_file="$1"

  awk '
    NR == 1 && $0 == "---" {
      in_frontmatter = 1
      next
    }

    in_frontmatter && $0 == "---" {
      in_frontmatter = 0
      next
    }

    !in_frontmatter {
      print
    }
  ' "$source_file"
}

append_unique_author() {
  local author_candidate="$1"
  local normalized_author
  local existing_author

  normalized_author="$(normalize_author_candidate "$author_candidate")"

  if [[ -z "$normalized_author" ]]; then
    return
  fi

  for existing_author in "${author_entries[@]}"; do
    if [[ "$existing_author" == "$normalized_author" ]]; then
      return
    fi
  done

  author_entries+=("$normalized_author")
}

add_authors_from_raw_field() {
  local raw_field="$1"
  local normalized_field
  local author_candidate

  normalized_field="$(printf '%s' "$raw_field" | tr '\n' ';')"
  normalized_field="$(printf '%s' "$normalized_field" | sed -E 's/[[:space:]]+[Aa][Nn][Dd][[:space:]]+/;/g; s/[|]+/;/g')"

  while IFS= read -r author_candidate; do
    if [[ -z "$(trim_whitespace "$author_candidate")" ]]; then
      continue
    fi

    append_unique_author "$author_candidate"
  done < <(printf '%s\n' "$normalized_field" | tr ';' '\n')
}

ensure_project_dirs() {
  local project_dir="$1"

  mkdir -p \
    "$project_dir/raw/sources" \
    "$project_dir/.cache/text" \
    "$project_dir/.cache/metadata" \
    "$project_dir/wiki/source-notes"
}

write_pending_text_placeholder() {
  local text_path="$1"
  local archive_path="$2"
  local message="$3"

  cat > "$text_path" <<EOF
$message
$archive_path
EOF
}

count_words() {
  local text_file="$1"
  wc -w < "$text_file" | tr -d ' '
}

count_lines() {
  local text_file="$1"
  wc -l < "$text_file" | tr -d ' '
}

is_useful_text_artifact() {
  local text_file="$1"
  local detected_word_count
  local detected_line_count

  if [[ ! -s "$text_file" ]]; then
    return 1
  fi

  detected_word_count="$(count_words "$text_file")"
  detected_line_count="$(count_lines "$text_file")"

  if [[ "$detected_word_count" -ge 200 ]]; then
    return 0
  fi

  if [[ "$detected_word_count" -ge 50 && "$detected_line_count" -ge 20 ]]; then
    return 0
  fi

  return 1
}

extract_text_with_pdftotext() {
  local pdf_path="$1"
  local text_path="$2"

  if ! command -v pdftotext >/dev/null 2>&1; then
    return 1
  fi

  pdftotext -layout "$pdf_path" "$text_path" >/dev/null 2>&1
}

extract_text_with_tesseract() {
  local pdf_path="$1"
  local text_path="$2"
  local temp_dir
  local page_image
  local page_output_base
  local page_output_text
  local saw_page="no"

  if ! command -v pdftoppm >/dev/null 2>&1; then
    return 1
  fi

  if ! command -v tesseract >/dev/null 2>&1; then
    return 1
  fi

  temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/hexocortex-ocr.XXXXXX")"

  if ! pdftoppm -r 300 -png "$pdf_path" "$temp_dir/page" >/dev/null 2>&1; then
    rm -rf "$temp_dir"
    return 1
  fi

  : > "$text_path"

  for page_image in "$temp_dir"/page-*.png; do
    if [[ ! -e "$page_image" ]]; then
      continue
    fi

    saw_page="yes"
    page_output_base="${page_image%.png}"

    if tesseract "$page_image" "$page_output_base" -l "$ocr_languages" quiet >/dev/null 2>&1; then
      page_output_text="${page_output_base}.txt"

      if [[ -s "$page_output_text" ]]; then
        cat "$page_output_text" >> "$text_path"
        printf '\n\n' >> "$text_path"
      fi
    fi
  done

  rm -rf "$temp_dir"

  if [[ "$saw_page" != "yes" || ! -s "$text_path" ]]; then
    return 1
  fi

  return 0
}

extract_text_with_textutil() {
  local source_path="$1"
  local text_path="$2"

  if ! command -v textutil >/dev/null 2>&1; then
    return 1
  fi

  textutil -convert txt -stdout -- "$source_path" > "$text_path" 2>/dev/null
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      dry_run="yes"
      shift
      ;;
    --force)
      force_regeneration="yes"
      shift
      ;;
    --move)
      move_source="yes"
      shift
      ;;
    --in-place)
      process_in_place="yes"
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

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

project_dir="$(resolve_project_dir "$1")"
source_path="$(resolve_source_path "$2")"
project_slug="${project_dir:t}"
project_sources_dir="$project_dir/raw/sources"

ensure_project_dirs "$project_dir"

if [[ "$process_in_place" == "yes" && "$move_source" == "yes" ]]; then
  echo "--move cannot be used with --in-place" >&2
  exit 1
fi

if [[ "$process_in_place" == "yes" ]] && ! path_is_within_dir "$source_path" "$project_sources_dir"; then
  echo "--in-place requires a file that already lives inside $project_sources_dir" >&2
  exit 1
fi

if [[ "$process_in_place" == "no" ]] && path_is_within_dir "$source_path" "$project_sources_dir"; then
  echo "source already lives inside $project_sources_dir; rerun with --in-place" >&2
  exit 1
fi

source_file_name="$(basename "$source_path")"

if [[ "$source_file_name" == *.* ]]; then
  source_stem="${source_file_name%.*}"
  source_ext="${source_file_name##*.}"
else
  source_stem="$source_file_name"
  source_ext=""
fi

source_ext_lower="${source_ext:l}"
today="$(date +%F)"
timestamp="$(date +%H%M%S)"
source_slug="$(slugify "$source_stem")"

if [[ "$process_in_place" == "yes" ]]; then
  archive_file_name="$source_file_name"
  archive_path="$source_path"
  original_path="$source_path"
else
  archive_file_name="${today}--${timestamp}--${source_slug}"

  if [[ -n "$source_ext_lower" ]]; then
    archive_file_name="${archive_file_name}.${source_ext_lower}"
  fi

  archive_path="$project_sources_dir/$archive_file_name"
  original_path="$source_path"
fi

metadata_path="$project_dir/.cache/metadata/${archive_file_name}.md"
text_path="$project_dir/.cache/text/${archive_file_name}.txt"
source_note_path="$project_dir/wiki/source-notes/${archive_file_name}.md"
pdfinfo_path="$project_dir/.cache/metadata/${archive_file_name}.pdfinfo"

if [[ "$force_regeneration" != "yes" ]]; then
  if [[ -e "$archive_path" && "$process_in_place" != "yes" ]]; then
    echo "archive target already exists: $archive_path" >&2
    exit 1
  fi

  if [[ -e "$metadata_path" || -e "$text_path" || -e "$source_note_path" ]]; then
    echo "artifact set already exists; rerun with --force to regenerate it" >&2
    exit 1
  fi
fi

if [[ "$dry_run" == "yes" ]]; then
  cat <<EOF
dry run
=======

Mode:
- in-place processing: $process_in_place
- move original after intake: $move_source
- force regeneration: $force_regeneration

Would read:
- $source_path

Would archive:
- $archive_path

Would create:
- $metadata_path
- $text_path
- $source_note_path
EOF
  exit 0
fi

if [[ "$process_in_place" == "no" ]]; then
  cp "$source_path" "$archive_path"
fi

document_type="$(normalize_document_type "$source_ext_lower")"
source_title="$(normalize_title_candidate "$source_stem")"
source_year=""
source_doi=""
source_url=""
page_count=""
word_count=""
line_count=""
text_status="pending"
metadata_status="draft"
summary_line="Intake completed. Read the source and replace this stub with a real summary."
file_size_bytes="$(wc -c < "$archive_path" | tr -d ' ')"
metadata_notes=()
author_entries=()

rm -f "$text_path"
rm -f "$metadata_path"
rm -f "$source_note_path"

if [[ "$source_ext_lower" == "md" || "$source_ext_lower" == "markdown" ]]; then
  if has_yaml_frontmatter "$archive_path"; then
    frontmatter_title="$(extract_frontmatter_scalar "$archive_path" "title")"
    frontmatter_source="$(extract_frontmatter_scalar "$archive_path" "source")"
    frontmatter_source_url="$(extract_frontmatter_scalar "$archive_path" "source_url")"
    frontmatter_published="$(extract_frontmatter_scalar "$archive_path" "published")"
    frontmatter_authors_scalar="$(extract_frontmatter_scalar "$archive_path" "author")"

    if [[ -n "$(trim_whitespace "$frontmatter_title")" ]]; then
      source_title="$(normalize_title_candidate "$frontmatter_title")"
      metadata_notes+=("title normalized from markdown frontmatter")
    fi

    if [[ -n "$(trim_whitespace "$frontmatter_source_url")" ]]; then
      source_url="$(trim_whitespace "$(strip_wrapping_markup "$frontmatter_source_url")")"
    elif [[ -n "$(trim_whitespace "$frontmatter_source")" ]]; then
      source_url="$(trim_whitespace "$(strip_wrapping_markup "$frontmatter_source")")"
    fi

    if [[ -n "$source_url" ]]; then
      metadata_notes+=("source url captured from markdown frontmatter")
    fi

    if [[ -n "$(trim_whitespace "$frontmatter_published")" ]]; then
      frontmatter_year="$(extract_year_from_date_like_value "$frontmatter_published")"

      if [[ -n "$frontmatter_year" ]]; then
        source_year="$frontmatter_year"
        metadata_notes+=("year captured from markdown frontmatter")
      fi
    fi

    while IFS= read -r frontmatter_author_entry; do
      append_unique_author "$frontmatter_author_entry"
    done < <(extract_frontmatter_list "$archive_path" "author")

    if [[ "${#author_entries[@]}" -eq 0 && -n "$(trim_whitespace "$frontmatter_authors_scalar")" ]]; then
      add_authors_from_raw_field "$frontmatter_authors_scalar"
    fi

    if [[ "${#author_entries[@]}" -gt 0 ]]; then
      metadata_notes+=("authors normalized from markdown frontmatter")
    fi
  fi

  if [[ -z "$source_title" ]]; then
    markdown_heading_title="$(extract_markdown_heading_title "$archive_path")"

    if [[ -n "$(trim_whitespace "$markdown_heading_title")" ]]; then
      source_title="$(normalize_title_candidate "$markdown_heading_title")"
      metadata_notes+=("title captured from markdown heading")
    fi
  fi
fi

if [[ "$source_ext_lower" == "html" || "$source_ext_lower" == "htm" || "$source_ext_lower" == "webarchive" ]]; then
  while IFS= read -r metadata_line; do
    metadata_key="${metadata_line%%=*}"
    metadata_value="${metadata_line#*=}"

    case "$metadata_key" in
      citation_title|dc.title|og:title)
        if [[ -n "$(trim_whitespace "$metadata_value")" ]]; then
          source_title="$(normalize_title_candidate "$metadata_value")"
        fi
        ;;
      author)
        append_unique_author "$metadata_value"
        ;;
      published)
        if [[ -z "$source_year" && -n "$(trim_whitespace "$metadata_value")" ]]; then
          html_year="$(extract_year_from_date_like_value "$metadata_value")"
          if [[ -n "$html_year" ]]; then
            source_year="$html_year"
          fi
        fi
        ;;
      doi)
        if [[ -z "$source_doi" && -n "$(trim_whitespace "$metadata_value")" ]]; then
          html_doi="$(normalize_doi_candidate "$metadata_value")"
          if [[ -n "$html_doi" ]]; then
            source_doi="$html_doi"
          fi
        fi
        ;;
      url)
        if [[ -z "$source_url" && -n "$(trim_whitespace "$metadata_value")" ]]; then
          source_url="$(trim_whitespace "$metadata_value")"
        fi
        ;;
      title)
        if [[ "$source_title" == "$(normalize_title_candidate "$source_stem")" && -n "$(trim_whitespace "$metadata_value")" ]]; then
          source_title="$(normalize_title_candidate "$metadata_value")"
        fi
        ;;
    esac
  done < <(extract_html_metadata_lines "$archive_path" || true)

  if [[ "${#author_entries[@]}" -gt 0 ]]; then
    metadata_notes+=("authors normalized from html metadata")
  fi

  if [[ "$source_title" != "$(normalize_title_candidate "$source_stem")" ]]; then
    metadata_notes+=("title normalized from html metadata")
  fi

  if [[ -n "$source_doi" ]]; then
    metadata_notes+=("doi normalized from html metadata")
  fi

  if [[ -n "$source_url" ]]; then
    metadata_notes+=("source url captured from html metadata")
  fi

  if [[ -n "$source_year" ]]; then
    metadata_notes+=("year captured from html metadata")
  fi
fi

if [[ "$source_ext_lower" == "pdf" ]]; then
  extracted_useful_text="no"
  extracted_sparse_text="no"
  temp_text_path=""

  rm -f "$pdfinfo_path"

  if command -v pdfinfo >/dev/null 2>&1; then
    if pdfinfo "$archive_path" > "$pdfinfo_path" 2>/dev/null; then
      pdf_title="$(extract_pdfinfo_field "$pdfinfo_path" "Title")"
      pdf_author="$(extract_pdfinfo_field "$pdfinfo_path" "Author")"
      pdf_subject="$(extract_pdfinfo_field "$pdfinfo_path" "Subject")"
      pdf_creation_date="$(extract_pdfinfo_field "$pdfinfo_path" "CreationDate")"
      pdf_pages="$(extract_pdfinfo_field "$pdfinfo_path" "Pages")"

      if [[ -n "$(trim_whitespace "$pdf_title")" ]]; then
        source_title="$(normalize_title_candidate "$pdf_title")"
      fi

      if [[ -n "$(trim_whitespace "$pdf_author")" ]]; then
        add_authors_from_raw_field "$pdf_author"
      fi

      if [[ -n "$pdf_pages" ]]; then
        page_count="$pdf_pages"
      fi

      if [[ -z "$source_year" && -n "$(trim_whitespace "$pdf_creation_date")" ]]; then
        creation_year="$(extract_year_from_date_like_value "$pdf_creation_date")"

        if [[ -n "$creation_year" ]]; then
          source_year="$creation_year"
        fi
      fi

      if [[ -z "$source_doi" && -n "$(trim_whitespace "$pdf_subject")" ]]; then
        doi_from_subject="$(extract_first_doi_from_text "$pdf_subject")"

        if [[ -n "$doi_from_subject" ]]; then
          source_doi="$doi_from_subject"
        fi
      fi

      metadata_notes+=("pdfinfo captured at $(display_path "$pdfinfo_path")")
    else
      metadata_notes+=("pdfinfo failed")
      rm -f "$pdfinfo_path"
    fi
  else
    metadata_notes+=("pdfinfo unavailable")
  fi

  temp_text_path="$(mktemp "${TMPDIR:-/tmp}/hexocortex-pdftext.XXXXXX")"

  if extract_text_with_pdftotext "$archive_path" "$temp_text_path"; then
    if is_useful_text_artifact "$temp_text_path"; then
      mv "$temp_text_path" "$text_path"
      extracted_useful_text="yes"
      text_status="extracted_basic"
      metadata_notes+=("pdftotext captured layout-aware text")
    else
      mv "$temp_text_path" "$text_path"
      extracted_sparse_text="yes"
      metadata_notes+=("pdftotext output was sparse")
    fi
  else
    rm -f "$temp_text_path"
    metadata_notes+=("pdftotext failed or was unavailable")
  fi

  if [[ "$extracted_useful_text" == "yes" ]]; then
    metadata_status="needs_review"
    summary_line="Intake completed. Basic PDF text extraction and metadata capture ran successfully."
  elif extract_text_with_tesseract "$archive_path" "$text_path"; then
    text_status="extracted_ocr"
    metadata_status="needs_review"
    summary_line="Intake completed. OCR fallback ran because direct PDF text extraction was missing or sparse."
    metadata_notes+=("OCR fallback ran with pdftoppm and tesseract")
  elif [[ "$extracted_sparse_text" == "yes" ]]; then
    text_status="extracted_sparse"
    metadata_status="needs_review"
    summary_line="Intake completed. Direct PDF text extraction produced only sparse text, and OCR fallback was unavailable or failed."
    metadata_notes+=("OCR fallback unavailable or failed")
  else
    write_pending_text_placeholder "$text_path" "$archive_path" "Text extraction pending for:"
    text_status="pending"
    metadata_status="needs_review"
    summary_line="Intake completed. PDF text extraction could not produce usable text."
    metadata_notes+=("OCR fallback unavailable or failed")
  fi
elif [[ "$source_ext_lower" == "md" || "$source_ext_lower" == "markdown" || "$source_ext_lower" == "txt" ]]; then
  cp "$archive_path" "$text_path"
  text_status="native_text"
  metadata_status="needs_review"
  summary_line="Intake completed. Source text is directly available."
elif [[ "$source_ext_lower" == "html" || "$source_ext_lower" == "htm" || "$source_ext_lower" == "webarchive" ]]; then
  if extract_text_from_html_with_python "$archive_path" "$text_path"; then
    text_status="converted_text"
    metadata_status="needs_review"
    summary_line="Intake completed. Text was extracted from the saved HTML source."
    metadata_notes+=("python html extraction converted source text")
  elif extract_text_with_textutil "$archive_path" "$text_path"; then
    text_status="converted_text"
    metadata_status="needs_review"
    summary_line="Intake completed. Text was converted from the source document with textutil."
    metadata_notes+=("textutil converted source text")
  else
    write_pending_text_placeholder "$text_path" "$archive_path" "Text extraction pending for:"
    text_status="pending"
    metadata_status="needs_review"
    summary_line="Intake completed. HTML text extraction could not convert this document cleanly."
    metadata_notes+=("html extraction failed or was unavailable")
  fi
elif [[ "$source_ext_lower" == "doc" || "$source_ext_lower" == "docx" || "$source_ext_lower" == "odt" || "$source_ext_lower" == "rtf" ]]; then
  if extract_text_with_textutil "$archive_path" "$text_path"; then
    text_status="converted_text"
    metadata_status="needs_review"
    summary_line="Intake completed. Text was converted from the source document with textutil."
    metadata_notes+=("textutil converted source text")
  else
    write_pending_text_placeholder "$text_path" "$archive_path" "Text extraction pending for:"
    text_status="pending"
    metadata_status="needs_review"
    summary_line="Intake completed. textutil could not convert this document cleanly."
    metadata_notes+=("textutil failed or was unavailable")
  fi
else
  write_pending_text_placeholder "$text_path" "$archive_path" "Text extraction pending for:"
  text_status="pending"
  metadata_status="needs_review"
  summary_line="Intake completed. Text extraction is still pending for this file type."
fi

if [[ -f "$text_path" ]]; then
  word_count="$(count_words "$text_path")"
  line_count="$(count_lines "$text_path")"

  if [[ "$source_ext_lower" == "md" || "$source_ext_lower" == "markdown" ]]; then
    text_for_metadata="$(read_text_without_frontmatter "$text_path")"
  else
    text_for_metadata="$(cat "$text_path")"
  fi

  if [[ -z "$source_doi" ]]; then
    doi_from_text="$(extract_first_doi_from_text "$text_for_metadata")"

    if [[ -n "$doi_from_text" ]]; then
      source_doi="$doi_from_text"
      metadata_notes+=("doi normalized from extracted text")
    fi
  fi

  if [[ -z "$source_year" ]]; then
    text_year="$(extract_first_year_from_text "$text_for_metadata")"

    if [[ -n "$text_year" ]]; then
      source_year="$text_year"
      metadata_notes+=("year captured from extracted text")
    fi
  fi
fi

if [[ -z "$source_year" ]]; then
  filename_year="$(extract_year_from_filename "$source_stem")"

  if [[ -n "$filename_year" ]]; then
    source_year="$filename_year"
    metadata_notes+=("year captured from source filename")
  fi
fi

if [[ -z "$source_url" && -n "$source_doi" ]]; then
  source_url="https://doi.org/$source_doi"
fi

if [[ -z "$source_title" ]]; then
  source_title="$(normalize_title_candidate "$source_stem")"
fi

source_title="$(normalize_space "$source_title")"

if [[ "$move_source" == "yes" ]]; then
  rm -f "$source_path"
fi

source_author=""

if [[ "${#author_entries[@]}" -gt 0 ]]; then
  source_author="${(j:; :)author_entries}"
  authors_frontmatter="$(yaml_inline_list_from_array "${author_entries[@]}")"
else
  authors_frontmatter=""
fi

archive_path_display="$(display_path "$archive_path")"
original_path_display="$(display_path "$original_path")"
text_path_display="$(display_path "$text_path")"
metadata_path_display="$(display_path "$metadata_path")"
project_dir_display="$(display_path "$project_dir")"

metadata_notes+=("source file size: ${file_size_bytes} bytes")
metadata_notes+=("text status: $text_status")

cat > "$metadata_path" <<EOF
---
title: $(yaml_quote "$source_title")
project: $(yaml_quote "$project_slug")
imported_at: $(yaml_quote "${today}T${timestamp}")
original_path: $(yaml_quote "$original_path_display")
archived_path: $(yaml_quote "$archive_path_display")
text_path: $(yaml_quote "$text_path_display")
document_type: $(yaml_quote "$document_type")
status: $(yaml_quote "$metadata_status")
text_status: $(yaml_quote "$text_status")
author: $(yaml_quote "$source_author")
authors: [${authors_frontmatter}]
year: $(yaml_quote "$source_year")
doi: $(yaml_quote "$source_doi")
source_url: $(yaml_quote "$source_url")
pages: $(yaml_quote "$page_count")
word_count: $(yaml_quote "$word_count")
line_count: $(yaml_quote "$line_count")
file_size_bytes: $(yaml_quote "$file_size_bytes")
---

# Intake Notes

$(for note in "${metadata_notes[@]}"; do printf -- "- %s\n" "$note"; done)
EOF

cat > "$source_note_path" <<EOF
---
title: $(yaml_quote "$source_title")
authors: [${authors_frontmatter}]
year: $(yaml_quote "$source_year")
document_type: $(yaml_quote "$document_type")
source_asset: $(yaml_quote "$archive_path_display")
source_text: $(yaml_quote "$text_path_display")
source_project: $(yaml_quote "$project_slug")
source_metadata: $(yaml_quote "$metadata_path_display")
source_doi: $(yaml_quote "$source_doi")
source_url: $(yaml_quote "$source_url")
status: "draft"
tags: ["source-note"]
---

# Intake Snapshot

- original file: \`$source_file_name\`
- archived file: \`$archive_file_name\`
- text status: \`$text_status\`
- pages: ${page_count:-unknown}
- word count: ${word_count:-unknown}
- DOI: ${source_doi:-unknown}
- URL: ${source_url:-unknown}

# Summary

- $summary_line

# Key Claims

- 

# Methods Or Approach

- 

# Evidence

- 

# Notable Quotes

- 

# Open Questions

- 

# Candidate Links

- [[${project_dir_display}/PROJECT]]
- [[${project_dir_display}/wiki/index]]
EOF

echo "archived source: $(display_path "$archive_path")"
echo "created metadata record: $metadata_path_display"
echo "created text artifact: $text_path_display"
echo "created source note draft: $project_dir_display/wiki/source-notes/${archive_file_name}.md"

if [[ "$move_source" == "yes" ]]; then
  echo "removed original source after intake: $original_path_display"
fi
