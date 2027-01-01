#!/usr/bin/env bash
set -euo pipefail

PDF_PATH="${1:?PDF file path is missing}"
EXTENDED_PROMPT="${2:-}"

# Debugging: print arguments to stderr
echo "DEBUG: PDF_PATH=$PDF_PATH" >&2
echo "DEBUG: EXTENDED_PROMPT=$EXTENDED_PROMPT" >&2

if [ ! -f "$PDF_PATH" ]; then
  echo "Error: File not found: $PDF_PATH" >&2
  exit 1
fi

# 1. Fast check for existing text layer
# If no extended prompt is provided, we use the text layer as a shortcut.
# If an extended prompt is provided, we want to use the LLM to structure the document.
USE_SHORTCUT=true
if [ -n "$EXTENDED_PROMPT" ]; then
  USE_SHORTCUT=false
fi

if [ "$USE_SHORTCUT" = true ]; then
  TEXT_OUT=$(pdftotext "$PDF_PATH" - 2>/dev/null || true)
  CHAR_COUNT=$(printf '%s' "$TEXT_OUT" | tr -d '[:space:]' | wc -c)

  if [ "$CHAR_COUNT" -gt 80 ]; then
    printf '%s\n' "$TEXT_OUT"
    exit 0
  fi
fi

# 2. Scan: Render pages as PNG and send to LLM via dedicated Python script
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

pdftoppm -png -r 200 "$PDF_PATH" "$TMP_DIR/page"

shopt -s nullglob
PAGES=("$TMP_DIR"/page-*.png)
shopt -u nullglob

if [ "${#PAGES[@]}" -eq 0 ]; then
  echo "Error: No PNG pages rendered." >&2
  exit 1
fi

export EXTENDED_PROMPT
exec /usr/local/bin/ocr_pages.py "${PAGES[@]}"
