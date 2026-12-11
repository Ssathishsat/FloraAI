# FloraAI Setup Guide

## 1. Environment Setup

### Backend (.env)
Copy `.env.example` → `backend/.env` and set:

```
# MANDATORY
SECRET_KEY=<python -c "import secrets; print(secrets.token_hex(32))">
DATABASE_URL=postgresql+asyncpg://floraai:password@localhost:5432/floraai

# AI features (without these, placeholder mode runs)
PLANTNET_API_KEY=<from https://my.plantnet.org/>
OPENAI_API_KEY=<from https://platform.openai.com/>
```

### Database
```sql
CREATE DATABASE floraai;
CREATE USER floraai WITH PASSWORD 'strongpassword';
GRANT ALL PRIVILEGES ON DATABASE floraai TO floraai;
```

Then run migrations:
```bash
cd backend
alembic upgrade head
```

## 2. Running

### Backend
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload
# Swagger UI: http://localhost:8000/docs
```

### Flutter
```bash
cd flora_ai
flutter pub get
flutter run                                    # Android emulator
flutter run --dart-define=API_BASE_URL=http://<PC_IP>:8000   # Real device
```

## 3. Verification Checklist

- [ ] `GET /health` → `{"status": "ok"}`
- [ ] Register + login via `/docs` or the app
- [ ] Identify a plant image (with PlantNet key)
- [ ] Chat: ask "What is tulsi used for?"
- [ ] Tamil: switch language in chat, ask a question
- [ ] History appears after scans
- [ ] Invalid image upload rejected (422)

## 4. Troubleshooting

| Problem | Fix |
|---|---|
| `ModuleNotFoundError: asyncpg` | `pip install asyncpg` or use SQLite default |
| passlib bcrypt error | `pip install bcrypt==4.0.1` |
| `10.0.2.2` unreachable | Use real IP; same Wi-Fi; allow port in firewall |
| 429 responses | Rate limit (60/min/IP) — wait or raise RATE_LIMIT_PER_MINUTE |
| Chat says "API key required" | Set GEMINI_API_KEY in backend .env, restart server |
| Identification placeholder | Set PLANTNET_API_KEY in backend .env |
| Gemini 404 model error | Use `gemini-3.5-flash-lite`; run `list_models` to see available |
