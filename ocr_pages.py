#!/usr/bin/env python3
import base64
import json
import os
import sys
import urllib.error
import urllib.request

import base64
import json
import os
import sys
import urllib.error
import urllib.request

def load_resource(env_var, default_file_path):
    """Loads a string from an environment variable or a file."""
    val = os.environ.get(env_var)
    if val:
        return val
    if os.path.exists(default_file_path):
        with open(default_file_path, "r", encoding="utf-8") as f:
            return f.read().strip()
    return None

def main() -> int:
    if len(sys.argv) < 2:
        print(f"Usage: {os.path.basename(sys.argv[0])} <page-png> [<page-png> ...]", file=sys.stderr)
        return 1

    # Configuration via Environment Variables or Defaults
    llm_url = os.environ.get("LLM_URL", "http://localhost:8000/v1/chat/completions")
    model = os.environ.get("MODEL", "gemma-4-26b")
    extended_prompt = os.environ.get("EXTENDED_PROMPT", "").strip()

    # Load prompts from files if not provided via ENV
    role_prompt = load_resource("ROLE_PROMPT", "/prompts/role_prompt.txt")
    full_extraction_prompt = load_resource("FULL_EXTRACTION_PROMPT", "/prompts/full_extraction_prompt.txt")

    # Determine which prompting strategy to use
    if extended_prompt:
        # Targeted Mode: Role + Specific Instructions
        if role_prompt:
            full_prompt = f"{role_prompt}\n\nAnweisung: {extended_prompt}"
        else:
            full_prompt = extended_prompt
    else:
        # General Mode: Extract everything
        if full_extraction_prompt:
            full_prompt = full_extraction_prompt
        else:
            full_prompt = "Extract the content of this document into Markdown."

    # Debugging: print the prompt to stderr
    print(f"DEBUG: Full prompt: {full_prompt}", file=sys.stderr)

    content: list[dict] = [{"type": "text", "text": full_prompt}]
    for page_path in sys.argv[1:]:
        if not os.path.isfile(page_path):
            print(f"Fehler: Bild nicht gefunden: {page_path}", file=sys.stderr)
            return 1
        with open(page_path, "rb") as fh:
            b64 = base64.b64encode(fh.read()).decode("ascii")
        content.append({
            "type": "image_url",
            "image_url": {"url": f"data:image/png;base64,{b64}"},
        })

    payload = json.dumps({
        "model": model,
        "messages": [{"role": "user", "content": content}],
        "temperature": 0.2,
    }).encode("utf-8")

    req = urllib.request.Request(
        llm_url,
        data=payload,
        headers={"Content-Type": "application/json"},
    )

    try:
        with urllib.request.urlopen(req, timeout=600) as resp:
            data = json.loads(resp.read().decode("utf-8"))
    except urllib.error.URLError as exc:
        print(f"Fehler beim LLM-Request ({llm_url}): {exc}", file=sys.stderr)
        return 1

    sys.stdout.write(data["choices"][0]["message"]["content"].rstrip() + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
