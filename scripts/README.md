# Setup script

## In a nutshell

There is one script, `setup.sh`, in the top folder of this repository. Copy this whole
folder onto your Ubuntu Server 26.04 mini-PC, then run these two commands:

```bash
chmod +x setup.sh
sudo ./setup.sh
```

It asks a short list of questions (press **Enter** to accept each default), then installs and
starts everything for you: the local Artificial Intelligence (AI) server **Ollama**, and the
**OpenTrack** issue tracker in Docker. When it finishes, it prints the exact web addresses to
visit. For the full walk-through, read
[`../docs/installation-guide/INSTALLATION_GUIDE.md`](../docs/installation-guide/INSTALLATION_GUIDE.md).

> **Why is the script in the top folder, not in `scripts/`?** So the run command is short and easy
> to copy: `sudo ./setup.sh`. This `scripts/` folder just documents it.

## What the script does, step by step

Every step is explained on screen as it runs, and each step is safe to run again (it skips work
that is already done and never deletes your data).

1. **Safety checks.** Confirms you ran it with `sudo`, confirms the machine is Ubuntu, and finds
   this machine's network address.
2. **Asks your choices up front.** Server address, trusted network range, which models to
   download, where OpenTrack stores its data, which web port to use, and whether to turn on
   OpenTrack's optional AI helper.
3. **Updates Ubuntu** (`apt update` and `apt upgrade`) and installs basic tools (`curl`, `git`,
   `ufw`).
4. **Installs Docker** (using Docker's official installer) if it is not already present, and sets
   it to start on boot.
5. **Installs Ollama** (using Ollama's official installer). Optionally exposes it on the network
   (a systemd override that sets `OLLAMA_HOST=0.0.0.0:11434`), then downloads your chosen chat
   model (default `llama3.1`) and an embedding model (default `nomic-embed-text`).
6. **Deploys OpenTrack.** Downloads the OpenTrack source from GitHub, writes a small
   `docker-compose.yml` that builds it using the project's own `Dockerfile`, publishes it on your
   chosen port, stores its database and backups in your chosen folder, and turns on daily backups.
   If you opted in, it also turns on OpenTrack's AI helper pointed at this box's local Ollama.
7. **Configures the firewall** (`ufw`) to allow the app ports **from your local network only** — the
   public internet stays blocked — and keeps SSH open so you are not locked out.
8. **Prints a summary** with the exact URLs to visit from other computers.

## Requirements

- A fresh install of **Ubuntu Server 26.04 LTS**.
- An account that can use `sudo`.
- The machine plugged into your network with internet access (to download software and models).

## Safe to run again

`setup.sh` is written to be *idempotent* — a fancy word meaning "running it a second time does no
harm." It detects software that is already installed, updates the OpenTrack source instead of
re-cloning, and only ever adds firewall rules. It does **not** delete your database or your models.

## Where things end up

| Thing | Default location |
|---|---|
| OpenTrack source + compose file | `/srv/ai-server` (you can change this) |
| OpenTrack data (database + backups) | `/srv/ai-server/data` (you can change this) |
| Ollama models | managed by Ollama under `/usr/share/ollama/.ollama` |
| Ollama LAN override | `/etc/systemd/system/ollama.service.d/override.conf` |

## Troubleshooting

- **"Please run this script with sudo."** You forgot `sudo`. Run `sudo ./setup.sh`.
- **"This script is written for Ubuntu Server."** You are not on Ubuntu. Use the manual steps in
  the Installation Guide instead.
- **The OpenTrack page does not load right away.** The first Docker build takes several minutes,
  and the app needs a moment to start. Wait a minute and refresh. See the Maintenance Guide's
  troubleshooting section if it still does not appear.
