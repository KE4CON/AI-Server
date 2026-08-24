# AI-Server Network Usage Guide

How to reach and use **both** services on your AI-Server — the local Artificial Intelligence (AI)
and the OpenTrack issue tracker — from every other computer, phone, tablet, and tool on your
network.

---

## In a nutshell

1. Give the server a **fixed address** so it never moves (a DHCP reservation in your router is the
   easiest way).
2. From any computer's browser, open **`http://your-server-ip:8080`** for OpenTrack (example:
   `http://192.168.1.50:8080`).
3. Point AI tools at **`http://your-server-ip:11434`** for the local AI (example:
   `http://192.168.1.50:11434`). It speaks the common "OpenAI-compatible" language at
   `http://your-server-ip:11434/v1`.
4. The **firewall** allows these only from your local network — good. **Never** open them to the
   internet; use a Virtual Private Network (VPN) if you need access from outside.

Everywhere you see `192.168.1.50`, that is an **example**. Replace it with your server's **real**
address. To find yours, run `hostname -I` on the server and use the first number shown.

---

## Words you will see (defined once)

| Term | Plain meaning |
|---|---|
| **Local Area Network (LAN)** | Your private network behind your home/office router. |
| **Internet Protocol address (IP address)** | A device's address on the network, e.g. `192.168.1.50`. |
| **Router** | The box from your internet provider that runs your local network and Wi-Fi. |
| **DHCP** | The router feature that hands out IP addresses automatically. |
| **DHCP reservation** | Telling the router to always give one device the same address. |
| **Static IP** | An address set on the device itself so it never changes. |
| **Port** | A numbered "door" a program listens on. OpenTrack `8080`; Ollama `11434`. |
| **Firewall (`ufw`)** | The guard that allows or blocks network traffic on the server. |
| **API (Application Programming Interface)** | A way for one program to talk to another over the network. |
| **VPN (Virtual Private Network)** | A secure tunnel that lets a device act as if it were on your LAN from anywhere. |
| **MAC address** | A device's unique hardware ID, like `a1:b2:c3:d4:e5:f6`. Routers use it for reservations. |

---

# Part 1 — Give the server a fixed address

## Quick version

If the server's address can change, your bookmarks and settings break. Pin it once. The **easiest**
way is a **DHCP reservation** in your router (nothing to change on the server). The **alternative**
is a **static IP** set on the server itself. Do one, not both.

## Why a fixed address matters

Everyone will save the server's address — in browser bookmarks, in AI tools, in the OpenTrack
desktop app. Those all break if the address changes. Routers normally lend out addresses on a
timer, so a plain address **can** change after a power cut or a few weeks. A fixed address removes
that risk for good.

## Step 1.1 — Find the server's current address and its MAC address

On the server, run:

```bash
ip addr
```

In the output, find the block for your wired connection (its name usually starts with `en`, such as
`enp2s0`). Two things you need are there:

- The line starting `inet` shows the current IP, like `inet 192.168.1.50/24`. The address is
  `192.168.1.50`.
- The line starting `link/ether` shows the **MAC address**, like `link/ether a1:b2:c3:d4:e5:f6`.
  Write this down — the router uses it to recognize the machine.

## Step 1.2 — Option A: DHCP reservation (recommended, easiest)

This tells your **router** to always hand the same address to this machine. Nothing changes on the
server.

1. Open your router's admin page in a browser. It is usually your "gateway" address — find it on
   the server by running `ip route | grep default`, which prints a line like
   `default via 192.168.1.1 …`; that `192.168.1.1` is your router. Type it into a browser.
2. Sign in. The username and password are often printed on a sticker on the router, or in its
   manual. (Common defaults are `admin`/`admin`, but yours may differ.)
3. Find the section named **DHCP**, **LAN**, **Address Reservation**, or **Connected Devices** —
   the exact name depends on your router brand.
