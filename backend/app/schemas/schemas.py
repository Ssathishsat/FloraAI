from __future__ import annotations
from datetime import datetime
from pydantic import BaseModel, EmailStr, Field, field_validator


class RegisterRequest(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    email: EmailStr
    password: str = Field(min_length=6, max_length=128)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class UserOut(BaseModel):
    id: str
    name: str
    email: str
    avatar_url: str | None = None
    language: str = "en"
    created_at: datetime | None = None
    model_config = {"from_attributes": True}


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user: UserOut


class PlantCandidateOut(BaseModel):
    scientific_name: str
    common_name: str
    family: str | None = None
    score: float | None = None
    thumbnail_url: str | None = None


class IdentificationOut(BaseModel):
    scan_id: str
    candidates: list[PlantCandidateOut]
    is_confident: bool
    needs_better_image: bool
    image_url: str | None = None
    identified_at: datetime | None = None


class EdibilityOut(BaseModel):
    status: str
    edible_parts: list[str] = []
    preparation_requirements: list[str] = []
    allergy_warnings: list[str] = []
    interactions: list[str] = []
    notes: str | None = None
    model_config = {"from_attributes": True}


class ResearchReferenceOut(BaseModel):
    title: str
    authors: str | None = None
    year: str | None = None
    journal: str | None = None
    url: str | None = None
    model_config = {"from_attributes": True}


class PlantDetailOut(BaseModel):
    plant_id: str
    scientific_name: str
    common_name: str
    family: str | None = None
    category: str | None = None
    description: str | None = None
    image_url: str | None = None
    physical_characteristics: list[str] = []
    habitat_distribution: list[str] = []
    parts_of_plant: list[str] = []
    food_culinary_uses: list[str] = []
    traditional_uses: list[str] = []
    agricultural_uses: list[str] = []
    commercial_industrial_uses: list[str] = []
    traditional_medicinal_uses: list[str] = []
    scientifically_supported_properties: list[str] = []
    evidence_limitations: str | None = None
    toxicity_warnings: list[str] = []
    safety_precautions: list[str] = []
    information_sources: list[str] = []
    edibility: EdibilityOut | None = None
    research_references: list[ResearchReferenceOut] = []
    last_updated: datetime | None = None
    model_config = {"from_attributes": True}


class ScanHistoryOut(BaseModel):
    scan_id: str
    user_id: str
    image_url: str | None = None
    top_candidate: PlantCandidateOut | None = None
    is_confident: bool = False
    scanned_at: datetime | None = None
    model_config = {"from_attributes": True}


class ChatMessageRequest(BaseModel):
    conversation_id: str
    message: str = Field(min_length=1, max_length=4096)
    plant_id: str | None = None
    language: str = "en"

    @field_validator("language")
    @classmethod
    def validate_language(cls, v: str) -> str:
        return v if v in ("en", "ta", "hi") else "en"


class ChatMessageOut(BaseModel):
    id: str
    conversation_id: str
    role: str
    type: str = "text"
    text: str | None = None
    image_url: str | None = None
    sources: list[str] = []
    is_uncertain: bool = False
    created_at: datetime | None = None
    model_config = {"from_attributes": True}


class ConversationOut(BaseModel):
    id: str
    plant_id: str | None = None
    title: str | None = None
    messages: list[ChatMessageOut] = []
    created_at: datetime | None = None
    updated_at: datetime | None = None
    model_config = {"from_attributes": True}


class FeedbackRequest(BaseModel):
    scan_id: str | None = None
    rating: int | None = Field(None, ge=1, le=5)
    comment: str | None = Field(None, max_length=2000)


class FeedbackOut(BaseModel):
    id: str
    created_at: datetime | None = None
    model_config = {"from_attributes": True}
