from fastapi import FastAPI
from pydantic import BaseModel

from retrieve import retrieve

app = FastAPI(title="TCMS RAG service")


class QueryIn(BaseModel):
    question: str
    complaint_id: str | None = None


def generate_answer(question: str, hits) -> str:
    """Call the LLM with ONLY the retrieved chunks as context."""
    raise NotImplementedError


@app.get("/health")
def health():
    return {"ok": True}


@app.post("/rag/query")
def query(body: QueryIn):
    try:
        hits = retrieve(body.question)
    except Exception:
        # retrieval failed -> report it, never invent an answer
        return {"status": "error", "answer": None, "sources": []}

    if not hits:
        return {"status": "insufficient", "answer": None, "sources": []}

    answer = generate_answer(body.question, hits)
    sources = [{"title": h.title, "section": h.section, "source_url": h.source_url} for h in hits]
    return {"status": "ok", "answer": answer, "sources": sources}
