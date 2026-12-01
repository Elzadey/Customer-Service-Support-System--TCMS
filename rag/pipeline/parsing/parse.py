import io

from bs4 import BeautifulSoup

from models import RawDocument, ParsedDocument

# page furniture that is never part of the real content
_REMOVE = ["script", "style", "noscript", "nav", "footer", "header", "aside",
           "form", "iframe", "svg", "button"]


def _decode(data: bytes) -> str:
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return data.decode("latin-1", errors="replace")


def _first_line(text: str, fallback: str) -> str:
    for line in text.splitlines():
        line = line.strip().lstrip("#").strip()
        if line:
            return line[:120]
    return fallback


def _parse_html(raw: RawDocument) -> ParsedDocument:
    soup = BeautifulSoup(_decode(raw.content), "html.parser")
    title = soup.title.get_text(strip=True) if soup.title else ""
    if not title:
        h1 = soup.find("h1")
        title = h1.get_text(strip=True) if h1 else raw.source_url
    for tag in soup(_REMOVE):
        tag.decompose()
    main = soup.find("main") or soup.find("article") or soup.body or soup
    return ParsedDocument(raw.doc_id, title, raw.source_url, str(main), kind="html")


def _parse_pdf(raw: RawDocument) -> ParsedDocument:
    title = ""
    try:  # best option: keeps headings as Markdown
        import fitz  # PyMuPDF
        import pymupdf4llm
        doc = fitz.open(stream=raw.content, filetype="pdf")
        text = pymupdf4llm.to_markdown(doc)
        title = (doc.metadata or {}).get("title") or ""
        kind = "markdown"
    except ImportError:  # fallback: plain text, headings are lost
        from pypdf import PdfReader
        reader = PdfReader(io.BytesIO(raw.content))
        text = "\n\n".join((page.extract_text() or "") for page in reader.pages)
        title = (reader.metadata.title if reader.metadata and reader.metadata.title else "")
        kind = "text"
    if not text.strip():
        raise ValueError("no extractable text (scanned PDF?)")
    return ParsedDocument(raw.doc_id, title or _first_line(text, raw.source_url),
                          raw.source_url, text, kind=kind)


def parse(raw: RawDocument) -> ParsedDocument:
    """HTML / PDF / text -> structured text (headings and tables kept where possible)."""
    ctype = raw.content_type
    if "html" in ctype:
        return _parse_html(raw)
    if "pdf" in ctype:
        return _parse_pdf(raw)
    text = _decode(raw.content)
    kind = "markdown" if "markdown" in ctype else "text"
    return ParsedDocument(raw.doc_id, _first_line(text, raw.source_url), raw.source_url, text, kind=kind)
