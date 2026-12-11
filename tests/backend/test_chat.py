"""Chatbot endpoint tests."""
import pytest
import uuid
from httpx import AsyncClient, ASGITransport
from app.main import app


async def _get_token(client) -> str:
    r = await client.post("/api/auth/register", json={
        "name": "Chat Tester", "email": "chat@floraai.test", "password": "pass1234"})
    if r.status_code == 409:
        r = await client.post("/api/auth/login", json={
            "email": "chat@floraai.test", "password": "pass1234"})
    return r.json()["access_token"]


@pytest.fixture
async def auth_client():
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        token = await _get_token(c)
        c.headers["Authorization"] = f"Bearer {token}"
        yield c


@pytest.mark.asyncio
async def test_send_message(auth_client):
    conv_id = str(uuid.uuid4())
    r = await auth_client.post("/api/chat/message", json={
        "conversation_id": conv_id,
        "message": "What is tulsi used for?",
        "language": "en"})
    assert r.status_code == 200
    data = r.json()
    assert data["role"] == "assistant"
    assert "id" in data
    assert "conversation_id" in data


@pytest.mark.asyncio
async def test_send_message_tamil(auth_client):
    conv_id = str(uuid.uuid4())
    r = await auth_client.post("/api/chat/message", json={
        "conversation_id": conv_id,
        "message": "What is neem?",
        "language": "ta"})
    assert r.status_code == 200
    assert r.json()["role"] == "assistant"


@pytest.mark.asyncio
async def test_chat_history(auth_client):
    r = await auth_client.get("/api/chat/history")
    assert r.status_code == 200
    assert isinstance(r.json(), list)


@pytest.mark.asyncio
async def test_message_too_long(auth_client):
    conv_id = str(uuid.uuid4())
    r = await auth_client.post("/api/chat/message", json={
        "conversation_id": conv_id,
        "message": "x" * 5000,  # exceeds 4096 limit
        "language": "en"})
    assert r.status_code == 422


@pytest.mark.asyncio
async def test_delete_conversation(auth_client):
    conv_id = str(uuid.uuid4())
    # Create conversation first
    await auth_client.post("/api/chat/message", json={
        "conversation_id": conv_id, "message": "Hello", "language": "en"})
    r = await auth_client.delete(f"/api/chat/history/{conv_id}")
    assert r.status_code == 204
