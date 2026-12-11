from __future__ import annotations
import httpx
import structlog
from app.core.config import get_settings

log = structlog.get_logger()
settings = get_settings()


class PlantCandidate:
    def __init__(self, scientific_name: str, common_name: str,
                 family: str | None, score: float | None,
                 thumbnail_url: str | None = None):
        self.scientific_name = scientific_name
        self.common_name = common_name
        self.family = family
        self.score = score
        self.thumbnail_url = thumbnail_url


class IdentificationResult:
    def __init__(self, candidates: list[PlantCandidate],
                 is_confident: bool, needs_better_image: bool):
        self.candidates = candidates
        self.is_confident = is_confident
        self.needs_better_image = needs_better_image


async def identify_plant(image_bytes: bytes, filename: str = "plant.jpg") -> IdentificationResult:
    if not settings.plantnet_api_key:
        log.warning("PLANTNET_API_KEY not configured – returning placeholder")
        return IdentificationResult(
            candidates=[PlantCandidate(
                scientific_name="API_KEY_NOT_CONFIGURED",
                common_name="Set PLANTNET_API_KEY in .env to enable real identification",
                family=None, score=None)],
            is_confident=False, needs_better_image=False)

    try:
        async with httpx.AsyncClient(timeout=30) as client:
            resp = await client.post(
                settings.plantnet_api_url,
                params={"api-key": settings.plantnet_api_key, "nb-results": 5},
                files={"images": (filename, image_bytes, "image/jpeg")},
                data={"organs": ["auto"]},
            )
            resp.raise_for_status()
            data = resp.json()
    except Exception as exc:
        log.error("plantnet_error", error=str(exc))
        raise

    candidates: list[PlantCandidate] = []
    for r in data.get("results", []):
        sp = r.get("species", {})
        sci = sp.get("scientificNameWithoutAuthor", "Unknown")
        commons: list = sp.get("commonNames", [])
        family = sp.get("family", {}).get("scientificNameWithoutAuthor")
        score = r.get("score")
        imgs = r.get("images", [])
        thumb = imgs[0].get("url", {}).get("s") if imgs else None
        candidates.append(PlantCandidate(sci, commons[0] if commons else sci, family, score, thumb))

    top_score = candidates[0].score if candidates else None
    is_confident = top_score is not None and top_score >= settings.min_confidence_threshold
    needs_better = not candidates or (top_score is not None and top_score < 0.15)
    return IdentificationResult(candidates, is_confident, needs_better)
