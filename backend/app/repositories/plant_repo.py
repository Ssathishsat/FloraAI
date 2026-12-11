from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from app.models.db_models import Plant, ScanHistory


class PlantRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_scientific_name(self, name: str) -> Plant | None:
        r = await self.db.execute(
            select(Plant).where(Plant.scientific_name == name)
            .options(selectinload(Plant.edibility),
                     selectinload(Plant.research_references),
                     selectinload(Plant.diseases)))
        return r.scalars().first()

    async def get_by_id(self, plant_id: str) -> Plant | None:
        r = await self.db.execute(
            select(Plant).where(Plant.id == plant_id)
            .options(selectinload(Plant.edibility),
                     selectinload(Plant.research_references),
                     selectinload(Plant.diseases)))
        return r.scalars().first()

    async def search(self, query: str, limit: int = 20) -> list[Plant]:
        q = f"%{query}%"
        r = await self.db.execute(
            select(Plant).where(
                Plant.common_name.ilike(q) | Plant.scientific_name.ilike(q)
            ).limit(limit))
        return list(r.scalars().all())

    async def create_scan(self, scan: ScanHistory) -> ScanHistory:
        self.db.add(scan)
        await self.db.flush()
        return scan

    async def get_user_scans(self, user_id: str) -> list[ScanHistory]:
        r = await self.db.execute(
            select(ScanHistory).where(ScanHistory.user_id == user_id)
            .order_by(ScanHistory.scanned_at.desc()))
        return list(r.scalars().all())

    async def delete_scan(self, scan_id: str, user_id: str) -> bool:
        r = await self.db.execute(
            select(ScanHistory).where(
                ScanHistory.id == scan_id, ScanHistory.user_id == user_id))
        scan = r.scalars().first()
        if not scan:
            return False
        await self.db.delete(scan)
        return True
