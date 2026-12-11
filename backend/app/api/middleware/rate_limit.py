import time
from collections import defaultdict
from fastapi import Request, Response
from starlette.middleware.base import BaseHTTPMiddleware
from app.core.config import get_settings

settings = get_settings()
_counters: dict[str, list[float]] = defaultdict(list)


class RateLimitMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next) -> Response:
        ip = request.client.host if request.client else "unknown"
        now = time.time()
        _counters[ip] = [t for t in _counters[ip] if now - t < 60.0]
        if len(_counters[ip]) >= settings.rate_limit_per_minute:
            return Response(
                content='{"detail":"Too many requests. Please slow down."}',
                status_code=429, media_type="application/json")
        _counters[ip].append(now)
        return await call_next(request)
