import os
from datetime import datetime, timezone

from dotenv import load_dotenv

from models import EmbeddedChunk

load_dotenv()

BATCH = 100
_client = None


def _db():
    global _client
    if _client is None:
        from supabase import create_client
        url, key = os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_SERVICE_KEY")
        if not url or not key:
            raise RuntimeError("SUPABASE_URL / SUPABASE_SERVICE_KEY are missing in .env")
        _client = create_client(url, key)
    return _client


def upsert_document(doc_id: str, title: str, source_url: str, content_hash: str,
                    chunks: list[EmbeddedChunk]) -> int:
    """Skip if content_hash is unchanged. Otherwise replace the document's chunks. Returns chunk count."""
    db = _db()
    existing = db.table("documents").select("content_hash").eq("doc_id", doc_id).execute().data
    if existing and existing[0]["content_hash"] == content_hash:
        print(f"[store] {doc_id}: unchanged, skipped")
        return 0

    # The hash is saved LAST. If anything fails below, the hash stays empty,
    # so the next run re-processes this document instead of skipping it.
    db.table("documents").upsert({
        "doc_id": doc_id, "title": title, "source_url": source_url,
        "content_hash": "", "updated_at": datetime.now(timezone.utc).isoformat(),
    }).execute()
    db.table("chunks").delete().eq("doc_id", doc_id).execute()

    rows = [{
        "doc_id": doc_id,
        "section": ec.chunk.section,
        "content": ec.chunk.content,
        "embedding": ec.embedding,
        "chunk_index": ec.chunk.chunk_index,
    } for ec in chunks]
    for i in range(0, len(rows), BATCH):
        db.table("chunks").insert(rows[i:i + BATCH]).execute()

    db.table("documents").update({"content_hash": content_hash}).eq("doc_id", doc_id).execute()
    return len(rows)


def delete_document(doc_id: str) -> None:
    """Remove the document and all its chunks (chunks are deleted by ON DELETE CASCADE)."""
    _db().table("documents").delete().eq("doc_id", doc_id).execute()
