import re
import sys
from pathlib import Path
from dataclasses import dataclass

from supabase import create_client, Client

from config import (
    SUPABASE_URL,
    SUPABASE_SERVICE_KEY,
    SIMILARITY_THRESHOLD,
    TOP_K,
    MAX_CONTEXT_CHUNKS,
    CATEGORY_BOOST,
    RELATIVE_MARGIN,
)

# Add the pipeline directory so we can reuse its embedding module
PIPELINE_DIR = Path(__file__).resolve().parents[1] / "pipeline"

if str(PIPELINE_DIR) not in sys.path:
    sys.path.insert(0, str(PIPELINE_DIR))

from embedding.embed import embed_query


@dataclass
class Hit:
    title: str
    section: str
    source_url: str
    content: str
    similarity: float
    score: float = 0.0   # similarity + small bonuses, used for ordering


_supabase: Client | None = None


def get_supabase() -> Client:
    """Create Supabase client once and reuse it."""
    global _supabase

    if _supabase is None:
        if not SUPABASE_URL or not SUPABASE_SERVICE_KEY:
            raise ValueError("Missing Supabase environment variables.")

        _supabase = create_client(
            SUPABASE_URL,
            SUPABASE_SERVICE_KEY
        )

    return _supabase


def _clean(text: str) -> str:
    """Remove markdown bold markers left over from PDF parsing."""
    return (text or "").replace("**", "").strip()


def search(question: str, count: int | None = None) -> list[Hit]:
    """
    Embed the question and call match_chunks in Supabase.
    Return the most similar chunks (before any filtering).
    """

    if not question or not question.strip():
        return []

    # 1. Generate query embedding using the same model as ingestion
    query_embedding = embed_query(question.strip())

    # 2. Connect to Supabase
    supabase = get_supabase()

    # 3. Call the match_chunks PostgreSQL function
    response = supabase.rpc(
        "match_chunks",
        {
            "query_embedding": query_embedding,
            "match_count": count or max(TOP_K * 2, 8),
        }
    ).execute()

    # 4. Convert database rows into Hit objects
    hits = []

    for row in response.data or []:
        similarity = float(row.get("similarity") or 0.0)
        hits.append(
            Hit(
                title=_clean(row.get("title")),
                section=_clean(row.get("section")),
                source_url=row.get("source_url") or "",
                content=_clean(row.get("content")),
                similarity=similarity,
                score=similarity,
            )
        )

    return hits


def _category_matches(hit: Hit, category: str | None) -> bool:
    """The knowledge base writes 'Category: Internet.' inside every procedure."""
    if not category:
        return False
    pattern = r"category:\s*[^\n]*\b" + re.escape(category.strip().lower()) + r"\b"
    return re.search(pattern, hit.content.lower()) is not None


def retrieve(question: str, category: str | None = None) -> list[Hit]:
    """
    1. keep chunks above the similarity threshold
    2. give a small bonus to chunks of the complaint's category
    3. drop chunks much weaker than the best one
    4. drop duplicates and keep the best few
    Empty list means insufficient information.
    """

    hits = [h for h in search(question) if h.similarity >= SIMILARITY_THRESHOLD]

    for h in hits:
        h.score = h.similarity + (CATEGORY_BOOST if _category_matches(h, category) else 0.0)

    hits.sort(key=lambda h: h.score, reverse=True)

    # Keep only chunks close to the best one, so weaker, unrelated sections do not
    # end up in the answer or in the sources.
    if hits:
        best = hits[0].score
        hits = [h for h in hits if h.score >= best - RELATIVE_MARGIN]

    seen: set[str] = set()
    result: list[Hit] = []

    for h in hits:
        key = h.section + "|" + h.content[:80]
        if key in seen:
            continue
        seen.add(key)
        result.append(h)
        if len(result) >= MAX_CONTEXT_CHUNKS:
            break

    return result
