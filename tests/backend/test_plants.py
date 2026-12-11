"""Plant identification and detail endpoint tests."""
import io
import pytest
from PIL import Image
from httpx import AsyncClient, ASGITransport
from app.main import app


def _make_jpeg_bytes() -> bytes:
    """Generate a minimal valid JPEG for testing."""
    img = Image.new("RGB", (100, 100), color=(34, 139, 34))
    buf = io.BytesIO()
    img.save(buf, format="JPEG")
    return buf.getvalue()


async def _get_token(client) -> str:
    r = await client.post("/api/auth/register", json={
        "name": "Plant Tester", "email": "plants@floraai.test", "password": "pass1234"})
    if r.status_code == 409:
        r = await client.post("/api/auth/login", json={
            "email": "plants@floraai.test", "password": "pass1234"})
    return r.json()["access_token"]


@pytest.fixture
async def auth_client():
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        token = await _get_token(c)
        c.headers["Authorization"] = f"Bearer {token}"
        yield c


@pytest.mark.asyncio
async def test_identify_plant(auth_client):
    jpeg = _make_jpeg_bytes()
    r = await auth_client.post("/api/plants/identify",
        files={"image": ("plant.jpg", jpeg, "image/jpeg")})
    # 200 OK even when API key not configured (returns placeholder)
    assert r.status_code == 200
    data = r.json()
    assert "scan_id" in data
    assert "candidates" in data
    assert isinstance(data["candidates"], list)
    assert "is_confident" in data
    assert "needs_better_image" in data


@pytest.mark.asyncio
async def test_identify_invalid_file(auth_client):
    r = await auth_client.post("/api/plants/identify",
        files={"image": ("bad.txt", b"not an image", "text/plain")})
    assert r.status_code == 422


@pytest.mark.asyncio
async def test_search_plants(auth_client):
    r = await auth_client.get("/api/plants/search?q=tulsi")
    assert r.status_code == 200
    assert isinstance(r.json(), list)


@pytest.mark.asyncio
async def test_search_too_short(auth_client):
    r = await auth_client.get("/api/plants/search?q=t")
    assert r.status_code == 200
    assert r.json() == []


@pytest.mark.asyncio
async def test_plant_not_found(auth_client):
    r = await auth_client.get("/api/plants/nonexistent-plant-id-xyz")
    assert r.status_code == 404
