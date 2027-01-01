FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       poppler-utils \
       python3 \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY ocr_pages.py /usr/local/bin/ocr_pages.py
COPY extract-pdf.sh /usr/local/bin/extract-pdf.sh
COPY prompts/ /prompts/
RUN chmod +x /usr/local/bin/ocr_pages.py /usr/local/bin/extract-pdf.sh

ENTRYPOINT ["/usr/local/bin/extract-pdf.sh"]

