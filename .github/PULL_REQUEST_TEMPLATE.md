## Summary

<!-- Briefly describe what this PR changes and why. -->

## Scope

- [ ] `apps/api` (FastAPI backend)
- [ ] `apps/web` (Next.js frontend)
- [ ] `docs` / `.github` / tooling

## Verification

- [ ] API lint (`flake8 app/ --select=F,E9`) and tests (`python -m pytest -q`) pass
- [ ] Web lint (`npm run lint`) and typecheck (`npx tsc --noEmit`) pass
- [ ] No secrets or `.env` files committed
