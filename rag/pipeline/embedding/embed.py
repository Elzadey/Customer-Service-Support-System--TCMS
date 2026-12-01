import os

from dotenv import load_dotenv

from models import Chunk, EmbeddedChunk

load_dotenv()

MODEL_NAME = os.getenv("EMBEDDING_MODEL") or "sentence-transformers/all-MiniLM-L6-v2"
DIM = int(os.getenv("EMBEDDING_DIM", "384"))   # must equal vector(N) in docs/supabase_schema.sql
BATCH = 32

_model = None


def _get_model():
    global _model
    if _model is None:
        from sentence_transformers import SentenceTransformer
        _model = SentenceTransformer(MODEL_NAME)
    return _model


def _encode(texts: list[str]) -> list[list[float]]:
    vectors = _get_model().encode(texts, batch_size=BATCH, normalize_embeddings=True,
                                  show_progress_bar=False)
    out = [v.tolist() for v in vectors]
    if out and len(out[0]) != DIM:
        raise ValueError(f"Model gives {len(out[0])} dimensions but EMBEDDING_DIM / the SQL schema say {DIM}")
    return out


def _text_for(c: Chunk) -> str:
    """Section name + content: the heading helps the model understand the chunk."""
    head = c.section if c.section.startswith(c.title) else f"{c.title} > {c.section}"
    return f"{head}\n{c.content}"


def embed_chunks(chunks: list[Chunk]) -> list[EmbeddedChunk]:
    """Embed in batches. Vector size must equal EMBEDDING_DIM / the SQL schema."""
    if not chunks:
        return []
    vectors = _encode([_text_for(c) for c in chunks])
    return [EmbeddedChunk(chunk=c, embedding=v) for c, v in zip(chunks, vectors)]


def embed_query(text: str) -> list[float]:
    """Same model as embed_chunks - used by rag/query."""
    return _encode([text])[0]
