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

## Get started

On a fresh Ubuntu Server 26.04 mini-PC, copy this repository onto it and run one command:

```bash
chmod +x setup.sh
sudo ./setup.sh
```

It asks a few short questions (press Enter to accept each default), then installs and starts the
local AI (Ollama) and OpenTrack, and configures the firewall. See
[`scripts/README.md`](scripts/README.md) for what it does, and the Installation Guide below for the
full walk-through (including installing Ubuntu itself).

## What's in here

Documentation is organized under `docs/` following the project house standard (a clear split
between what a user follows and internal engineering notes). The three core guides are written:

- **[Installation Guide](docs/installation-guide/INSTALLATION_GUIDE.md)** — install Ubuntu, the AI
  server, and OpenTrack, step by step.
- **[Maintenance & Upgrade Guide](docs/maintenance-guide/MAINTENANCE_GUIDE.md)** — keeping it
  patched, backed up, and healthy.
- **[Network Usage Guide](docs/network-guide/NETWORK_GUIDE.md)** — reaching and using both services
  from other computers.

The `setup.sh` script is the one-command installer for the two services (it does **not** install
Ubuntu itself — Part 1 of the Installation Guide covers that).
