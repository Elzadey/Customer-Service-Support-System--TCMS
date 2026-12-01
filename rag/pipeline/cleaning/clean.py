import re

# whole lines that are page furniture, not content
_BOILERPLATE = {
    "skip to content", "skip to main content", "back to top", "edit this page",
    "was this page helpful?", "share", "table of contents", "on this page",
    "previous", "next", "accept all cookies", "accept cookies", "cookie settings",
}
_IMAGE = re.compile(r"!\[[^\]]*\]\([^)]*\)")
_LINK = re.compile(r"\[([^\]]+)\]\([^)]*\)")


def _is_fence(line: str) -> bool:
    return line.strip().startswith("```")


def clean(markdown: str) -> str:
    """Remove nav menus, footers, cookie banners, repeated blocks, extra whitespace.
    Code blocks are left untouched."""
    text = markdown.replace("\r\n", "\n").replace("\r", "\n").replace("\u00a0", " ")
    text = _IMAGE.sub("", text)
    text = _LINK.sub(r"\1", text)          # keep link text, drop the URL

    # split into blocks (separated by blank lines); a code block stays in one piece
    blocks: list[list[str]] = []
    cur: list[str] = []
    in_code = False
    for line in text.split("\n"):
        line = line.rstrip()
        if _is_fence(line):
            in_code = not in_code
            cur.append(line)
            continue
        if in_code:
            cur.append(line)
            continue
        low = line.strip().lower().strip(" #*_|-")
        if low in _BOILERPLATE or low.startswith("©"):
            continue
        if not line.strip():
            if cur:
                blocks.append(cur)
                cur = []
        else:
            cur.append(line)
    if cur:
        blocks.append(cur)

    # drop repeated short blocks (menus, link lists); headings and code may repeat
    seen: set[str] = set()
    out: list[str] = []
    for b in blocks:
        joined = "\n".join(b)
        is_heading = b[0].lstrip().startswith("#")
        is_code = any(_is_fence(x) for x in b)
        if not is_heading and not is_code and len(joined) < 300:
            key = " ".join(joined.lower().split())
            if key in seen:
                continue
            seen.add(key)
        out.append(joined)
    return "\n\n".join(out).strip() + "\n"
