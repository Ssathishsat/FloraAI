import structlog
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from app.api.middleware.rate_limit import RateLimitMiddleware
from app.api.routes import auth, chat, feedback, plants
from app.core.config import get_settings
from app.database.base import engine, Base
from app.rag.knowledge_base import ingest_knowledge_base

log = structlog.get_logger()
settings = get_settings()


@asynccontextmanager
async def lifespan(app: FastAPI):
    log.info("floraai_starting", version=settings.app_version)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    try:
        count = ingest_knowledge_base(settings.knowledge_base_dir)
        log.info("knowledge_base_ingested", chunks=count)
    except Exception as exc:
        log.warning("knowledge_base_ingest_failed", error=str(exc))
    yield
    await engine.dispose()
    log.info("floraai_stopped")


app = FastAPI(
    title="FloraAI API",
    description="AI-Powered Plant Identification & Intelligent Plant Assistant",
    version=settings.app_version,
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(CORSMiddleware, allow_origins=settings.allowed_origins,
                   allow_credentials=True, allow_methods=["*"], allow_headers=["*"])
app.add_middleware(RateLimitMiddleware)

API = "/api"
app.include_router(auth.router, prefix=API)
app.include_router(plants.router, prefix=API)
app.include_router(chat.router, prefix=API)
app.include_router(chat.plant_history_router, prefix=API)
app.include_router(feedback.router, prefix=API)


@app.get("/health", tags=["Health"])
async def health():
    return {"status": "ok", "version": settings.app_version}


@app.exception_handler(Exception)
async def global_exception_handler(request, exc: Exception):
    log.error("unhandled_exception", error=str(exc), path=str(request.url))
    return JSONResponse(status_code=500,
                        content={"detail": "An internal error occurred. Please try again."})
