# Changelog

All notable changes to Quello are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- Root repository engineering standards: `scripts/` (`dev` and `check` runners for PowerShell and Bash), `.nvmrc`, `.python-version`, `.dockerignore`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `CHANGELOG.md`, `compose.yml`, `Makefile`, and `.github/` templates + Dependabot.
- System topology and subsystem documentation in [docs/architecture.md](./docs/architecture.md).

### Changed
- Reorganized repository into a clean monorepo root with `apps/api` (FastAPI) and `apps/web` (Next.js 16), plus root-level Render Blueprint [render.yaml](./render.yaml).

## [2.0.0]

### Highlights
- **Multi-workspace collaboration:** Shared workspace corpora with `owner`, `editor`, and `viewer` roles, email invitations via Resend, and private per-user chat threads.
- **Grounded streaming Q&A:** SSE streaming chat over Qdrant (`gemini-embedding-2` vectors) and Groq LLMs with source citations and `@`-mention document scoping.
- **Studio editor:** TipTap rich-text workspace authoring with inline AI drafting/refactoring and automatic vector indexing.
- **Read-only connectors:** OAuth integrations for Notion, Google Drive (Picker), and GitHub (`README` and `docs/*.md`), with encrypted token storage.
- **Remote MCP server:** Stateless Streamable HTTP `/mcp` endpoint with OAuth discovery and SHA-256 hashed personal access keys (`dsk_...`) for Claude, ChatGPT, Grok, and Perplexity.
- **Voice sessions & storage:** BYOK Vapi voice integration with encrypted keys and Cloudflare R2 object storage (with local fallback in development).
