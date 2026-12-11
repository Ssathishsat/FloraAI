"""Auth endpoint tests."""
import pytest
from httpx import AsyncClient, ASGITransport
from app.main import app


@pytest.fixture
async def client():
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        yield c


@pytest.mark.asyncio
async def test_register_and_login(client):
    # Register
    r = await client.post("/api/auth/register", json={
        "name": "Test User", "email": "test@floraai.test", "password": "password123"})
    assert r.status_code == 201
    data = r.json()
    assert "access_token" in data
    assert data["user"]["email"] == "test@floraai.test"

    # Duplicate register
    r2 = await client.post("/api/auth/register", json={
        "name": "Test User", "email": "test@floraai.test", "password": "password123"})
    assert r2.status_code == 409

    # Login
    r3 = await client.post("/api/auth/login", json={
        "email": "test@floraai.test", "password": "password123"})
    assert r3.status_code == 200
    assert "access_token" in r3.json()

    # Wrong password
    r4 = await client.post("/api/auth/login", json={
        "email": "test@floraai.test", "password": "wrongpass"})
    assert r4.status_code == 401


@pytest.mark.asyncio
async def test_profile_requires_auth(client):
    r = await client.get("/api/auth/profile")
    assert r.status_code == 403  # no bearer token


@pytest.mark.asyncio
async def test_health(client):
    r = await client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"
