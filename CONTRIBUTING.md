# Contributing to Quello

Contributions are welcome. Please read the guidelines below before opening a pull request so reviews and CI checks stay fast.

## Local Setup

1. Start local backing services (or point `.env` at Atlas / Qdrant Cloud):
   ```bash
   docker compose up -d
   ```
2. Configure environment templates (never commit real `.env` files):
   - Copy `apps/api/.env.example` to `apps/api/.env`
   - Copy `apps/web/.env.example` to `apps/web/.env.local`
3. Start development servers:
   - **Windows (PowerShell):** `.\scripts\dev.ps1`
   - **macOS / Linux:** `./scripts/dev.sh` (or `make dev-api` and `make dev-web` in separate terminals)

For subsystem architecture and workspace data isolation boundaries, see [docs/architecture.md](./docs/architecture.md). For UI tokens and styling rules, see [docs/design-system.md](./docs/design-system.md).

## Commit Convention

Use [Conventional Commits](https://www.conventionalcommits.org/) with a focused scope:

- `feat(chat): ...`
- `fix(auth): ...`
- `refactor(repo): ...`
- `docs: ...`
- `test(mcp): ...`

## Verification Before Opening a Pull Request

All CI gates in [.github/workflows/ci.yml](./.github/workflows/ci.yml) must pass. Run them locally before pushing:

- **Windows (PowerShell):** `.\scripts\check.ps1`
- **macOS / Linux:** `./scripts/check.sh` or `make check`

Individual checks:
- **API (`apps/api`):** `python -m flake8 app/ --select=F,E9` and `python -m pytest -q` (add tests for new endpoints or permission paths).
- **Web (`apps/web`):** `npm run lint` (0 errors/warnings) and `npx tsc --noEmit`.

## Security & Secrets

- Never commit `.env` files, API tokens, or credentials.
- Report security issues privately per [SECURITY.md](./SECURITY.md).
