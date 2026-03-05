#!/usr/bin/env bash
set -euo pipefail

# Scan the whole repo for source images under:
#   */assets/raw/[文档名称]/*
# Then:
# 1) compress to jpg
# 2) move to */assets/[文档名称]/
# 3) delete source file
# 4) update markdown references from assets/raw/... -> assets/...

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QUALITY=65
MAX_EDGE=1600

usage() {
  cat <<'EOF'
Usage:
  scripts/compress-images.sh [options]

Options:
  --quality <1-100>          JPEG quality (default: 65)
  --max-edge <pixels>        Max width/height while preserving ratio (default: 1600)
  --help                     Show help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --quality)
      QUALITY="$2"
      shift 2
      ;;
    --max-edge)
      MAX_EDGE="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if ! command -v sips >/dev/null 2>&1; then
  echo "sips not found. This script requires macOS sips." >&2
  exit 1
fi

tmp_map="$(mktemp)"
count=0
invalid=0

while IFS= read -r -d '' src; do
  # src format must contain ".../assets/raw/[doc]/file.ext"
  prefix="${src%%/assets/raw/*}"
  rest="${src#"$prefix/assets/raw/"}"

  if [[ "$rest" != */* ]]; then
    echo "Skip invalid raw path (need assets/raw/[doc]/file): ${src#$REPO_ROOT/}" >&2
    invalid=$((invalid + 1))
    continue
  fi

  doc_name="${rest%%/*}"
  tail_path="${rest#*/}"               # path under doc folder
  tail_no_ext="${tail_path%.*}"
  old_rel="assets/raw/$rest"
  new_rel="assets/$doc_name/$tail_no_ext.jpg"

  dest="$prefix/$new_rel"
  dest_dir="$(dirname "$dest")"
  mkdir -p "$dest_dir"

  tmp_out="$dest_dir/.tmp-$(basename "$tail_no_ext").jpg"
  sips -s format jpeg -s formatOptions "$QUALITY" -Z "$MAX_EDGE" "$src" --out "$tmp_out" >/dev/null
  mv "$tmp_out" "$dest"
  rm -f "$src"

  printf '%s|%s\n' "$old_rel" "$new_rel" >>"$tmp_map"
  count=$((count + 1))
done < <(find "$REPO_ROOT" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) -path '*/assets/raw/*' -print0)

if [[ "$count" -eq 0 ]]; then
  rm -f "$tmp_map"
  echo "No raw images found under */assets/raw/*"
  exit 0
fi

if [[ -s "$tmp_map" ]]; then
  while IFS='|' read -r old_rel new_rel; do
    while IFS= read -r -d '' md; do
      OLD="$old_rel" NEW="$new_rel" perl -0777 -i -pe 's#\Q$ENV{OLD}\E#$ENV{NEW}#g' "$md"
    done < <(find "$REPO_ROOT" -type f -name '*.md' -print0)
  done <"$tmp_map"
fi

# Clean empty raw directories
find "$REPO_ROOT" -type d -path '*/assets/raw/*' -empty -delete
find "$REPO_ROOT" -type d -path '*/assets/raw' -empty -delete

rm -f "$tmp_map"

echo "Processed $count raw images"
if [[ "$invalid" -gt 0 ]]; then
  echo "Skipped $invalid invalid raw paths"
fi
