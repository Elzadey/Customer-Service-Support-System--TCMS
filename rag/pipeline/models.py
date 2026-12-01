from dataclasses import dataclass, field


@dataclass
class RawDocument:
    doc_id: str
    source_url: str
    content: bytes
    content_type: str          # "text/html", "application/pdf", ...


@dataclass
class ParsedDocument:
    doc_id: str
    title: str
    source_url: str
    text: str
    kind: str = "text"         # "html" | "markdown" | "text" - tells to_markdown what to do


@dataclass
class Chunk:
    doc_id: str
    title: str
    source_url: str
    section: str
    content: str
    chunk_index: int


@dataclass
class EmbeddedChunk:
    chunk: Chunk
    embedding: list[float] = field(default_factory=list)
