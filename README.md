# 🌿 FloraAI

**AI-Powered Universal Plant Identification & Intelligent Plant Assistant**

FloraAI is a production-oriented mobile application that identifies plants from photos and provides detailed, verified information about their uses, edibility, medicinal research, agricultural applications, and safety — with a RAG-powered conversational assistant supporting English, Tamil, and Hindi.

---

## ⚠️ Safety Disclaimer

FloraAI is for **educational purposes only**. AI identification can be incorrect. **Never consume any plant based solely on AI output.** Always consult a qualified botanist or medical professional for identification, food safety, and health decisions.

---

## 📁 Project Structure

```
flora_ai/
├── lib/                      # Flutter mobile app
│   ├── core/                 # Constants, theme, network, errors
│   ├── models/               # Data models (plain Dart)
│   ├── providers/            # Riverpod state management
│   ├── services/             # API services (auth, plants, chat)
│   ├── screens/              # All UI screens
│   ├── widgets/              # Reusable components
│   ├── routing/              # GoRouter configuration
│   └── localization/         # EN / TA / HI strings
├── backend/                  # Python FastAPI backend
│   ├── app/
│   │   ├── api/routes/       # REST endpoints
│   │   ├── ai/               # PlantNet identification
│   │   ├── rag/              # ChromaDB + LLM pipeline
│   │   ├── core/             # Config, security, DI
│   │   ├── models/           # SQLAlchemy ORM
│   │   ├── repositories/     # DB operations
│   │   ├── schemas/          # Pydantic schemas
│   │   ├── services/         # Image validation/preprocessing
│   │   └── main.py
│   ├── alembic/              # DB migrations
│   └── requirements.txt
├── knowledge_base/           # Verified plant documents (RAG source)
│   ├── plants/               # Tulsi, Neem, ...
│   ├── research/             # Methodology & limitations
│   └── safety/               # Safety guidelines
├── docker/                   # Docker deployment
├── tests/                    # Backend + smoke tests
└── .env.example              # Environment template
```

---

## 🚀 Quick Start

### Prerequisites
- Flutter 3.x (stable)
- Python 3.11+
- PostgreSQL 14+ (optional for dev — SQLite fallback works)

### 1. Backend

```bash
cd backend

# Copy and configure environment
cp ../.env.example .env
# Edit .env — set SECRET_KEY, and API keys when available

# Install dependencies
pip install -r requirements.txt

# Run the server (dev mode, SQLite)
uvicorn app.main:app --reload --port 8000

# API docs available at:
# http://localhost:8000/docs
```

### 2. Flutter App

```bash
cd flora_ai   # (the Flutter project root)

flutter pub get
flutter run
```

**Note for Android emulator:** the app defaults to `http://10.0.2.2:8000` (emulator's alias for host localhost). For a real device, run with:
```bash
flutter run --dart-define=API_BASE_URL=http://YOUR_PC_IP:8000
```

### 3. API Keys (required for real AI features)

| Key | Where to get it | Purpose |
|---|---|---|
| `GEMINI_API_KEY` | https://aistudio.google.com/apikey | Chatbot LLM + embeddings (configured) |
| `PLANTNET_API_KEY` | https://my.plantnet.org/ | Real plant identification (needed) |

**Gemini is now the default LLM** (`gemini-3.5-flash-lite` for chat, `gemini-embedding-001` for RAG). OpenAI keys are optional and unused.

Without a PlantNet key, identification runs in a clearly-labeled placeholder mode — the chatbot, RAG, Tamil/Hindi support, history, and all other features work fully.

---

## 🔌 API Endpoints

| Method | Path | Purpose |
|---|---|---|
| POST | `/api/auth/register` | Create account |
| POST | `/api/auth/login` | Login (JWT) |
| GET | `/api/auth/profile` | Current user |
| POST | `/api/plants/identify` | Upload image → ranked candidates |
| GET | `/api/plants/search?q=` | Search plants |
| GET | `/api/plants/{plant_id}` | Full plant detail |
| POST | `/api/chat/message` | Text chat (RAG) |
| POST | `/api/chat/image-message` | Image chat (identify + answer) |
| GET | `/api/chat/history` | List conversations |
| DELETE | `/api/chat/history/{id}` | Delete conversation |
| GET | `/api/plant-history` | Scan history |
| DELETE | `/api/plant-history/{id}` | Delete scan |
| POST | `/api/feedback` | Submit feedback |
| GET | `/health` | Health check |

---

## 🗄️ Database

Tables: `users`, `plants`, `plant_edibility`, `plant_research_references`, `plant_diseases`, `scan_history`, `conversations`, `chat_messages`, `user_feedback`.

**PostgreSQL setup:**
```sql
CREATE DATABASE floraai;
CREATE USER floraai WITH PASSWORD 'strongpassword';
GRANT ALL PRIVILEGES ON DATABASE floraai TO floraai;
```
Set `DATABASE_URL=postgresql+asyncpg://floraai:strongpassword@localhost:5432/floraai` in `.env`.

**Migrations (Alembic):**
```bash
cd backend
alembic upgrade head
```

---

## 🤖 How the AI Pipeline Works

1. User captures/uploads a plant photo (Flutter).
2. Backend validates type & size, verifies it's a real image, resizes to 1024px.
3. **PlantNet API** returns ranked candidates with scores.
4. Low confidence (< 0.35) → app asks for a better image. No invented scores.
5. Chat questions go through **RAG**: knowledge_base → chunks → embeddings → ChromaDB vector search → top-5 context → LLM.
6. The LLM is system-prompted to answer **only** from retrieved context, separate traditional use from clinical evidence, never give dosage advice, and always recommend expert consultation.
7. Answers return with source citations and uncertainty flags.

---

## 🐳 Docker Deployment

```bash
cd docker
cp ../.env.example ../.env   # fill in values
docker compose up -d
```

Runs PostgreSQL (pgvector) + the backend on port 8000.

---

## 🧪 Testing

```bash
# Flutter (unit/widget)
cd flora_ai && flutter test

# Flutter static analysis
flutter analyze

# Backend smoke test (server must be running)
cd backend && python ../tests/backend/smoke_test.py

# Backend pytest suite
cd flora_ai/tests/backend && pytest -v
```

---

## 🌐 Languages

English, Tamil (தமிழ்), and Hindi (हिंदी) with a language selector in both the chat screen and settings. Voice input (speech-to-text) and output (text-to-speech) support all three.

---

## 📜 License

Educational final-year project. Plant data sourced from public references (Kew, Pl@ntNet, WHO monographs) — see citations inside `knowledge_base/`.
