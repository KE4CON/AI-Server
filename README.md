# AI-Server

A self-hosted **local AI + application server** for a home or small-office network.

This repository holds the **setup, maintenance, and usage documentation** (and, where applicable,
the automated setup scripts) for a single mini-PC that runs two things on the local network:

1. **A local AI model server** — [Ollama](https://ollama.com) serving a small language model over
   the LAN, so any computer or tool on the network can use it (free, private, offline). It handles
   the "menial" AI work; heavy reasoning is sent to cloud services (e.g. Claude) by the apps that
   want it.
2. **[OpenTrack](https://github.com/KE4CON/OpenTrack)** — the open-source issue / problem tracker,
   reachable from any computer's web browser on the network.

## Target platform

- **Hardware:** a mini PC (reference build: BOSGAME P2 Plus, Intel i7-12700H).
- **Operating system:** **Ubuntu Server 26.04 LTS** ("Resolute Raccoon").
- **Access:** everything is used over the local network — OpenTrack in a browser, the AI over its
  HTTP endpoint.

## What's in here

Documentation is organized under `docs/` following the project house standard (a clear split
between what a user follows and internal engineering notes). Planned books:

- **Installation Guide** — install Ubuntu, the AI server, and OpenTrack, step by step.
- **Maintenance & Upgrade Guide** — keeping it patched, backed up, and healthy.
- **Network Usage Guide** — reaching and using both services from other computers.

> Status: initial scaffold. Full documentation is being written.
