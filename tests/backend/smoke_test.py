"""End-to-end smoke test against the running server."""
import io
import httpx
from PIL import Image

BASE = "http://127.0.0.1:8000"


def make_jpeg():
    img = Image.new("RGB", (200, 200), color=(34, 139, 34))
    buf = io.BytesIO()
    img.save(buf, format="JPEG")
    return buf.getvalue()


def main():
    with httpx.Client(base_url=BASE, timeout=30) as c:
        # 1. Register
        r = c.post("/api/auth/register", json={
            "name": "Smoke Tester", "email": "smoke@floraai.dev",
            "password": "pass1234"})
        print("REGISTER:", r.status_code)
        if r.status_code == 200 or r.status_code == 201:
            token = r.json()["access_token"]
        else:  # already exists → login
            r = c.post("/api/auth/login", json={
                "email": "smoke@floraai.dev", "password": "pass1234"})
            print("LOGIN:", r.status_code)
            token = r.json()["access_token"]
        c.headers["Authorization"] = f"Bearer {token}"

        # 2. Profile
        r = c.get("/api/auth/profile")
        print("PROFILE:", r.status_code, r.json().get("name"))

        # 3. Identify plant
        r = c.post("/api/plants/identify",
                   files={"image": ("plant.jpg", make_jpeg(), "image/jpeg")})
        print("IDENTIFY:", r.status_code)
        d = r.json()
        print("  scan_id:", d.get("scan_id"))
        print("  candidates:", len(d.get("candidates", [])))
        print("  is_confident:", d.get("is_confident"))

        # 4. Chat message
        r = c.post("/api/chat/message", json={
            "conversation_id": "smoke-conv-001",
            "message": "What is tulsi used for?",
            "language": "en"})
        print("CHAT:", r.status_code)
        if r.status_code == 200:
            print("  role:", r.json()["role"])
            print("  text:", (r.json().get("text") or "")[:120], "...")
        else:
            print("  error:", r.text[:200])

        # 5. Chat history
        r = c.get("/api/chat/history")
        print("CHAT HISTORY:", r.status_code, "items:", len(r.json()))

        # 6. Plant history
        r = c.get("/api/plant-history")
        print("PLANT HISTORY:", r.status_code, "items:", len(r.json()))

        # 7. Feedback
        r = c.post("/api/feedback", json={"rating": 5, "comment": "Great app!"})
        print("FEEDBACK:", r.status_code)

        # 8. Invalid image rejection
        r = c.post("/api/plants/identify",
                   files={"image": ("bad.txt", b"not an image", "text/plain")})
        print("INVALID IMAGE (expect 422):", r.status_code)

        print("\nSMOKE TEST COMPLETE")


if __name__ == "__main__":
    main()
