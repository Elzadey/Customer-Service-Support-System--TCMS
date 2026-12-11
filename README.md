# TCMS — Telecom Complaint Management System

## Running the Project Locally

### 1. RAG Service (Pipeline + Query API)

#### A) RAG Pipeline (Chunking, Embedding & Vector Store)
Run the ingestion pipeline first so documents are chunked, embedded, and stored (verified in Supabase):

```bash
cd D:\TCMS\rag\pipeline
python main.py .\local\TCMS_Knowledge_Base.pdf
```

![Supabase Vector Store](images/supabase.png)

#### B) RAG Query API (FastAPI / Swagger)
Start the RAG query server on port `8001`:

```bash
cd D:\TCMS\rag\query
python -m uvicorn app:app --host 127.0.0.1 --port 8001 --reload
```

![RAG Swagger API](images/rag.png)

### 2. Backend (.NET API)

Run the backend service on port `5094`:

```bash
cd D:\TCMS\backend
dotnet run --urls "[http://0.0.0.0:5094](http://0.0.0.0:5094)"
```

![Backend Running](images/backend.png)

### 3. Frontend (Flutter UI)

Run the Flutter app (including the landing / role selection flow and login screen):

```bash
cd D:\TCMS\UI
flutter run -d web-server --web-port 8080
```

![UI Overview](images/ui1.png)
![Login Screen](images/login.png)
