# API Contract

## RAG service (internal, called by backend only)

### POST /rag/query
Request:
```json
{ "question": "string", "complaint_id": "string | null" }
```
Response:
```json
{
  "status": "ok | insufficient | error",
  "answer": "string | null",
  "sources": [ { "title": "string", "section": "string", "source_url": "string" } ]
}
```
Rules:
- `status = "insufficient"` -> `answer` is null. The assistant must never present an unsupported answer.
- `status = "error"` (retrieval failed) -> shown to the employee like insufficient, plus a log entry.
- `status = "ok"` -> `sources` has at least one item.

### POST /rag/documents/ingest  (Knowledge Base Administrator)
Request: `{ "source": "url or storage path" }`  ->  `{ "doc_id": "string", "chunks": 0 }`

### DELETE /rag/documents/{doc_id}
Removes the document and all its chunks.

## Backend (called by Flutter)

| Method | Path | Who | Use case |
|---|---|---|---|
| POST | /api/auth/login | all roles | Log In and Validate Credentials |
| POST | /api/complaints | customer | Submit Complaint (returns reference number, status Submitted) |
| GET | /api/complaints/track?ref= | customer | Track Complaint / View Latest Status |
| GET | /api/complaints | employee, support team | View Submitted Complaints |
| GET | /api/complaints/{id} | employee, support team | Select Complaint and View Details |
| PATCH | /api/complaints/{id}/status | employee, support team | Update Complaint Status |
| POST | /api/complaints/{id}/notes | employee, support team | Add Complaint Notes or Response |
| POST | /api/rag/ask | employee, support team | Request Guidance from RAG Assistant (proxy to /rag/query) |
| GET | /api/overview | manager | View Complaint Overview |
| PUT | /api/roles/{role} | system admin | Manage User Roles and Access |
| POST/DELETE | /api/knowledge/documents | KB admin | Maintain Approved Knowledge Documents |

Status values: `Submitted`, `In Progress`, `Resolved`.
Errors: `{ "error": "string" }` with a proper HTTP code. A failed save must never return success.