4. Find your server in the device list (match the **MAC address** you wrote down, or the current
   IP), and choose **Reserve**, **Add reservation**, or **Assign static** for it. Pick the address
   you want it to keep — using its current one (e.g. `192.168.1.50`) is simplest.
5. **Save** the setting. Reboot the server (`sudo reboot`) or the router if the router says the
   change applies on the next lease.

That address is now permanently this machine's.

> **VERIFY:** Router menus vary a lot by brand (TP-Link, Netgear, ASUS, your ISP's box, etc.). The
> exact menu names above are typical but not guaranteed — look for the words "DHCP," "reservation,"
> or "static lease."

## Step 1.3 — Option B: static IP on the server (alternative)

If you would rather set the address on the machine, Ubuntu Server uses a tool called **Netplan**.

1. Look at the current network config file name:
   ```bash
   ls /etc/netplan/
   ```
   You will see one file, often named something like `50-cloud-init.yaml` or
   `00-installer-config.yaml`.
2. Open it with a text editor (use the real file name you saw):
   ```bash
   sudo nano /etc/netplan/50-cloud-init.yaml
   ```
3. Set a fixed address. A working example looks like this (indentation matters — use **spaces**,
   not tabs, exactly as shown). Replace the interface name `enp2s0` with **your** interface from
   `ip addr`, and choose an address **outside** your router's automatic range so nothing else gets
   it:
   ```yaml
   network:
     version: 2
     ethernets:
       enp2s0:
         dhcp4: false
         addresses:
           - 192.168.1.50/24
         routes:
           - to: default
             via: 192.168.1.1
         nameservers:
           addresses:
             - 192.168.1.1
             - 1.1.1.1
   ```
   Here `192.168.1.50/24` is the fixed address you want, `192.168.1.1` is your router, and `1.1.1.1`
   is a public name server (for looking up internet names). Use your real values.
4. Save (**Ctrl+O**, **Enter**) and exit (**Ctrl+X**).
5. Apply it:
   ```bash
   sudo netplan apply
   ```
   If you are connected over SSH, your session may briefly drop; reconnect using the new address.

> **VERIFY:** Netplan file names and whether your install uses `cloud-init` can differ. Confirm the
> real file name with `ls /etc/netplan/` first, and keep a monitor/keyboard handy the first time in
> case a typo drops the network (a reboot reverts an un-applied change).

---

# Part 2 — Reaching OpenTrack from other computers

## Quick version

Open any browser on the network and go to `http://192.168.1.50:8080` (your real address). Bookmark
it. That is all.

## Step 2.1 — Open it

1. On any computer, phone, or tablet on the **same network**, open a web browser.
2. In the address bar type `http://` then your server's address, then `:8080`. Example:
   **`http://192.168.1.50:8080`**. Press Enter.
3. The OpenTrack sign-in page appears. Each person registers their own account; the **first**
   account ever created is the administrator.

## Step 2.2 — Make it easy to find

- **Bookmark** the address in each person's browser so nobody has to remember it.
- **Optional — a friendly name instead of numbers.** You can reach the server by its host name
  (the name you gave it during install, e.g. `ai-server`) if your network supports it. Try
  `http://ai-server.local:8080` — many home networks resolve `.local` names automatically. If it
  does not work, just use the IP address; it always works.

> **VERIFY:** `hostname.local` relies on multicast DNS (mDNS/Avahi). It works out of the box on many
> networks and on Apple devices, but not all. The numeric IP is the reliable fallback.

## Step 2.3 — Tablets and phones

The web app works in any modern mobile browser at the same address. For a tablet used as a
walk-around device, add the page to the home screen so it opens like an app: in the browser menu
choose **Add to Home Screen** (the wording varies by browser). OpenTrack's own
`TABLET_AND_NETWORK_ACCESS` guide covers tablet use in more depth.

## Step 2.4 — The OpenTrack desktop app (if you use it)

OpenTrack has an optional desktop app. Point it at this server by opening its **Settings** and
entering the server's address, for example `http://192.168.1.50:8080` (use your real address). You
can change this any time in the app's Settings; it takes effect on your next action.

---

# Part 3 — Using the local AI (Ollama) from other computers and tools

## Quick version

The local AI listens at `http://192.168.1.50:11434` (your real address). It understands the common
"OpenAI-compatible" language at `http://192.168.1.50:11434/v1`, so most AI tools can use it — you
just tell them that address, pick your model (e.g. `llama3.1`), and leave the API key blank or set
it to anything (it is ignored locally).

## Step 3.1 — Confirm it is reachable

From another computer on the network, open a terminal and run (use your real address):

```bash
curl http://192.168.1.50:11434/api/tags
```

You should get back a short block of text listing your installed models. If you get "connection
refused" or a timeout, jump to Troubleshooting — it is almost always the LAN-exposure setting or
the firewall.

## Step 3.2 — Two "languages" the AI speaks

Ollama offers two different addresses ("interfaces"). You will use whichever your tool expects:

| Interface | Address (example) | Use it for |
|---|---|---|
| **Ollama's native API** | `http://192.168.1.50:11434/api/…` | Ollama-aware tools; simple `curl` tests. |
| **OpenAI-compatible API** | `http://192.168.1.50:11434/v1` | The many tools that "speak OpenAI," including OpenTrack. |

Most third-party tools ask for an "OpenAI base URL" — give them the `/v1` one.

## Step 3.3 — A quick test you can run anywhere

Ask the model a question straight from another computer using the native API (replace the address
and, if you like, the model):

```bash
curl http://192.168.1.50:11434/api/generate -d '{
  "model": "llama3.1",
  "prompt": "Give me one short tip for keeping a home server healthy.",
  "stream": false
}'
```

You will get a JSON reply with the model's answer in the `response` field. This proves other
machines can use the AI.

## Step 3.4 — Point a tool that "speaks OpenAI" at it

Many apps let you use a custom OpenAI-compatible server. Wherever the tool asks, enter:

- **Base URL / API endpoint:** `http://192.168.1.50:11434/v1`
- **Model:** the name you pulled, e.g. `llama3.1`
- **API key:** local Ollama does **not** need one. If the field is required, type any placeholder
  like `ollama` — it is ignored.

That is exactly how OpenTrack is configured to use this box's AI (see Part 4).

## Step 3.5 — Downloading and managing models over the network

Model management is done **on the server** (models live there). To add a model everyone can then
use, run on the server:

```bash
ollama pull mistral
```

Replace `mistral` with any model name from Ollama's library. Once pulled, every tool on the network
can select it by name. List what is available with `ollama list`; remove one with
`ollama rm <model>`.

> **Model size vs. memory reminder.** Bigger models are smarter but need more memory (RAM). On a
> 32 GB box a 7–8B model is comfortable; 13–14B is possible; with 64 GB you can go larger. If a
> model fails to load or is painfully slow, it is likely too big for the available memory — pick a
> smaller one.

---

# Part 4 — How OpenTrack talks to the local AI (on this box)

This ties Parts 2 and 3 together. OpenTrack can use the local Ollama for its optional AI helper.
Because OpenTrack runs inside a Docker container, there is one important networking detail.

## The key detail: use the server's real IP, not `localhost`

Inside a container, `localhost` means **the container itself**, not the mini-PC. So OpenTrack must
reach Ollama by the machine's **real LAN address**. The working settings (already applied by the
setup script if you enabled the AI helper) are:

