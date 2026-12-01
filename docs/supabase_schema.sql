-- Run in the Supabase SQL editor.
create extension if not exists vector;

create table if not exists documents (
  doc_id        text primary key,
  title         text not null,
  source_url    text,
  content_hash  text not null,
  updated_at    timestamptz default now()
);

create table if not exists chunks (
  id          bigserial primary key,
  doc_id      text references documents(doc_id) on delete cascade,
  section     text,
  content     text not null,
  embedding   vector(384),          -- change 384 to your embedding model's dimension
  chunk_index int not null
);

create index if not exists chunks_embedding_idx
  on chunks using hnsw (embedding vector_cosine_ops);

-- returns cosine similarity (1 = identical)
create or replace function match_chunks(query_embedding vector(384), match_count int)
returns table (id bigint, doc_id text, title text, section text, source_url text, content text, similarity float)
language sql stable as $$
  select c.id, c.doc_id, d.title, c.section, d.source_url, c.content,
         1 - (c.embedding <=> query_embedding) as similarity
  from chunks c join documents d using (doc_id)
  order by c.embedding <=> query_embedding
  limit match_count;
$$;
