# Quello

[![CI](https://github.com/faizjamadar18/Quello/actions/workflows/ci.yml/badge.svg)](https://github.com/faizjamadar18/Quello/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

Quello is a multi-workspace RAG knowledge workspace for teams. Upload documents or connect external sources, organize them into shared team workspaces, and ask questions in natural language with streamed, passage-cited answers.

Live application: [https://quello.dev](https://quello.dev)

---

## Core Capabilities

- **Grounded Streaming Q&A:** Ask questions across an entire workspace or scoped to specific `@`-mentioned sources. Responses stream over SSE with exact source citations.
- **Team Workspaces:** Role-based access control (`owner`, `editor`, `viewer`), email invitations, shared team knowledge corpora, and private per-user chat threads.
- **Studio:** TipTap rich-text workspace editor with inline AI drafting/refactoring and automatic vector indexing.
- **Read-Only Connectors:** User-approved OAuth integrations for Notion, Google Drive, and GitHub (`README` and `docs/*.md`).
- **Remote MCP Server:** Stateless Streamable HTTP endpoint (`/mcp`) supporting OAuth discovery and per-user API keys for Claude, ChatGPT, Grok, and Perplexity.
- **Voice Assistant:** Optional voice sessions powered by Vapi using per-user encrypted BYOK keys.

Uploads support PDF (`.pdf`), Word (`.docx`), plain text (`.txt`), and Markdown (`.md`) up to 20 MB.

---

## Architecture

```mermaid
flowchart LR
  Web["apps/web (Next.js 16)"] -->|"/api/* REST + SSE"| API["apps/api (FastAPI)"]
  MCP["External AI Clients"] -->|"/mcp (Streamable HTTP)"| API
  API --> Mongo["MongoDB Atlas"]
  API --> Qdrant["Qdrant (3072-dim Vectors)"]
  API --> R2["Cloudflare R2"]
  API --> AI["Google Gemini Embeddings & Groq LLMs"]
```

For full subsystem details, tenant isolation boundaries, and ingestion flow, see [docs/architecture.md](./docs/architecture.md).

---

## Repository Structure

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/         # Structured bug & feature issue forms
│   ├── workflows/              # CI pipeline (API lint/test, Web lint/typecheck)
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── dependabot.yml
├── apps/
│   ├── api/                    # FastAPI application, RAG pipeline, MCP server, pytest suite
│   └── web/                    # Next.js 16 App Router application, Studio editor, UI
├── docs/
│   ├── architecture.md         # System topology and subsystem design
│   └── design-system.md        # Canonical UI tokens and component contracts
├── scripts/
│   ├── check.ps1 / check.sh    # Local CI verification runners (Windows / Unix)
│   └── dev.ps1 / dev.sh        # Concurrent API + Web dev runners
├── .dockerignore
├── .editorconfig
├── .gitattributes
├── .gitignore
├── .nvmrc
├── .python-version
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── Makefile                    # Unified local development & verification commands
├── README.md
├── SECURITY.md
├── compose.yml                 # Local MongoDB & Qdrant backing services
└── render.yaml                 # Render deployment blueprint (apps/api)
```

---

## Technology Stack

| Layer | Technology |
|---|---|
| Web Frontend | Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS v4, TipTap |
| Backend API | FastAPI 0.115, Python 3.11+, Uvicorn |
| Primary Database | MongoDB Atlas (Motor async driver) |
| Vector Store | Qdrant (`gemini-embedding-2` 3072-dim embeddings) |
| LLM Inference | Groq-hosted models via LangChain with automatic candidate fallback |
| Object Storage | Cloudflare R2 (automatic local disk fallback in development) |
| Authentication | Google OAuth with signed JWT session tokens |

---

## Local Development

### Prerequisites

- Python 3.11+
- Node.js 20+
- MongoDB & Qdrant (local via Docker Compose or hosted Atlas / Qdrant Cloud)
- API credentials: [Google AI Studio](https://aistudio.google.com/apikey), [Groq](https://console.groq.com/), and Google OAuth client ID

### 1. Start Backing Services (Optional Local Containers)

```bash
docker compose up -d
```

This starts MongoDB on `localhost:27017` and Qdrant on `localhost:6333`.

### 2. Run the API (`apps/api`)

```bash
cd apps/api
python -m venv venv
# Windows: .\venv\Scripts\activate
# macOS / Linux: source venv/bin/activate

pip install -r requirements.txt
cp .env.example .env         # Populate required credentials
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Interactive OpenAPI documentation is available at `http://localhost:8000/docs`.

### 3. Run the Web App (`apps/web`)

```bash
cd apps/web
npm install
cp .env.example .env.local   # Set NEXT_PUBLIC_GOOGLE_CLIENT_ID for Google sign-in
npm run dev
```

Open `http://localhost:3000`. In local development, `apps/web/next.config.ts` proxies `/api/*` requests to `http://localhost:8000/api/*` by default.

### Configuration Reference

Required variables in `apps/api/.env`:

| Variable | Purpose |
|---|---|
| `MONGODB_URL` | MongoDB connection URI |
| `JWT_SECRET` | HMAC secret for signing session tokens and encrypting stored keys |
| `GEMINI_API_KEY` | Google AI Studio key for embeddings |
| `GROQ_API_KEY` | Groq API key for LLM streaming |
| `QDRANT_URL`, `QDRANT_API_KEY` | Qdrant endpoint and credentials |
| `GOOGLE_CLIENT_ID` | Google OAuth client ID |
| `CORS_ORIGINS` | Comma-separated allowed frontend origins |

Optional storage (`R2_*`), connectors (Notion, Google Drive, GitHub), email invites (`RESEND_API_KEY`), and public MCP discovery URLs are documented in [apps/api/.env.example](./apps/api/.env.example) and [apps/web/.env.example](./apps/web/.env.example).

---

## Testing & Quality Gates

Run the full verification suite with `.\scripts\check.ps1` (Windows), `./scripts/check.sh` (macOS/Linux), or `make check`, or run each service individually:

```bash
# API (external services are mocked in tests)
cd apps/api
pip install -r requirements-dev.txt
python -m flake8 app/ --select=F,E9
python -m pytest -q

# Web
cd apps/web
npm run lint
npx tsc --noEmit
```

GitHub Actions executes these gates automatically on pushes and pull requests to `main` ([.github/workflows/ci.yml](./.github/workflows/ci.yml)).

---

## Deployment

- **API (Render):** Uses the root [render.yaml](./render.yaml) blueprint (`rootDir: apps/api`, build command `pip install --prefer-binary -r requirements.txt`, start command `bash start.sh`, health check `/health`).
- **Web (Vercel):** Connect the repository with **Root Directory** set to `apps/web` and configure `NEXT_PUBLIC_API_URL` and `NEXT_PUBLIC_GOOGLE_CLIENT_ID` (plus `NEXT_PUBLIC_GOOGLE_API_KEY` / `NEXT_PUBLIC_GOOGLE_APP_ID` if enabling Google Drive Picker).

---

## Security & MCP Access

- **Authentication & Secrets:** Passwords are never stored. OAuth connector tokens and Vapi keys are encrypted at rest; MCP personal access keys (`dsk_...`) are stored as SHA-256 hashes and shown once at creation.
- **MCP Endpoint:** Remote assistants connect over Streamable HTTP at `/mcp` using either OAuth discovery or a personal key. Both `workspace_search` and `document_fetch` are strictly read-only.

See [SECURITY.md](./SECURITY.md) for vulnerability disclosure instructions, and [CONTRIBUTING.md](./CONTRIBUTING.md) if you'd like to contribute.

---

## License

MIT — see [LICENSE](./LICENSE).
