#!/usr/bin/env bash
set -euo pipefail

# Configuration - Change these to match your environment
LLM_URL="${LLM_URL:-http://localhost:8000/v1/chat/completions}"
MODEL="${MODEL:-gemma-4-26b}"
DOC_DIR="${DOC_DIR:-/data}"

docker run -d \
  --name pdf-tools \
  --restart unless-stopped \
  -u "$(id -u):$(id -g)" \
  -e LLM_URL="$LLM_URL" \
  -e MODEL="$MODEL" \
  -e NUM_CTX="32768" \
  -v "$DOC_DIR:$DOC_DIR:ro" \
  --entrypoint sleep \
  pdf-tools:0.2 infinity

