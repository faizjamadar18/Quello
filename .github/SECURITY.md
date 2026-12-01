# Security Policy

## Reporting a Vulnerability

Please **do not** open a public GitHub issue for suspected security vulnerabilities.

Instead, report vulnerabilities privately through [GitHub Security Advisories](https://github.com/faizjamadar18/Quello/security/advisories/new) with:

- A clear description of the issue and affected component (`apps/api` or `apps/web`)
- Reproduction steps or a minimal proof of concept
- Potential impact assessment

## Security Architecture Summary

- **Authentication:** Sign-in uses Google OAuth (`apps/api/app/routes/auth.py`) with HMAC-signed JWT session tokens (`JWT_SECRET`). No user passwords are stored.
- **Tenant & Workspace Isolation:** Workspace membership (`owner`, `editor`, `viewer`) is enforced server-side (`apps/api/app/middleware/workspace_middleware.py`), with vector queries scoped by `workspace_id`. Chat threads remain private per user.
- **Credential Protection:** OAuth connector tokens and BYOK Vapi voice keys are encrypted at rest; MCP personal access keys (`dsk_...`) are stored as SHA-256 hashes and displayed only once upon creation.
- **Read-Only External Access:** Notion, Google Drive, GitHub connectors and remote MCP tools (`workspace_search`, `document_fetch`) operate strictly read-only.