```
OpenTrack__Ai__Enabled=true
OpenTrack__Ai__Provider=openai
OpenTrack__Ai__BaseUrl=http://192.168.1.50:11434/v1
OpenTrack__Ai__Model=llama3.1
```

Replace `192.168.1.50` with your server's real address. For this to work:

1. **Ollama must be exposed on the LAN** (listening on `0.0.0.0:11434`, not just on itself). The
   setup script does this via a systemd override; see Part 5 to check or set it.
2. **The firewall must allow port `11434` from the LAN** (Part 6). The setup script adds this rule
   when you enable the AI helper.

## Local vs. cloud, and who pays

- The **local Ollama** model is **free** and private — nothing leaves your network.
- OpenTrack can instead (or additionally, for other purposes) use a **cloud** AI such as Anthropic's
  Claude or OpenAI. Cloud calls are billed to a **separate API account** at that provider. An
  **Anthropic API key** bills your **Anthropic Console (API) account**, which is **not** the same as
  a Claude Pro or Max subscription — a Max plan powers Claude Code and claude.ai, not these API
  calls.
- OpenTrack supports **two AI tiers**: the base provider (`OpenTrack:Ai`) runs the menial helpers,
  and an **optional** second provider under `OpenTrack:Ai:Smart` runs the reasoning-heavy **Suggest
  a fix** feature. On this box the natural setup is the **free local Ollama as the base tier**, with
  **cloud Claude as an optional Smart tier** for the strongest fix suggestions (see the Installation
  Guide for the exact `OpenTrack__Ai__Smart__...` settings). Leave the Smart tier out and the local
  model handles everything. Other tools on your network can also call any cloud AI directly for
  their own needs.

