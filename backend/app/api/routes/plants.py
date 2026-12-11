import uuid
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, File, HTTPException, UploadFile, status
from sqlalchemy.ext.asyncio import AsyncSession
from app.ai.plant_identifier import identify_plant
from app.core.dependencies import get_current_user_id
from app.database.base import get_db
from app.models.db_models import ScanHistory
from app.repositories.plant_repo import PlantRepository
from app.schemas.schemas import IdentificationOut, PlantCandidateOut, PlantDetailOut, ScanHistoryOut
from app.services.image_service import preprocess_for_identification, validate_and_read_image

router = APIRouter(prefix="/plants", tags=["Plants"])


@router.post("/identify", response_model=IdentificationOut)
async def identify(image: UploadFile = File(...),
                   user_id: str = Depends(get_current_user_id),
                   db: AsyncSession = Depends(get_db)):
    raw = await validate_and_read_image(image)
    processed = preprocess_for_identification(raw)
    result = await identify_plant(processed)
    repo = PlantRepository(db)
    top = result.candidates[0] if result.candidates else None
    scan = ScanHistory(
        id=str(uuid.uuid4()), user_id=user_id,
        candidates=[{"scientific_name": c.scientific_name, "common_name": c.common_name,
                     "family": c.family, "score": c.score, "thumbnail_url": c.thumbnail_url}
                    for c in result.candidates],
        top_scientific_name=top.scientific_name if top else None,
        top_common_name=top.common_name if top else None,
        top_score=top.score if top else None,
        is_confident=result.is_confident,
        needs_better_image=result.needs_better_image,
        scanned_at=datetime.now(timezone.utc))
    scan = await repo.create_scan(scan)
    return IdentificationOut(
        scan_id=scan.id,
        candidates=[PlantCandidateOut(scientific_name=c.scientific_name,
                                      common_name=c.common_name, family=c.family,
                                      score=c.score, thumbnail_url=c.thumbnail_url)
                    for c in result.candidates],
        is_confident=result.is_confident,
        needs_better_image=result.needs_better_image,
        identified_at=scan.scanned_at)


@router.get("/search", response_model=list[PlantDetailOut])
async def search(q: str, db: AsyncSession = Depends(get_db),
                 _: str = Depends(get_current_user_id)):
    if len(q) < 2:
        return []
    plants = await PlantRepository(db).search(q)
    return [_to_out(p) for p in plants]


@router.get("/{plant_id}", response_model=PlantDetailOut)
async def get_plant(plant_id: str, db: AsyncSession = Depends(get_db),
                    _: str = Depends(get_current_user_id)):
    repo = PlantRepository(db)
    plant = await repo.get_by_id(plant_id) or await repo.get_by_scientific_name(plant_id)
    if not plant:
        raise HTTPException(status_code=404, detail="Plant not found.")
    return _to_out(plant)


def _to_out(p) -> PlantDetailOut:
    from app.schemas.schemas import EdibilityOut, ResearchReferenceOut
    edibility = None
    if p.edibility:
        edibility = EdibilityOut(
            status=p.edibility.status,
            edible_parts=p.edibility.edible_parts or [],
            preparation_requirements=p.edibility.preparation_requirements or [],
            allergy_warnings=p.edibility.allergy_warnings or [],
            interactions=p.edibility.interactions or [],
            notes=p.edibility.notes)
    return PlantDetailOut(
        plant_id=p.id, scientific_name=p.scientific_name, common_name=p.common_name,
        family=p.family, category=p.category, description=p.description,
        image_url=p.image_url,
        physical_characteristics=p.physical_characteristics or [],
        habitat_distribution=p.habitat_distribution or [],
        parts_of_plant=p.parts_of_plant or [],
        food_culinary_uses=p.food_culinary_uses or [],
        traditional_uses=p.traditional_uses or [],
        agricultural_uses=p.agricultural_uses or [],
        commercial_industrial_uses=p.commercial_industrial_uses or [],
        traditional_medicinal_uses=p.traditional_medicinal_uses or [],
        scientifically_supported_properties=p.scientifically_supported_properties or [],
        evidence_limitations=p.evidence_limitations,
        toxicity_warnings=p.toxicity_warnings or [],
        safety_precautions=p.safety_precautions or [],
        information_sources=p.information_sources or [],
        edibility=edibility,
        research_references=[ResearchReferenceOut(title=r.title, authors=r.authors,
                                                   year=r.year, journal=r.journal, url=r.url)
                             for r in (p.research_references or [])],
        last_updated=p.updated_at)
