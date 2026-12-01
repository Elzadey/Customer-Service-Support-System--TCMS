# Flutter app

Customer screens (`lib/screens/customer/`)
- Login
- Submit complaint -> shows reference number
- Track complaint (reference number) -> latest status and update

Employee screens (`lib/screens/employee/`)
- Complaint list (with empty state)
- Complaint details + status/note update
- RAG assistant panel: answer + source links, or "insufficient information"

All HTTP calls go through `lib/services/api_client.dart` and only to the backend.