---

# Part 5 — Checking and changing Ollama's LAN exposure

## See whether it is exposed

Check the override file the setup script writes:

```bash
cat /etc/systemd/system/ollama.service.d/override.conf
```

If it contains `Environment="OLLAMA_HOST=0.0.0.0:11434"`, Ollama is listening on the whole network.
If the file is missing or empty, Ollama is only answering itself.

## Turn LAN exposure on by hand

```bash
sudo mkdir -p /etc/systemd/system/ollama.service.d
sudo tee /etc/systemd/system/ollama.service.d/override.conf >/dev/null <<'EOF'
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
EOF
sudo systemctl daemon-reload
sudo systemctl restart ollama
```

Line by line: this creates the override folder, writes the setting that tells Ollama to listen on
all network addresses, reloads the service definitions, and restarts Ollama so the change takes
effect.

## Turn it back off (make Ollama private again)

Delete the override and restart:

```bash
sudo rm /etc/systemd/system/ollama.service.d/override.conf
sudo systemctl daemon-reload
sudo systemctl restart ollama
```

Now Ollama only answers the server itself. (If OpenTrack's AI helper was pointed at it, that helper
will stop working until you expose it again.)

---

# Part 6 — Firewall and ports

## What is open, and why

The setup script uses Ubuntu's simple firewall, **`ufw`**, to allow only what is needed, and only
**from your local network**:

| Port | Service | Allowed from |
|---|---|---|
| `22` | SSH (typing commands remotely) | your LAN (or as configured) |
| `8080` | OpenTrack web app | your LAN only |
| `11434` | Ollama local AI (if exposed) | your LAN only |

Everything else is blocked. The public internet cannot reach these even if your router were
misconfigured, because the rules name your LAN range specifically.

## See the current rules

```bash
sudo ufw status verbose
```

This lists each allowed port and where it is allowed from.

## Add or change a rule

To allow a port from your LAN (replace the range and port with your real ones):

```bash
sudo ufw allow from 192.168.1.0/24 to any port 8080 proto tcp
```

To **remove** a rule you no longer want, list rules with numbers and delete by number:

```bash
sudo ufw status numbered
sudo ufw delete 3
```

(That deletes rule number 3 — check the list first so you remove the right one.)

## If you change OpenTrack's port

If you run OpenTrack on a different port than `8080`, open that port for the LAN and remove the old
rule. For example, to move to `9000`: allow `9000` (`sudo ufw allow from 192.168.1.0/24 to any port
9000 proto tcp`), update the compose file's port mapping to `"9000:8080"`, restart OpenTrack, then
delete the old `8080` rule.

---

# Part 7 — Security notes for a trusted LAN

