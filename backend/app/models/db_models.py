import uuid
from datetime import datetime, timezone
from sqlalchemy import Boolean, DateTime, Float, ForeignKey, Integer, String, Text, JSON
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.database.base import Base

# JSON type that uses JSONB on PostgreSQL and plain JSON elsewhere (SQLite tests)
PortableJSON = JSON().with_variant(JSONB(), "postgresql")


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _uuid() -> str:
    return str(uuid.uuid4())


class User(Base):
    __tablename__ = "users"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    email: Mapped[str] = mapped_column(String(254), nullable=False, unique=True)
    hashed_password: Mapped[str] = mapped_column(String(255), nullable=False)
    avatar_url: Mapped[str | None] = mapped_column(Text)
    language: Mapped[str] = mapped_column(String(10), default="en")
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now, onupdate=_now)
    scans: Mapped[list["ScanHistory"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    conversations: Mapped[list["Conversation"]] = relationship(back_populates="user", cascade="all, delete-orphan")


class Plant(Base):
    __tablename__ = "plants"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    scientific_name: Mapped[str] = mapped_column(String(255), nullable=False, unique=True, index=True)
    common_name: Mapped[str] = mapped_column(String(255), nullable=False)
    family: Mapped[str | None] = mapped_column(String(120))
    category: Mapped[str | None] = mapped_column(String(80))
    description: Mapped[str | None] = mapped_column(Text)
    image_url: Mapped[str | None] = mapped_column(Text)
    physical_characteristics: Mapped[list] = mapped_column(PortableJSON, default=list)
    habitat_distribution: Mapped[list] = mapped_column(PortableJSON, default=list)
    parts_of_plant: Mapped[list] = mapped_column(PortableJSON, default=list)
    food_culinary_uses: Mapped[list] = mapped_column(PortableJSON, default=list)
    traditional_uses: Mapped[list] = mapped_column(PortableJSON, default=list)
    agricultural_uses: Mapped[list] = mapped_column(PortableJSON, default=list)
    commercial_industrial_uses: Mapped[list] = mapped_column(PortableJSON, default=list)
    traditional_medicinal_uses: Mapped[list] = mapped_column(PortableJSON, default=list)
    scientifically_supported_properties: Mapped[list] = mapped_column(PortableJSON, default=list)
    evidence_limitations: Mapped[str | None] = mapped_column(Text)
    toxicity_warnings: Mapped[list] = mapped_column(PortableJSON, default=list)
    safety_precautions: Mapped[list] = mapped_column(PortableJSON, default=list)
    information_sources: Mapped[list] = mapped_column(PortableJSON, default=list)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now, onupdate=_now)
    edibility: Mapped["PlantEdibility | None"] = relationship(back_populates="plant", uselist=False, cascade="all, delete-orphan")
    research_references: Mapped[list["PlantResearchReference"]] = relationship(back_populates="plant", cascade="all, delete-orphan")
    diseases: Mapped[list["PlantDisease"]] = relationship(back_populates="plant", cascade="all, delete-orphan")


class PlantEdibility(Base):
    __tablename__ = "plant_edibility"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    plant_id: Mapped[str] = mapped_column(ForeignKey("plants.id", ondelete="CASCADE"), unique=True, index=True)
    status: Mapped[str] = mapped_column(String(20), default="unknown")
    edible_parts: Mapped[list] = mapped_column(PortableJSON, default=list)
    preparation_requirements: Mapped[list] = mapped_column(PortableJSON, default=list)
    allergy_warnings: Mapped[list] = mapped_column(PortableJSON, default=list)
    interactions: Mapped[list] = mapped_column(PortableJSON, default=list)
    notes: Mapped[str | None] = mapped_column(Text)
    plant: Mapped["Plant"] = relationship(back_populates="edibility")


class PlantResearchReference(Base):
    __tablename__ = "plant_research_references"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    plant_id: Mapped[str] = mapped_column(ForeignKey("plants.id", ondelete="CASCADE"), index=True)
    title: Mapped[str] = mapped_column(Text, nullable=False)
    authors: Mapped[str | None] = mapped_column(Text)
    year: Mapped[str | None] = mapped_column(String(10))
    journal: Mapped[str | None] = mapped_column(Text)
    url: Mapped[str | None] = mapped_column(Text)
    plant: Mapped["Plant"] = relationship(back_populates="research_references")


class PlantDisease(Base):
    __tablename__ = "plant_diseases"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    plant_id: Mapped[str] = mapped_column(ForeignKey("plants.id", ondelete="CASCADE"), index=True)
    disease_name: Mapped[str] = mapped_column(String(200), nullable=False)
    symptoms: Mapped[list] = mapped_column(PortableJSON, default=list)
    causes: Mapped[list] = mapped_column(PortableJSON, default=list)
    prevention: Mapped[list] = mapped_column(PortableJSON, default=list)
    confidence: Mapped[float | None] = mapped_column(Float)
    plant: Mapped["Plant"] = relationship(back_populates="diseases")


class ScanHistory(Base):
    __tablename__ = "scan_history"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    image_url: Mapped[str | None] = mapped_column(Text)
    candidates: Mapped[list] = mapped_column(PortableJSON, default=list)
    top_scientific_name: Mapped[str | None] = mapped_column(String(255))
    top_common_name: Mapped[str | None] = mapped_column(String(255))
    top_score: Mapped[float | None] = mapped_column(Float)
    is_confident: Mapped[bool] = mapped_column(Boolean, default=False)
    needs_better_image: Mapped[bool] = mapped_column(Boolean, default=False)
    scanned_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
    user: Mapped["User"] = relationship(back_populates="scans")


class Conversation(Base):
    __tablename__ = "conversations"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    plant_id: Mapped[str | None] = mapped_column(ForeignKey("plants.id", ondelete="SET NULL"), nullable=True)
    title: Mapped[str | None] = mapped_column(String(255))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now, onupdate=_now)
    user: Mapped["User"] = relationship(back_populates="conversations")
    messages: Mapped[list["ChatMessage"]] = relationship(
        back_populates="conversation", cascade="all, delete-orphan",
        order_by="ChatMessage.created_at")


class ChatMessage(Base):
    __tablename__ = "chat_messages"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    conversation_id: Mapped[str] = mapped_column(ForeignKey("conversations.id", ondelete="CASCADE"), index=True)
    role: Mapped[str] = mapped_column(String(20), nullable=False)
    type: Mapped[str] = mapped_column(String(20), default="text")
    text: Mapped[str | None] = mapped_column(Text)
    image_url: Mapped[str | None] = mapped_column(Text)
    sources: Mapped[list] = mapped_column(PortableJSON, default=list)
    is_uncertain: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
    conversation: Mapped["Conversation"] = relationship(back_populates="messages")


class UserFeedback(Base):
    __tablename__ = "user_feedback"
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    user_id: Mapped[str | None] = mapped_column(ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    scan_id: Mapped[str | None] = mapped_column(ForeignKey("scan_history.id", ondelete="SET NULL"), nullable=True)
    rating: Mapped[int | None] = mapped_column(Integer)
    comment: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_now)
