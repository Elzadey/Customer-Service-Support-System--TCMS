# TCMS - Telecom Customer Complaint Management System

Monorepo with three parts that work independently and meet only at the API contract in `docs/api_contract.md`.

| Folder | Owner | What it is |
|---|---|---|
| `rag/` | Shaimaa | Ingestion pipeline + `/rag/query` service |
| `frontend/` | Safiya | Flutter app (customer + employee screens) |
| `backend/` | TBD | Auth, complaints, roles, status history; gateway to RAG |

## Flow
Flutter -> Backend -> RAG service. Flutter never calls RAG directly; the backend checks the user's role first.

## Run the RAG pieces
```bash
cd rag/pipeline && pip install -r requirements.txt && python main.py <source1> <source2>   # ingest docs
cd rag/query    && pip install -r requirements.txt && uvicorn app:app --port 8001
```

## Rules
- Copy `.env.example` to `.env`. Never commit `.env`, `*.pickle` or `credentials/`.
- Change the API contract only through a PR that all three owners review.
- One branch per part: `rag/...`, `backend/...`, `frontend/...`.