This server is built for a **trusted local network** and runs plain, unencrypted **HTTP**. That is a
reasonable trade-off at home or in a small office **as long as you keep it off the open internet**.
Keep these rules:

- **Do not port-forward `8080` or `11434` on your router to the internet.** Ollama has **no
  password at all**, and OpenTrack over plain HTTP sends passwords unencrypted. Exposing either to
  the world is dangerous.
- **To reach the services from outside your home,** use a **VPN** into your network (for example
  WireGuard or your router's built-in VPN). Once connected to the VPN, your remote device behaves
  as if it were on the LAN and uses the same addresses. This keeps everything private.
- **Keep the firewall narrow** — allow the app ports only from your LAN range, never from
  "Anywhere" (except SSH if you truly need remote command-line access).
- **If the server must ever face the internet directly,** turn on encryption in OpenTrack by setting
  `OpenTrack__RequireHttps=true` and placing it behind a **reverse proxy** (such as Caddy, Nginx, or
  Traefik) that supplies the HTTPS certificate and encrypts the connection. This is an advanced
  setup; OpenTrack's own deployment notes cover it.
- **Wi-Fi hygiene.** Anyone on your Wi-Fi is "on the LAN" and can reach these services. Use a strong
  Wi-Fi password, and consider a separate guest network for visitors so they are not on the same LAN
  as the server.

---

# Troubleshooting (symptom → fix)

**I can open OpenTrack on the server itself, but not from other computers.**
Two usual causes. (1) Wrong address: on the server run `hostname -I` and use the **first** number.
(2) Firewall: `sudo ufw status` should list your port (e.g. `8080`) allowed from your LAN range. If
missing, add it (Part 6). Also confirm the other computer is on the **same** network, not a guest
Wi-Fi.

**`curl` to Ollama gives "connection refused" from another computer.**
Ollama is probably not exposed on the LAN. Check the override (Part 5); it must contain
`OLLAMA_HOST=0.0.0.0:11434`. After setting it, `sudo systemctl restart ollama`. Then confirm the
firewall allows `11434` from your LAN (Part 6).

**It works by IP address but not by name (`ai-server.local`).**
Name resolution (mDNS) is not available on every network. Just use the numeric IP address — it
always works. A fixed IP (Part 1) makes that painless.

**The address changed and my bookmarks broke.**
The server got a new address from the router. Set a **fixed address** (Part 1) so it never happens
again, then update your bookmarks to the new one.

**A tool asks for an API key for the local AI.**
Local Ollama ignores keys. Leave it blank if allowed, or type any placeholder like `ollama`.

**OpenTrack's AI helper fails even though `curl` to Ollama works from my laptop.**
Remember OpenTrack is in a container: its `BaseUrl` must use the server's **real IP** (not
`localhost`) ending in `/v1`, Ollama must be LAN-exposed, and the firewall must allow `11434` from
the LAN. Fix whichever is off, then restart OpenTrack: `cd /srv/ai-server && sudo docker compose up
-d`.

**I connected to my VPN but still can't reach the services.**
Confirm the VPN gives your device an address on the **same** LAN range as the server (or a range the
firewall trusts). If the VPN puts you on a different range, add a firewall rule allowing that range
to the app ports, or configure the VPN to route you onto the LAN.

---

# Quick reference card

| I want to… | Address / command (use your real IP) |
|---|---|
| Open OpenTrack | `http://192.168.1.50:8080` |
| Use the AI (OpenAI-compatible) | `http://192.168.1.50:11434/v1` |
| Use the AI (Ollama native) | `http://192.168.1.50:11434` |
| Test the AI is reachable | `curl http://192.168.1.50:11434/api/tags` |
| Find the server's address | run `hostname -I` on the server |
| See firewall rules | `sudo ufw status verbose` |
| Check Ollama LAN exposure | `cat /etc/systemd/system/ollama.service.d/override.conf` |
| Add a model (on the server) | `ollama pull <model-name>` |
