from dataclasses import dataclass

from config import SIMILARITY_THRESHOLD, TOP_K


@dataclass
class Hit:
    title: str
    section: str
    source_url: str
    content: str
    similarity: float


def search(question: str) -> list[Hit]:
    """Embed the question and call match_chunks in Supabase. Return up to TOP_K hits."""
    raise NotImplementedError


def retrieve(question: str) -> list[Hit]:
    """Only hits above the threshold. Empty list => 'insufficient information'."""
    return [h for h in search(question) if h.similarity >= SIMILARITY_THRESHOLD]
