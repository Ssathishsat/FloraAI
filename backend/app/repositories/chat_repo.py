from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from app.models.db_models import ChatMessage, Conversation


class ChatRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_or_create_conversation(
        self, conversation_id: str, user_id: str, plant_id: str | None = None
    ) -> Conversation:
        r = await self.db.execute(
            select(Conversation)
            .where(Conversation.id == conversation_id, Conversation.user_id == user_id)
            .options(selectinload(Conversation.messages)))
        convo = r.scalars().first()
        if convo is None:
            convo = Conversation(id=conversation_id, user_id=user_id, plant_id=plant_id)
            self.db.add(convo)
            await self.db.flush()
        return convo

    async def add_message(self, msg: ChatMessage) -> ChatMessage:
        self.db.add(msg)
        await self.db.flush()
        await self.db.refresh(msg)
        return msg

    async def get_conversation_messages(self, conversation_id: str) -> list[ChatMessage]:
        """Fetch all messages of a conversation (safe for async usage)."""
        r = await self.db.execute(
            select(ChatMessage)
            .where(ChatMessage.conversation_id == conversation_id)
            .order_by(ChatMessage.created_at))
        return list(r.scalars().all())

    async def get_user_conversations(self, user_id: str) -> list[Conversation]:
        r = await self.db.execute(
            select(Conversation).where(Conversation.user_id == user_id)
            .options(selectinload(Conversation.messages))
            .order_by(Conversation.updated_at.desc()))
        return list(r.scalars().all())

    async def delete_conversation(self, convo_id: str, user_id: str) -> bool:
        r = await self.db.execute(
            select(Conversation).where(
                Conversation.id == convo_id, Conversation.user_id == user_id))
        convo = r.scalars().first()
        if not convo:
            return False
        await self.db.delete(convo)
        return True
