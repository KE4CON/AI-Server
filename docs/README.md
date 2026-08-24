# AI-Server documentation

This folder holds all documentation for the AI-Server, split into **public** material (what a
person setting up or using the server reads) and an **`internal/`** area (engineering notes a user
does not need). This mirrors the house layout used across the other projects.

Planned layout:

- `installation-guide/` — install Ubuntu 26.04 LTS, Ollama (local AI), and OpenTrack, step by step.
- `maintenance-guide/` — updates, backups, health checks, troubleshooting.
- `network-guide/` — reaching and using both services from other computers on the LAN.
- `docs_generators/` — the shared navy + gold python-docx house style (`style.py`) imported by each
  guide's `build.py`.
- `published/` — the finished, shareable `.docx` / `.pdf` deliverables.
- `internal/` — engineering notes that do not ship to users.

**Markdown is the living source of truth**; styled `.docx` / PDF deliverables are generated from
**per-chapter JSON** (`chapters/*.json` + a `build.py`) — the same pipeline as the OpenTrack guides.

> Status: initial scaffold. Chapters are being written.
