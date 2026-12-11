import uuid
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.dependencies import get_current_user_id
from app.database.base import get_db
from app.models.db_models import ChatMessage
from app.rag.knowledge_base import generate_answer, retrieve_context
from app.repositories.chat_repo import ChatRepository
from app.repositories.plant_repo import PlantRepository
from app.schemas.schemas import ChatMessageOut, ChatMessageRequest, ConversationOut
from app.services.image_service import preprocess_for_identification, validate_and_read_image
from app.ai.plant_identifier import identify_plant

router = APIRouter(prefix="/chat", tags=["Chatbot"])
plant_history_router = APIRouter(prefix="/plant-history", tags=["History"])


@router.post("/message", response_model=ChatMessageOut)
async def send_message(payload: ChatMessageRequest,
                       user_id: str = Depends(get_current_user_id),
                       db: AsyncSession = Depends(get_db)):
    chat_repo = ChatRepository(db)
    plant_repo = PlantRepository(db)
    convo = await chat_repo.get_or_create_conversation(
        payload.conversation_id, user_id, payload.plant_id)

    # Save user message
    user_msg = ChatMessage(id=str(uuid.uuid4()), conversation_id=convo.id,
                           role="user", type="text", text=payload.message,
                           created_at=datetime.now(timezone.utc))
    await chat_repo.add_message(user_msg)

    # Resolve plant name for RAG context
    plant_name: str | None = None
    if payload.plant_id:
        plant = (await plant_repo.get_by_id(payload.plant_id) or
                 await plant_repo.get_by_scientific_name(payload.plant_id))
        if plant:
            plant_name = plant.scientific_name

    # RAG pipeline
    context = await retrieve_context(payload.message, plant_name)
    history = [{"role": m.role, "content": m.text or ""}
               for m in await chat_repo.get_conversation_messages(convo.id) if m.text]
    answer, sources, is_uncertain = await generate_answer(
        payload.message, context, payload.language, history)

    asst_msg = ChatMessage(id=str(uuid.uuid4()), conversation_id=convo.id,
                           role="assistant", type="text", text=answer,
                           sources=sources, is_uncertain=is_uncertain,
                           created_at=datetime.now(timezone.utc))
    await chat_repo.add_message(asst_msg)
    return ChatMessageOut.model_validate(asst_msg)


@router.post("/image-message", response_model=ChatMessageOut)
async def send_image_message(
        image: UploadFile = File(...),
        conversation_id: str = Form(...),
        question: str | None = Form(None),
        language: str = Form("en"),
        user_id: str = Depends(get_current_user_id),
        db: AsyncSession = Depends(get_db)):
    chat_repo = ChatRepository(db)
    raw = await validate_and_read_image(image)
    processed = preprocess_for_identification(raw)
    id_result = await identify_plant(processed)
    top = id_result.candidates[0] if id_result.candidates else None
    plant_name = top.scientific_name if top else None
    # Detect unconfigured identification service (placeholder candidate)
    id_service_off = bool(top and top.scientific_name == "API_KEY_NOT_CONFIGURED")

    convo = await chat_repo.get_or_create_conversation(conversation_id, user_id)

    if top and id_result.is_confident:
        combined = (f"The plant appears to be {top.common_name} ({top.scientific_name}). "
                    f"{question or 'Tell me about this plant.'}")
    elif top:
        combined = (f"Possible (low-confidence) identification: {top.common_name} "
                    f"({top.scientific_name}). {question or 'Tell me about this plant.'}")
    else:
        combined = question or "What plant is in this image?"

    user_msg = ChatMessage(id=str(uuid.uuid4()), conversation_id=convo.id,
                           role="user", type="mixed" if question else "image",
                           text=question, created_at=datetime.now(timezone.utc))
    await chat_repo.add_message(user_msg)

    context = await retrieve_context(combined, plant_name)
    history = [{"role": m.role, "content": m.text or ""}
               for m in await chat_repo.get_conversation_messages(convo.id) if m.text]
    answer, sources, is_uncertain = await generate_answer(combined, context, language, history)

    if id_service_off:
        answer = ("📷 Plant identification is not configured yet. "
                  "Set PLANTNET_API_KEY in the backend .env to enable real identification.\n\n"
                  "Meanwhile, here is what I can tell you from my plant knowledge base:")
    elif id_result.needs_better_image:
        answer = ("📷 The image quality is insufficient for confident identification. "
                  "Please try a clearer photo showing leaves, flowers, or fruit.\n\n" + answer)
    elif top and not id_result.is_confident:
        answer = (f"⚠️ **Low-confidence identification**: The plant may be "
                  f"*{top.common_name}* ({top.scientific_name}), but I am not certain. "
                  f"Please use a clearer image for a reliable result.\n\n{answer}")

    asst_msg = ChatMessage(id=str(uuid.uuid4()), conversation_id=convo.id,
                           role="assistant", type="text", text=answer,
                           sources=sources, is_uncertain=is_uncertain or not id_result.is_confident,
                           created_at=datetime.now(timezone.utc))
    await chat_repo.add_message(asst_msg)
    return ChatMessageOut.model_validate(asst_msg)


@router.get("/history", response_model=list[ConversationOut])
async def get_history(user_id: str = Depends(get_current_user_id),
                      db: AsyncSession = Depends(get_db)):
    convos = await ChatRepository(db).get_user_conversations(user_id)
    return [ConversationOut.model_validate(c) for c in convos]


@router.get("/history/{conversation_id}", response_model=ConversationOut)
async def get_conversation(conversation_id: str,
                           user_id: str = Depends(get_current_user_id),
                           db: AsyncSession = Depends(get_db)):
    for c in await ChatRepository(db).get_user_conversations(user_id):
        if c.id == conversation_id:
            return ConversationOut.model_validate(c)
    raise HTTPException(status_code=404, detail="Conversation not found.")


@router.delete("/history/{conversation_id}", status_code=204)
async def delete_conversation(conversation_id: str,
                              user_id: str = Depends(get_current_user_id),
                              db: AsyncSession = Depends(get_db)):
    deleted = await ChatRepository(db).delete_conversation(conversation_id, user_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Conversation not found.")


# ── /api/plant-history alias ──────────────────────────────────────────────────
@plant_history_router.get("", response_model=list)
async def get_plant_history(user_id: str = Depends(get_current_user_id),
                            db: AsyncSession = Depends(get_db)):
    from app.repositories.plant_repo import PlantRepository
    from app.api.routes.plants import _to_out
    scans = await PlantRepository(db).get_user_scans(user_id)
    from app.schemas.schemas import PlantCandidateOut, ScanHistoryOut
    result = []
    for s in scans:
        top = None
        if s.candidates:
            c = s.candidates[0]
            top = PlantCandidateOut(scientific_name=c.get("scientific_name", ""),
                                    common_name=c.get("common_name", ""),
                                    family=c.get("family"), score=c.get("score"),
                                    thumbnail_url=c.get("thumbnail_url"))
        result.append(ScanHistoryOut(scan_id=s.id, user_id=s.user_id,
                                     image_url=s.image_url, top_candidate=top,
                                     is_confident=s.is_confident, scanned_at=s.scanned_at))
    return result


@plant_history_router.delete("/{scan_id}", status_code=204)
async def delete_plant_history(scan_id: str,
                               user_id: str = Depends(get_current_user_id),
                               db: AsyncSession = Depends(get_db)):
    deleted = await PlantRepository(db).delete_scan(scan_id, user_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Scan not found.")
