import httpx
import io
from PIL import Image

BASE = "http://127.0.0.1:8000"

with httpx.Client(base_url=BASE, timeout=60) as c:
    r = c.post("/api/auth/login", json={"email": "smoke@floraai.dev", "password": "pass1234"})
    c.headers["Authorization"] = "Bearer " + r.json()["access_token"]

    # Tamil question
    r = c.post("/api/chat/message", json={
        "conversation_id": "tamil-conv-001",
        "message": "What is neem used for?",
        "language": "ta"})
    d = r.json()
    print("TAMIL CHAT:", r.status_code)
    print("ANSWER:", (d.get("text") or "")[:400])
    print()

    # Image message
    img = Image.new("RGB", (300, 300), color=(34, 139, 34))
    buf = io.BytesIO()
    img.save(buf, format="JPEG")
    r = c.post("/api/chat/image-message",
               files={"image": ("plant.jpg", buf.getvalue(), "image/jpeg")},
               data={"conversation_id": "img-conv-001",
                     "question": "What plant is this?", "language": "en"})
    print("IMAGE CHAT:", r.status_code)
    print("ANSWER:", (r.json().get("text") or "")[:300])
