# PDF Structured Extractor

A specialized tool designed to transform unstructured PDF documents (including scanned images) into highly structured, clean Markdown. This tool is optimized for ingestion into LLM-based Knowledge Bases (Wikis).

## 🚀 Overview

The `pdf-extract` tool uses a hybrid approach to process documents:
1. **Fast Path (Text-based)**: If the PDF contains a text layer, it extracts the text directly for speed and accuracy.
2. **Vision Path (OCR/Vision-based)**: If no text layer is found (e.g., scanned documents), it renders pages as images and uses a Vision-capable LLM to "read" and structure the content.

## 🛠️ Deployment

The tool is distributed as a Docker container.

### 1. Build the image
```bash
docker build -t pdf-tools:0.2 .
```

### 2. Start the container
Use the provided `start-container.sh` script or run the command manually. You can customize the LLM endpoint and the document directory via environment variables.

```bash
# Example: Using local llama.cpp and a specific data directory
LLM_URL="http://your-llm-host:8000/v1/chat/completions" \
DOC_DIR="/path/to/your/pdfs" \
./start-container.sh
```

## 📖 Usage

Once the container is running, you can trigger extractions using `docker exec`.

### Mode A: General Extraction (The "Dump" Mode)
Extracts the entire document into Markdown.
```bash
docker exec pdf-tools /usr/local/bin/extract-pdf.sh "/data/document.pdf"
```

### Mode B: Targeted Extraction (The "Field" Mode)
Extracts only specific information using a custom instruction.
```bash
docker exec pdf-tools /usr/local/bin/extract-pdf.sh "/data/invoice.pdf" "Extract only the Invoice Number, Date, and Total Amount."
```

## ⚙️ Configuration

The following environment variables can be passed to the container to customize behavior:

| Variable | Description | Default |
| :--- | :--- | :--- |
| `LLM_URL` | The API endpoint for the LLM (OpenAI-compatible). | `http://localhost:8000/v1/chat/completions` |
| `MODEL` | The model name to use. | `gemma-4-26b` |
| `DOC_DIR` | The path inside the container where PDFs are mounted. | `/data` |
| `ROLE_PROMPT` | Custom system role for Targeted Mode (overrides `/prompts/role_prompt.txt`). | (See file) |
| `FULL_EXTRACTION_PROMPT` | Custom prompt for General Mode (overrides `/prompts/full_extraction_prompt.txt`). | (See file) |

### Customizing Prompts
You can customize the extraction behavior by:
1. Editing the files in the `prompts/` directory before building the image.
2. Mounting a custom `prompts/` directory into the container at `/prompts/`.
3. Overriding them using the `ROLE_PROMPT` or `FULL_EXTRACTION_PROMPT` environment variables.

## 🤖 Skill Description (for LLM Agents/Wikis)

**Capability**: PDF-to-Markdown Extraction
**Input**: Path to a PDF file (within the mounted volume).
**Output**: Structured Markdown content.
**Description**: This tool converts PDF documents into clean Markdown. It supports both full document extraction and targeted field extraction via an extended prompt. It is capable of handling scanned documents via Vision-LLM processing.
**Command Example**: `docker exec pdf-tools /usr/local/bin/extract-pdf.sh "<path>" "<optional_instruction>"`
