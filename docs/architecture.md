# Architecture

Quello is a multi-workspace RAG knowledge platform split into two deployable applications inside a single monorepo: a Next.js App Router frontend (`apps/web`) and a FastAPI backend (`apps/api`).

## System Topology

```mermaid
flowchart LR
  User["Browser / Client"] --> Web["apps/web (Next.js 16 + React 19)"]
  Web -->|"/api/* proxy / HTTPS REST + SSE"| API["apps/api (FastAPI)"]

  Ext["External Assistants (Claude, ChatGPT, Grok, Perplexity)"] -->|"/mcp (Streamable HTTP JSON-RPC)"| API

  API --> Mongo["MongoDB Atlas (Users, Workspaces, Metadata, Threads)"]
  API --> Qdrant["Qdrant Cloud (3072-dim Vector Index)"]
  API --> R2["Cloudflare R2 (Binary Source Storage)"]
  API --> Gemini["Google Gemini Embeddings"]
  API --> Groq["Groq LLM Inference (Streaming + Fallback)"]
  API --> Connectors["Read-Only OAuth Connectors (Notion, Google Drive, GitHub)"]
```

## Monorepo Layout

| Path | Role | Deployment Target |
|---|---|---|
| `apps/web` | Next.js 16 web application, TipTap Studio editor, workspace UI | Vercel (Root Directory: `apps/web`) |
| `apps/api` | FastAPI API, RAG pipeline, connector sync, remote MCP server | Render (Root Directory: `apps/api`) |
| `docs` | System architecture and canonical UI design tokens | — |
| `.github` | CI workflows, Dependabot config, issue/PR templates, security policy | GitHub |

## Core Subsystems

### 1. Authentication & Workspace Isolation

- **Identity:** Sign-in is delegated to Google OAuth (`apps/api/app/routes/auth.py`). The API verifies Google ID tokens and issues signed HMAC JWT session tokens (`apps/api/app/services/auth_service.py`).
- **Authorization:** Every protected endpoint validates bearer tokens via `get_current_user` (`apps/api/app/middleware/auth_middleware.py`) and resolves workspace access (`owner`, `editor`, `viewer`) through `apps/api/app/middleware/workspace_middleware.py` and `apps/api/app/services/workspace_access.py`.
- **Tenant Data Boundary:** Uploaded sources, Studio documents, and synced connector items belong to a shared workspace corpus, while Q&A chat threads and voice logs remain isolated per user (`user_id` + `workspace_id`).

### 2. Document Ingestion & Grounded RAG

- **Upload & Storage (`apps/api/app/routes/sources.py`, `apps/api/app/services/storage.py`):** Supports `.pdf`, `.docx`, `.txt`, and `.md` uploads up to 20 MB. Binary files persist to Cloudflare R2 via S3-compatible `boto3` calls, falling back to local disk (`apps/api/uploads/`) when R2 credentials are omitted.
- **Chunking & Embeddings (`apps/api/app/services/rag_service.py`, `apps/api/app/services/embedding_service.py`):** Text is extracted, split via `RecursiveCharacterTextSplitter`, embedded in batches using Google `gemini-embedding-2` (3072 dimensions), and upserted into Qdrant (`apps/api/app/services/vector_store.py`) with keyword payload indexes on `workspace_id`, `user_id`, and `source_id`.
- **Streamed Generation (`apps/api/app/routes/chat.py`, `apps/api/app/services/llm_service.py`):** Queries retrieve workspace-scoped passages (or single-document scope via `@` mentions) and stream grounded answers with source citations via Groq models with automatic candidate fallback.

### 3. Studio, Connectors & Voice

- **Studio (`apps/api/app/routes/documents.py`, `apps/web/src/components/studio/`):** Rich-text authoring built on TipTap with vector indexing on save and inline AI drafting/refactoring endpoints.
- **Read-Only Connectors (`apps/api/app/routes/connectors.py`):** OAuth integrations for Notion, Google Drive, and GitHub (`README` and `docs/*.md` sync). Connector tokens are encrypted at rest (`connector_token_service.py`) and never exposed to the browser.
- **Voice (`apps/api/app/routes/voice.py`):** Optional Vapi integration using per-user encrypted public keys (`vapi_key_service.py`) and concise workspace retrieval responses.

### 4. Remote MCP Server

- Exposed at `/mcp` and `/api/mcp` (`apps/api/app/routes/mcp.py`) over stateless JSON-RPC (Streamable HTTP).
- Supports per-user OAuth discovery (`/.well-known/oauth-protected-resource/mcp` and `mcp_oauth.py`) as well as SHA-256 hashed personal access keys (`dsk_...`, `mcp_keys.py`).
- Exposes read-only tools (`workspace_search`, `document_fetch`) backed by the same workspace-scoped retrieval layer used in the web application.

### 5. Cold-Start & Health Probes

- `apps/api/app/main.py` initializes MongoDB connections in a background lifespan task so `/health` and `/api/health` respond immediately while reporting `db_ready` status for container and Render liveness checks.
