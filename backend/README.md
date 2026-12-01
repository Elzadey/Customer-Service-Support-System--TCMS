# Backend

Implements every `/api/...` endpoint in `../docs/api_contract.md`.

Responsibilities
- Authentication and role checks (customer, employee, support team, manager, admin, KB admin, IT support)
- Complaints: validate, save, unique reference number, status `Submitted`, status history, notes
- Tracking: check the customer is authorized before returning anything
- `/api/rag/ask`: verify role, then call `RAG_SERVICE_URL/rag/query`
- Failed saves return an error, never a success message
