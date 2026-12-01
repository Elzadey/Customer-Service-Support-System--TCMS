"""Offline tests: no internet, no Supabase, no model download.
Run from the repo root:  python -m pytest rag/tests -q
"""
import os
import sys
import types

HERE = os.path.dirname(__file__)
sys.path.insert(0, os.path.join(HERE, "..", "pipeline"))

from models import RawDocument, EmbeddedChunk, Chunk            # noqa: E402
from parsing.parse import parse                                  # noqa: E402
from md_conversion.to_markdown import to_markdown                # noqa: E402
from cleaning.clean import clean                                 # noqa: E402
from chunking.chunk import chunk_markdown                        # noqa: E402

HTML = b"""<html><head><title>Refund Policy</title></head><body>
<nav><a href="/">Home</a> <a href="/x">Menu</a></nav>
<header><h1>Site header</h1></header>
<main>
<h1>Refunds</h1><p>Customers can request a refund within 14 days.</p>
<h2>How to apply</h2><p>Open the app and choose <b>Refund</b>. See <a href="/faq">the FAQ</a>.</p>
<h2>Exceptions</h2><ul><li>Used SIM cards</li><li>Expired offers</li></ul>
<p>Back to top</p><p>Back to top</p>
</main><footer>Copyright 2026</footer></body></html>"""


def _pipeline(html=HTML):
    raw = RawDocument("d1", "https://example.com/refunds", html, "text/html")
    parsed = parse(raw)
    md = clean(to_markdown(parsed))
    return parsed, md


def test_parse_removes_furniture_and_finds_title():
    parsed, _ = _pipeline()
    assert parsed.title == "Refund Policy"
    assert "Home" not in parsed.text and "Copyright" not in parsed.text


def test_clean_keeps_content_drops_boilerplate_and_urls():
    _, md = _pipeline()
    assert "# Refunds" in md and "14 days" in md
    assert "Back to top" not in md
    assert "/faq" not in md and "the FAQ" in md


def test_chunks_follow_headings():
    parsed, md = _pipeline()
    chunks = chunk_markdown(parsed.doc_id, parsed.title, parsed.source_url, md)
    sections = [c.section for c in chunks]
    assert "Refunds > How to apply" in sections
    assert "Refunds > Exceptions" in sections
    assert [c.chunk_index for c in chunks] == list(range(len(chunks)))


def test_long_section_is_split_with_overlap():
    body = "\n\n".join(f"Paragraph {i}. " + "word " * 60 for i in range(10))
    md = "# Big\n\n" + body
    chunks = chunk_markdown("d", "T", "u", md, max_chars=500, overlap=80)
    assert len(chunks) > 3
    assert all(len(c.content) <= 500 + 80 for c in chunks)
    assert all(c.section == "Big" for c in chunks)


def test_code_block_is_not_split_into_headings():
    md = "# Setup\n\nRun this:\n\n```\n# not a heading\nls\n```\n"
    chunks = chunk_markdown("d", "T", "u", md)
    assert len(chunks) == 1 and "# not a heading" in chunks[0].content


def test_empty_pdf_text_is_rejected():
    import pytest
    from parsing import parse as p
    try:
        import pypdf  # noqa: F401
    except ImportError:
        pytest.skip("pypdf missing")
    raw = RawDocument("d", "x.pdf", b"%PDF-1.4 not really a pdf", "application/pdf")
    with pytest.raises(Exception):
        p.parse(raw)


class _FakeTable:
    def __init__(self, db, name):
        self.db, self.name, self.op, self.payload = db, name, None, None

    def select(self, *_):
        self.op = "select"; return self

    def upsert(self, row):
        self.op, self.payload = "upsert", row; return self

    def insert(self, rows):
        self.op, self.payload = "insert", rows; return self

    def update(self, row):
        self.op, self.payload = "update", row; return self

    def delete(self):
        self.op = "delete"; return self

    def eq(self, *_):
        return self

    def execute(self):
        self.db.calls.append((self.name, self.op, self.payload))
        data = self.db.existing if self.op == "select" else []
        return types.SimpleNamespace(data=data)


class _FakeDB:
    def __init__(self, existing=None):
        self.calls, self.existing = [], existing or []

    def table(self, name):
        return _FakeTable(self, name)


def _store_with(db):
    from vectorDatabase import store
    store._client = db
    return store


def _embedded(n=3):
    return [EmbeddedChunk(Chunk("d", "T", "u", "S", f"content {i} " * 3, i), [0.1] * 4) for i in range(n)]


def test_store_writes_hash_last_and_replaces_chunks():
    db = _FakeDB()
    n = _store_with(db).upsert_document("d", "T", "u", "HASH", _embedded(3))
    assert n == 3
    ops = [(t, o) for t, o, _ in db.calls]
    assert ops[0] == ("documents", "select")
    assert ("chunks", "delete") in ops and ("chunks", "insert") in ops
    assert ops[-1] == ("documents", "update")           # hash saved only at the end
    assert db.calls[-1][2] == {"content_hash": "HASH"}


def test_store_skips_unchanged_document():
    db = _FakeDB(existing=[{"content_hash": "HASH"}])
    assert _store_with(db).upsert_document("d", "T", "u", "HASH", _embedded()) == 0
    assert [o for _, o, _ in db.calls] == ["select"]


def test_embed_checks_dimension():
    import pytest
    from embedding import embed

    class FakeModel:
        def encode(self, texts, **_):
            import numpy as np
            return np.ones((len(texts), 5))

    embed._model = FakeModel()
    embed.DIM = 5
    out = embed.embed_chunks([Chunk("d", "T", "u", "S", "hello world text", 0)])
    assert len(out[0].embedding) == 5
    embed.DIM = 384
    with pytest.raises(ValueError):
        embed.embed_query("hello")
