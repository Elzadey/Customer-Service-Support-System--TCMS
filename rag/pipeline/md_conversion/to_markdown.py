from markdownify import markdownify

from models import ParsedDocument


def to_markdown(doc: ParsedDocument) -> str:
    """Convert parsed content to Markdown. Headings (#, ##) are what chunking splits on."""
    if doc.kind == "html":
        return markdownify(doc.text, heading_style="ATX", bullets="-", strip=["img"])
    return doc.text  # already Markdown or plain text
