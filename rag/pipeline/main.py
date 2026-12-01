"""Run the full ingestion pipeline:
fetch -> parse -> markdown -> clean -> chunk -> embed -> store

Usage:
    python main.py <url-or-path> [<url-or-path> ...]
    python main.py --list sources.txt        # one URL or path per line, # for comments
"""
import argparse
import hashlib

from ingestion.fetch import fetch_documents
from parsing.parse import parse
from md_conversion.to_markdown import to_markdown
from cleaning.clean import clean
from chunking.chunk import chunk_markdown
from embedding.embed import embed_chunks
from vectorDatabase.store import upsert_document


def run(sources: list[str]) -> None:
    done = failed = 0
    for raw in fetch_documents(sources):
        try:
            parsed = parse(raw)
            md = clean(to_markdown(parsed))
            chunks = chunk_markdown(parsed.doc_id, parsed.title, parsed.source_url, md)
            if not chunks:
                raise ValueError("no chunks produced (empty page?)")
            embedded = embed_chunks(chunks)
            content_hash = hashlib.sha256(md.encode("utf-8")).hexdigest()
            n = upsert_document(parsed.doc_id, parsed.title, parsed.source_url, content_hash, embedded)
            print(f"[ok] {parsed.source_url}: {n} chunks stored")
            done += 1
        except Exception as e:  # noqa: BLE001 - keep going with the other documents
            print(f"[failed] {raw.source_url}: {e}")
            failed += 1
    print(f"Done. {done} ok, {failed} failed.")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("sources", nargs="*")
    ap.add_argument("--list", help="text file with one source per line")
    args = ap.parse_args()
    srcs = list(args.sources)
    if args.list:
        with open(args.list, encoding="utf-8") as f:
            srcs += [ln.strip() for ln in f if ln.strip() and not ln.startswith("#")]
    if not srcs:
        ap.error("give at least one URL/path or --list file")
    run(srcs)
