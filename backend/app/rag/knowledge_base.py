from __future__ import annotations

from pathlib import Path

import structlog

from app.core.config import get_settings

log = structlog.get_logger()
settings = get_settings()

# ── Gemini setup ─────────────────────────────────────────────────────────────
try:
    import google.generativeai as genai
    _GEMINI = True
except ImportError:
    _GEMINI = False

# ── ChromaDB setup ───────────────────────────────────────────────────────────
try:
    import chromadb
    _CHROMA = True
except ImportError:
    _CHROMA = False
    log.warning("chromadb not installed – RAG disabled")

_collection = None


class _GeminiEmbedding:
    """Chroma-compatible embedding function backed by Gemini text-embedding."""

    def __init__(self, api_key: str, model: str):
        genai.configure(api_key=api_key)
        self._model = model

    def name(self) -> str:
        return "gemini"

    def get_config(self) -> dict:
        return {"model": self._model}

    def embed_query(self, input) -> list | list[list[float]]:
        """Chroma passes the full list of query texts and expects embeddings."""
        texts = input if isinstance(input, (list, tuple)) else [input]
        texts = [str(t) for t in texts if t]
        if not texts:
            return []
        resp = genai.embed_content(model=self._model, content=texts)
        emb = resp["embedding"]
        if texts and isinstance(emb, list) and emb and isinstance(emb[0], list):
            return emb          # batch → list of embeddings
        return [emb]            # single → wrap

    def __call__(self, input):  # Chroma passes a list of document strings
        texts = list(input) if isinstance(input, (list, tuple)) else [input]
        resp = genai.embed_content(model=self._model, content=texts)
        emb = resp["embedding"]
        # For batch input, Gemini returns a list of embedding vectors
        if texts and isinstance(emb, list) and isinstance(emb[0], list):
            return emb
        return [emb] * len(texts)


def _get_collection():
    global _collection
    if not _CHROMA:
        return None
    if _collection is None:
        client = chromadb.PersistentClient(path=settings.chroma_persist_dir)
        if settings.gemini_api_key and _GEMINI:
            ef = _GeminiEmbedding(settings.gemini_api_key,
                                  settings.gemini_embedding_model)
        else:
            ef = None  # Chroma default embedding
        _collection = client.get_or_create_collection(
            "plant_knowledge",
            embedding_function=ef,
            metadata={"hnsw:space": "cosine"})
    return _collection


def ingest_knowledge_base(kb_dir: str = "knowledge_base") -> int:
    col = _get_collection()
    if col is None:
        return 0
    base = Path(kb_dir)
    if not base.exists():
        return 0
    docs, ids, metas = [], [], []
    for path in base.rglob("*.md"):
        text = path.read_text(encoding="utf-8")
        for i, chunk in enumerate(_chunk(text)):
            docs.append(chunk)
            ids.append(f"{path.stem}_{i}")
            metas.append({"source": str(path), "chunk_index": i})
    if docs:
        col.upsert(documents=docs, ids=ids, metadatas=metas)
        log.info("rag_ingestion_complete", chunks=len(docs))
    return len(docs)


def _chunk(text: str, size: int = 500, overlap: int = 100) -> list[str]:
    chunks, start = [], 0
    while start < len(text):
        chunks.append(text[start: start + size])
        start += size - overlap
    return chunks


async def retrieve_context(query: str, plant_name: str | None = None) -> list[str]:
    col = _get_collection()
    if col is None:
        return []
    q = f"{plant_name}: {query}" if plant_name else query
    try:
        results = col.query(query_texts=[q], n_results=settings.rag_top_k)
        return results.get("documents", [[]])[0]
    except Exception as exc:
        log.error("rag_query_error", error=str(exc))
        return []


async def generate_answer(
    question: str,
    context_chunks: list[str],
    language: str = "en",
    conversation_history: list[dict] | None = None,
) -> tuple[str, list[str], bool]:
    """Generate a grounded answer with Gemini. Returns (answer, sources, is_uncertain)."""
    if not (_GEMINI and settings.gemini_api_key):
        return (
            "The AI assistant requires a Gemini API key. "
            "Please set GEMINI_API_KEY in the backend .env file.",
            [],
            True,
        )

    genai.configure(api_key=settings.gemini_api_key)

    lang_note = {
        "ta": "Respond in Tamil (தமிழ்). Keep explanations clear and simple.",
        "hi": "Respond in Hindi (हिंदी). Keep explanations clear and simple.",
    }.get(language, "Respond in English.")

    context_text = "\n\n---\n\n".join(context_chunks) if context_chunks else \
        "No relevant context found."

    system_prompt = f"""You are FloraAI, a careful and knowledgeable plant information assistant.

RULES YOU MUST FOLLOW:
1. Answer ONLY from the provided context. Do not invent facts.
2. If the context is insufficient, say so clearly.
3. Clearly separate traditional uses from clinically supported evidence.
4. Never recommend eating an unidentified plant.
5. Never claim a plant cures a disease without citing specific research from the context.
6. Never generate dosage or treatment instructions.
7. Always recommend consulting a qualified expert for health or safety decisions.
8. If uncertain, say so explicitly.
9. {lang_note}

CONTEXT (retrieved from verified plant knowledge base):
{context_text}
"""

    try:
        model = genai.GenerativeModel(
            model_name=settings.gemini_model,
            system_instruction=system_prompt)

        history = []
        for m in (conversation_history or [])[-12:]:
            if not m.get("content"):
                continue
            role = "user" if m.get("role") == "user" else "model"
            history.append({"role": role, "parts": [{"text": m["content"]}]})

        if history:
            chat = model.start_chat(history=history)
            resp = await _send_async(chat, question)
        else:
            chat = model.start_chat()
            resp = await _send_async(chat, question)

        answer = resp.text or ""
        is_uncertain = not context_chunks or len(context_chunks) < 2
        return answer, [], is_uncertain
    except Exception as exc:
        log.error("gemini_error", error=str(exc))
        return (
            "I encountered an error generating a response. "
            "Please check the Gemini API key and try again.",
            [],
            True,
        )


async def _send_async(chat, text: str):
    """Run the synchronous Gemini call in a worker thread."""
    import asyncio
    return await asyncio.to_thread(chat.send_message, text)
