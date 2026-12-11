import re

from models import Chunk

_HEADING = re.compile(r"^(#{1,6})\s+(.*\S)\s*$")
_MIN_CHARS = 40  # ignore fragments smaller than this
_MAX_DEPTH = 3   # document > section > subsection. Deeper headings become plain text,
                 # so one procedure stays ONE chunk instead of many tiny fragments.


def _clean_heading(text: str) -> str:
    """pymupdf4llm wraps headings in ** **; remove that and stray markers."""
    return text.replace("**", "").replace("__", "").strip()


def _sections(markdown: str, title: str) -> list[tuple[str, str]]:
    """Split into (section path, text). The path is the chain of headings, e.g. 'Billing > Refunds'."""
    path: list[tuple[int, str]] = []
    buf: list[str] = []
    sections: list[tuple[str, str]] = []
    in_code = False

    def flush():
        text = "\n".join(buf).strip()
        if text:
            sections.append((" > ".join(h for _, h in path) or title, text))
        buf.clear()

    for line in markdown.split("\n"):
        if line.strip().startswith("```"):
            in_code = not in_code
            buf.append(line)
            continue
        m = None if in_code else _HEADING.match(line)
        if m:
            level, heading = len(m.group(1)), _clean_heading(m.group(2))
            # Would this heading be deeper than we want? Keep it as plain text.
            depth_after = len([1 for lv, _ in path if lv < level]) + 1
            if depth_after > _MAX_DEPTH:
                buf.append(heading)
                continue
            flush()  # text before this heading belongs to the previous path
            while path and path[-1][0] >= level:
                path.pop()
            path.append((level, heading))
        else:
            buf.append(line)
    flush()
    return sections


def _hard_split(text: str, max_chars: int) -> list[str]:
    """Split a long paragraph by lines, then sentences, then words."""
    units: list[str] = []
    for line in text.split("\n"):
        if len(line) <= max_chars:
            units.append(line)
            continue
        for sent in re.split(r"(?<=[.!?])\s+", line):
            while len(sent) > max_chars:
                cut = sent.rfind(" ", 0, max_chars)
                cut = cut if cut > 0 else max_chars
                units.append(sent[:cut])
                sent = sent[cut:].lstrip()
            if sent:
                units.append(sent)
    out: list[str] = []
    cur = ""
    for u in units:
        if not cur:
            cur = u
        elif len(cur) + 1 + len(u) <= max_chars:
            cur += "\n" + u
        else:
            out.append(cur)
            cur = u
    if cur:
        out.append(cur)
    return out


def _split(text: str, max_chars: int, overlap: int) -> list[str]:
    if len(text) <= max_chars:
        return [text]
    pieces: list[str] = []
    cur = ""
    for para in re.split(r"\n{2,}", text):
        for part in ([para] if len(para) <= max_chars else _hard_split(para, max_chars)):
            if not cur:
                cur = part
            elif len(cur) + 2 + len(part) <= max_chars:
                cur += "\n\n" + part
            else:
                pieces.append(cur)
                cur = part
    if cur:
        pieces.append(cur)

    if overlap > 0 and len(pieces) > 1:
        out = [pieces[0]]
        for i in range(1, len(pieces)):
            tail = pieces[i - 1][-overlap:]
            space = tail.find(" ")
            tail = tail[space + 1:] if space != -1 else tail   # start at a word boundary
            out.append((tail + " " + pieces[i]).strip())
        return out
    return pieces


def chunk_markdown(doc_id: str, title: str, source_url: str, markdown: str,
                   max_chars: int = 2400, overlap: int = 150) -> list[Chunk]:
    """Split by Markdown headings first, then by size with a small overlap.
    Each chunk keeps its heading path in `section` and starts with its own heading.
    (A chunk can be up to `overlap` characters longer than max_chars.)"""
    chunks: list[Chunk] = []
    idx = 0
    for section, text in _sections(markdown, title):
        leaf = section.split(" > ")[-1]
        for piece in _split(text, max_chars, overlap):
            if len(piece.strip()) < _MIN_CHARS:
                continue
            # Put the heading inside the text: the embedding then "knows" what this
            # chunk is about (e.g. "4.2 Frequent Internet Disconnections").
            content = piece if piece.lstrip().startswith(leaf) else f"{leaf}\n{piece}"
            chunks.append(Chunk(doc_id=doc_id, title=title, source_url=source_url,
                                section=section, content=content, chunk_index=idx))
            idx += 1
    return chunks
