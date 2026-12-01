import hashlib
import os

import requests

from models import RawDocument

HEADERS = {"User-Agent": "Mozilla/5.0 (TCMS-RAG-ingestion)"}
TIMEOUT = 30

_TYPES = {
    ".pdf": "application/pdf",
    ".html": "text/html",
    ".htm": "text/html",
    ".md": "text/markdown",
    ".txt": "text/plain",
}


def _doc_id(source: str) -> str:
    """Stable id: the same URL/path always gives the same doc_id (needed for updates)."""
    return hashlib.sha1(source.encode("utf-8")).hexdigest()[:16]


def _type_from_path(path: str) -> str:
    ext = os.path.splitext(path.split("?")[0])[1].lower()
    return _TYPES.get(ext, "text/html")


def fetch_documents(sources: list[str]) -> list[RawDocument]:
    """Download each source (URL or local path) and return raw bytes + content type.
    A source that fails is skipped with a message; the others still run."""
    docs: list[RawDocument] = []
    for src in sources:
        src = src.strip()
        if not src or src.startswith("#"):
            continue
        try:
            if src.startswith(("http://", "https://")):
                r = requests.get(src, headers=HEADERS, timeout=TIMEOUT)
                r.raise_for_status()
                ctype = r.headers.get("Content-Type", "").split(";")[0].strip().lower()
                if ctype in ("", "application/octet-stream"):
                    ctype = _type_from_path(src)
                content = r.content
            else:
                with open(src, "rb") as f:
                    content = f.read()
                ctype = _type_from_path(src)
            docs.append(RawDocument(doc_id=_doc_id(src), source_url=src,
                                    content=content, content_type=ctype))
        except Exception as e:  # noqa: BLE001 - one bad source must not stop the batch
            print(f"[fetch] skipped {src}: {e}")
    return docs
