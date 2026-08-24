# AI-Server documentation

This folder holds all documentation for the AI-Server, split into **public** material (what a
person setting up or using the server reads) and an **`internal/`** area (engineering notes a user
does not need). This mirrors the house layout used across the other projects.

## The three core guides (written)

- **[installation-guide/INSTALLATION_GUIDE.md](installation-guide/INSTALLATION_GUIDE.md)** — install
  Ubuntu Server 26.04 LTS, then Ollama (the local AI), then OpenTrack, step by step, including the
  one-command `setup.sh`.
- **[maintenance-guide/MAINTENANCE_GUIDE.md](maintenance-guide/MAINTENANCE_GUIDE.md)** — updates and
  upgrades (OS, Ollama, models, OpenTrack), backups, health checks, restarting services, disk
  management, and troubleshooting.
- **[network-guide/NETWORK_GUIDE.md](network-guide/NETWORK_GUIDE.md)** — reaching and using **both**
  services from other computers on the LAN: fixed addresses, firewall/ports, using the Ollama API
  from other tools, and trusted-LAN security notes.

The automated setup script lives at the repository root (`setup.sh`); see
[`../scripts/README.md`](../scripts/README.md).

## Planned additions (not yet built)

- `docs_generators/` — the shared navy + gold python-docx house style (`style.py`) imported by each
  guide's `build.py`.
- `published/` — the finished, shareable `.docx` / `.pdf` deliverables.
- `internal/` — engineering notes that do not ship to users.

**Markdown is the living source of truth**; styled `.docx` / PDF deliverables are generated later
from **per-chapter JSON** (`chapters/*.json` + a `build.py`) — the same pipeline as the OpenTrack
guides. That pipeline is not set up yet; the Markdown guides above are complete and authoritative.
