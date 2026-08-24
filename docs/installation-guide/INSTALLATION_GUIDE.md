# AI-Server Installation Guide

Install a home or small-office **AI-Server**: one small computer that runs a private local
Artificial Intelligence (AI) *and* the OpenTrack issue tracker, both usable from any computer on
your network.

---

## In a nutshell (the whole install in six sentences)

1. Put **Ubuntu Server 26.04 LTS** on your mini-PC using a USB stick you make with a free tool
   called Rufus (Windows) or balenaEtcher (Mac).
2. Give the machine a fixed network address so it never moves (either in your router, or on the
   machine itself).
3. Copy this project's files onto the machine, then run **one** command: `sudo ./setup.sh`.
4. Answer a few short questions — pressing **Enter** accepts the sensible default each time.
5. The script installs the local AI (**Ollama**) and the issue tracker (**OpenTrack**) and turns
   on the firewall for you.
6. When it finishes, open a web browser on any computer and go to the address it prints — for
   example `http://192.168.1.50:8080` — and the first account you create becomes the boss
   (the administrator).

If you only read this box, you can still succeed. The rest of the guide simply spells out every
click for the parts people get stuck on.

---

## Words you will see (defined once, in plain language)

Read these once and the rest of the guide is easy.

| Term | Plain meaning |
|---|---|
| **Local Area Network (LAN)** | Your private home or office network — the computers behind your router. |
| **Internet Protocol address (IP address)** | A computer's address on the network, like `192.168.1.50`. |
| **Ubuntu Server** | A free version of the Linux operating system with no desktop — you type commands. |
| **Terminal** | The black text window where you type commands. |
| **Command** | A line of text you type and run by pressing Enter. |
| **Package** | A piece of software you install, like an app. |
| **Docker** | A tool that runs a program inside a sealed "box" (a *container*) so it just works. |
| **Container** | The sealed box Docker runs a program in. OpenTrack runs in one. |
| **Ollama** | The free program that runs the local AI model on this machine. |
| **Model** | The actual "AI brain" file that Ollama loads to answer questions. |
| **OpenTrack** | The open-source issue / problem tracker web app you are installing. |
| **Port** | A numbered "door" a program listens on. OpenTrack uses `8080`; Ollama uses `11434`. |
| **Firewall** | A guard that decides which network traffic is allowed in. Ubuntu's is called `ufw`. |
| **SSH (Secure Shell)** | A way to type commands on the server from another computer over the network. |
| **`sudo`** | A word you put in front of a command to run it as the administrator. |

Whenever this guide shows an address like `192.168.1.50`, that is only an **example**. You must
replace it with **your own** server's real address. This guide tells you how to find yours.

---

## What you are building

One small, quiet computer that is always on and does two jobs for everyone on your network:

- **A private local AI.** The program **Ollama** loads a small AI model and answers requests over
  the network. It is free, it works offline, and your text never leaves your building. It is great
  for "menial" AI work — short summaries, quick suggestions, tidy-ups.
- **The OpenTrack issue tracker.** A web app for tracking bugs, tasks, and trouble tickets. Anyone
  on the network opens it in a normal web browser — no app to install on their computer.

### Reference hardware

You do not need this exact machine, but this is what the guide is written and tested against:

| Part | Reference build |
|---|---|
| Computer | **BOSGAME P2 Plus** mini-PC |
| Processor | Intel Core **i7-12700H** |
| Memory (RAM) | **32 GB** (can be expanded to 64 GB) |
| Storage | **2 × NVMe** solid-state drives |
| Operating system | **Ubuntu Server 26.04 LTS** ("Resolute Raccoon") |

Any similar mini-PC with **16 GB or more** of memory works well. More memory lets you run larger,
smarter AI models. With **64 GB** you can run notably bigger models.

> **A note on memory and models.** A "7–8B" model (about 7 to 8 billion parameters — a rough
> measure of size) needs roughly 5–6 GB of memory and is the sweet spot for this kind of light,
> occasional AI work. That is why the default model below is `llama3.1`, an 8B-class model.

---

## Before you start — a short checklist

Gather these so you are not hunting for them mid-install:

- [ ] The mini-PC, its power cable, and (for the install only) a **monitor, keyboard, and mouse**.
- [ ] A **USB flash drive** of 4 GB or larger that you can erase.
- [ ] A second, normal computer (Windows or Mac) to make the USB stick and, later, to use the
      services in a browser.
- [ ] Your **network cable** (wired is strongly recommended for a server) or your Wi-Fi name and
      password.
- [ ] Access to your **router's admin page** (for the fixed address step) — usually its own web
      page like `http://192.168.1.1`, with a username and password often printed on the router.

---

# Part 1 — Install Ubuntu Server 26.04 LTS

## Quick version

Download the Ubuntu Server image, write it to a USB stick, boot the mini-PC from that stick,
answer the installer's questions (accept most defaults, but **do install OpenSSH** when it asks),
let it finish, remove the USB stick, and reboot. You now have a server you can type commands on.

## Step 1.1 — Download Ubuntu Server 26.04 LTS

1. On your normal computer, open a web browser and go to **<https://ubuntu.com/download/server>**.
2. Find **Ubuntu Server 26.04 LTS** and click the button to download it. You will get a single
   file whose name ends in **`.iso`** (an "ISO" is a complete disk image in one file). It is
   roughly 2–3 gigabytes, so it may take a few minutes.

> **VERIFY:** Confirm that "Ubuntu Server 26.04 LTS" is the exact name shown on the download page
> and that its codename is "Resolute Raccoon." If the page shows a slightly different point release
> (for example `26.04.1`), that is fine — download the newest 26.04 LTS shown.

## Step 1.2 — Write the ISO to a USB stick

You need a free tool to copy the ISO onto the USB stick in a bootable way. **Plug in your USB
stick first** (its contents will be **erased**).

**On Windows — use Rufus:**

1. Go to **<https://rufus.ie>** and download **Rufus**. It is a single small program; you do not
   have to install it — just run the downloaded file.
2. In Rufus, under **Device**, choose your USB stick from the drop-down. **Double-check** you
   picked the USB stick and not another drive.
3. Next to **Boot selection**, click **SELECT** and choose the Ubuntu `.iso` file you downloaded.
4. Leave the other settings at their defaults. Click **START**.
5. If it asks about "ISO Image mode" vs "DD Image mode," choose the recommended default and click
   **OK**. If it warns that the drive will be erased, click **OK** to continue.
6. Wait for the green **READY** bar. Then close Rufus and safely eject the USB stick.

**On macOS — use balenaEtcher:**

1. Go to **<https://etcher.balena.io>** and download **balenaEtcher**. Open it.
2. Click **Flash from file** and choose the Ubuntu `.iso`.
3. Click **Select target** and choose your USB stick.
4. Click **Flash!**. Enter your Mac password if asked. Wait until it says the flash is complete.

## Step 1.3 — Boot the mini-PC from the USB stick

1. With the mini-PC **turned off**, plug in the monitor, keyboard, mouse, network cable, and the
   USB stick you just made.
2. Turn the mini-PC on and immediately tap the key that opens the **boot menu**. On most mini-PCs
   this is **F7**, **F11**, **F12**, or **Esc**. If you are not sure, watch the very first screen —
   it usually says something like "Press F7 for Boot Menu" for a second or two. (On the BOSGAME P2
   Plus, tapping **F7** repeatedly right after powering on typically opens the boot menu.)
3. In the boot menu, use the arrow keys to select your **USB drive** (it often has "USB" or the
   stick's brand in its name) and press **Enter**.
4. You will see a menu with **"Try or Install Ubuntu Server"** highlighted. Press **Enter**.

> **If it just boots back into a blank machine or the old system:** the mini-PC may be set to boot
> from its internal drive first. Enter the setup screen instead (usually **Del** or **F2** at
> power-on), find **Boot Order**, move **USB** to the top, save, and try again. This screen is
> called the **BIOS** or **UEFI** — it is normal and safe to change the boot order here.

## Step 1.4 — Answer the installer's questions

The installer is a blue-and-white text screen. Move with the **arrow keys**, select with **Enter**,
and go back with **Esc** when needed. Here is what to choose:

1. **Language:** choose **English** (or your preference) and press Enter.
2. **Keyboard:** accept the detected layout unless it is wrong. Select **Done**.
3. **Type of install:** choose the plain **Ubuntu Server** (not "minimized"). Select **Done**.
4. **Network:** if you used a network cable, it usually gets an address automatically — you will
   see a line like `192.168.1.50` appear. **Write that address down**; you will use it. Select
   **Done**. (Wi-Fi is possible here too, but wired is far better for an always-on server.)
5. **Proxy:** leave it blank. Select **Done**.
6. **Mirror:** accept the default. Select **Done**.
7. **Storage:** choose **Use an entire disk**, pick your main NVMe drive, and select **Done**. On
   the summary screen select **Done** again, then **Continue** to confirm it will erase that disk.
   (This erases only the mini-PC's internal drive, which is what you want for a fresh server.)
8. **Profile setup:** fill in:
   - **Your name** — anything, e.g. `Admin`.
   - **Your server's name** — a short name like `ai-server`. This is the machine's name on the
     network.
   - **Pick a username** — the account you will log in with, e.g. `admin`. **Remember it.**
   - **Choose a password** — a strong one you will remember. **Write it down somewhere safe.**
9. **Upgrade to Ubuntu Pro:** choose **Skip for now**. Select **Continue**.
10. **SSH setup:** **this one matters.** Move to **Install OpenSSH server** and press the
    **Spacebar** so an **[X]** appears. This lets you type commands on the server from your normal
    computer later, so you can unplug the monitor and keyboard. Select **Done**.
11. **Featured server snaps:** do **not** select any. Just select **Done**.

The installer now copies files and installs the system. This takes several minutes. When you see
**"Installation complete!"** and a **Reboot Now** option, select **Reboot Now** and press Enter.

## Step 1.5 — First login

1. When prompted, **remove the USB stick** and press **Enter** so the machine boots from its own
   drive.
2. After it starts, you will see a `login:` prompt. Type the **username** you chose and press
   Enter, then type your **password** (the screen shows nothing as you type — that is normal) and
   press Enter.
3. You are in when you see a prompt ending in `$`. Congratulations — Ubuntu Server is installed.

> **Tip — finish here from your comfy chair.** Because you installed OpenSSH, you can now do
> everything else from your normal computer. On Windows open **PowerShell** or **Windows
> Terminal**; on Mac open **Terminal**. Type `ssh admin@192.168.1.50` (replace `admin` with your
> username and `192.168.1.50` with your server's real address), press Enter, answer **yes** the
> first time, and enter your password. You are now typing on the server remotely.

---

# Part 2 — Give the server a fixed address (highly recommended)

## Quick version

By default your router hands the server an address that can change over time. If it changes, your
bookmarks stop working. Fix the address so it never moves. The easiest way is a **DHCP
reservation** in your router. Full instructions — including the alternative of setting a static
address on the machine itself — are in the **Network Guide**
([`../network-guide/NETWORK_GUIDE.md`](../network-guide/NETWORK_GUIDE.md)). Do that now, or right
after the install; either is fine.

## Why this matters

You will bookmark the server's address (for example `http://192.168.1.50:8080`) on several
computers. If the address changes next month, every bookmark breaks. Pinning the address once
saves that headache forever. See the Network Guide for the click-by-click steps for both methods.

---

# Part 3 — Run the one-command setup

## Quick version

Copy this project onto the server, make the script runnable, and run it with `sudo`. Answer the
short questions. Done.

## Step 3.1 — Get this project onto the server

The easiest way is to download it with `git` (a tool for fetching code). At the server's prompt,
type these commands one at a time, pressing Enter after each:

```bash
sudo apt update
sudo apt install -y git
git clone https://github.com/KE4CON/AI-Server.git
cd AI-Server
```

Line by line:

- `sudo apt update` — refreshes the list of available software.
- `sudo apt install -y git` — installs `git`. The `-y` answers "yes" for you.
- `git clone …` — downloads this project into a new folder named `AI-Server`.
- `cd AI-Server` — moves into that folder (`cd` means "change directory").

> **VERIFY:** Confirm the AI-Server repository address is `https://github.com/KE4CON/AI-Server.git`
> (or substitute the real address if the repository is named or hosted differently).

## Step 3.2 — Run the setup script

Type these two commands:

```bash
chmod +x setup.sh
sudo ./setup.sh
```

- `chmod +x setup.sh` — marks the script as runnable.
- `sudo ./setup.sh` — runs it as administrator.

## Step 3.3 — Answer the questions

The script asks each question with a default in **[square brackets]**. **Press Enter to accept the
default**, or type your own answer and press Enter. Here is every question and what to do:

| Question | What it means | Suggested answer |
|---|---|---|
| Server's network address (IP) | The address other computers use to reach this box. | Accept the detected default (e.g. `192.168.1.50`) if it is correct. |
| Your local network range | The addresses the firewall will trust. | Accept the default (e.g. `192.168.1.0/24`) unless your network differs. |
| Install the local AI (Ollama)? | Whether to set up the local AI. | **Yes** (Enter). |
| Expose Ollama on the LAN? | Let other computers use the AI. | **Yes** if other machines or OpenTrack's AI will use it. |
| Which chat model to download | The AI "brain" for chatting/triage. | `llama3.1` (Enter) for this hardware. |
| Which embedding model to download | A helper model for search features. | `nomic-embed-text` (Enter). |
| Install OpenTrack? | Whether to set up the issue tracker. | **Yes** (Enter). |
| Folder to hold OpenTrack's files | Where the source + settings live. | `/srv/ai-server` (Enter), or your choice. |
| Folder to hold OpenTrack's DATA | Where the database + backups live. **Put this on your big drive.** | e.g. `/srv/ai-server/data`, or a path on your second NVMe such as `/mnt/data/opentrack`. |
| Web port for OpenTrack | The "door number" you visit in a browser. | `8080` (Enter). |
| Turn on OpenTrack's AI helper? | Use the local AI inside OpenTrack. | Your choice — **No** is fine; you can turn it on later. |
| Which local model should OpenTrack use | The model for OpenTrack's AI helper. | `llama3.1` (Enter). |

After the questions, the script shows a **summary** of everything it will do and asks
**"Proceed?"**. Read it, then press **Enter** for yes. It then does all the work, explaining each
step. The **first OpenTrack build can take several minutes** — this is normal; let it run.

## Step 3.4 — Read the final summary

When it finishes, it prints the exact addresses to visit, for example:

```
OpenTrack (issue tracker):
    From other computers:   http://192.168.1.50:8080
Ollama (local AI):
    Network address:        http://192.168.1.50:11434
```

Your addresses will use **your** server's real IP, not `192.168.1.50`.

---

# Part 4 — First run of OpenTrack

## Quick version

Open a browser on any computer, go to `http://your-server-ip:8080` (for example
`http://192.168.1.50:8080`), and **register**. The very first account becomes the administrator.

## Step 4.1 — Open OpenTrack

1. On any computer on your network, open a web browser (Chrome, Firefox, Edge, or Safari).
2. In the address bar type your server's address and the port, then press Enter. Example:
   **`http://192.168.1.50:8080`** — but replace `192.168.1.50` with your server's real address.
3. You will see the OpenTrack sign-in page.

## Step 4.2 — Create the administrator account

1. Click **Register** (or **Create account**).
2. Enter an email address, a username, and a strong password.
3. Submit. Because this is the **first** account, OpenTrack automatically makes it the
   **administrator** — the account that can manage projects, users, and settings.

> **Want to decide the admin ahead of time instead of "first to register wins"?** OpenTrack
> supports a bootstrap admin via the settings `OpenTrack__BootstrapAdmin__Email` and
> `OpenTrack__BootstrapAdmin__Password`. See OpenTrack's own deployment notes for details; for a
> simple home setup, "first account wins" is perfectly fine.

## Step 4.3 — What you get out of the box

- Your data lives in the **data folder** you chose (the database file `opentrack.db` plus a
  `backups` folder inside it).
- **Automatic daily backups** are turned on. Once a day OpenTrack writes a clean snapshot of the
  database into the `backups` folder and keeps the newest 14. (This uses a safe SQLite feature
  called `VACUUM INTO`, so it can copy the database while the app is running.)
- Traffic is plain **HTTP** — fine for a trusted home/office network. If this server will ever be
  reachable from the open internet, turn on encryption (see the Network Guide's security section).

---

# Part 5 — Turn on OpenTrack's AI helper (optional)

OpenTrack has an **optional** AI helper that is **off until you turn it on**. Everything it does is
a suggestion a person can accept or change. On this AI-Server, the natural choice is to point it at
**this box's own local Ollama** — free, private, and already running.

## Quick version

If you said "yes" to the AI helper during setup, it is already on and pointed at your local Ollama.
If you skipped it, you can turn it on later by adding four settings to OpenTrack's compose file and
restarting the container.

## The exact settings (grounded in OpenTrack's real configuration)

OpenTrack reads its AI settings from the **`OpenTrack:Ai`** configuration section. Because
OpenTrack runs in Docker, we pass them as **environment variables**, where each `:` becomes `__`
(two underscores). To use this box's local Ollama, set:

```
OpenTrack__Ai__Enabled=true
OpenTrack__Ai__Provider=openai
OpenTrack__Ai__BaseUrl=http://192.168.1.50:11434/v1
OpenTrack__Ai__Model=llama3.1
```

- `Enabled=true` turns the helper on.
- `Provider=openai` — Ollama speaks the "OpenAI-compatible" language, so OpenTrack talks to it
  using the `openai` provider. **No API key is needed** for a local model.
- `BaseUrl` — the address of your Ollama, ending in `/v1`. **Replace `192.168.1.50` with your
  server's real address.** Do not use `localhost` here: OpenTrack runs inside a container, and
  inside the container `localhost` means the container itself, not the machine — so you must use
  the machine's real LAN address.
- `Model` — the local model name you pulled, e.g. `llama3.1`.

> **Important — Ollama must be reachable on the LAN.** For the OpenTrack container to reach Ollama
> at `http://192.168.1.50:11434/v1`, Ollama must be listening on the network (the "Expose Ollama on
> the LAN" option), and the firewall must allow port `11434` from your LAN. The setup script does
> both for you when you choose the AI helper.

## Turning it on later, by hand

1. On the server, open the OpenTrack compose file with a text editor:
   ```bash
   sudo nano /srv/ai-server/docker-compose.yml
   ```
   (`nano` is a simple text editor. Use arrow keys to move; there is no mouse.)
2. Under the `environment:` list, add the four `OpenTrack__Ai__...` lines shown above, each on its
   own line beginning with `      - ` (six spaces, a dash, a space) to match the others. Put your
   real server IP in the `BaseUrl`.
3. Save and exit: press **Ctrl+O** then **Enter** to save, then **Ctrl+X** to quit.
4. Restart OpenTrack so it picks up the change:
   ```bash
   cd /srv/ai-server
   sudo docker compose up -d
   ```
5. In OpenTrack, open the **New issue** page. You should now see a **✨ Suggest with AI** button
   that fills in severity, priority, category, and suggested tags. On the **Issues** list there is
   also an **✨ Ask in plain English** search box.

## Who pays for what (important billing note)

- **The local Ollama model is completely free.** There is no account and no per-use charge; the
  text never leaves your machine.
- OpenTrack can *also* be pointed at a **cloud** provider (like Anthropic's Claude or OpenAI) for
  heavier reasoning. If you do that, those calls are billed to a **separate API account** at that
  provider. An **Anthropic API key** is billed to your **Anthropic Console (API) account** — which
  is **not** the same as a Claude Pro or Claude Max subscription. A Claude Max plan powers
  Claude Code and claude.ai; it does **not** pay for these API calls. Set a spending limit in the
  provider's console if you go this route.

## Optional: add a cloud "Smart" tier for Suggest a fix

OpenTrack supports **two AI tiers**. The base provider you set above (`OpenTrack:Ai`) handles the
menial helpers — smart triage, plain-English search, and thread summaries. An **optional** second
provider under **`OpenTrack:Ai:Smart`** handles the reasoning-heavy **🛠️ Suggest a fix** feature
(likely causes and concrete steps for an issue, grounded in its notes, attachments, and similar
resolved tickets).

On this box the natural setup is your **free local Ollama as the base tier** and, if you want the
strongest fix suggestions, **cloud Claude as the Smart tier** — so the quick chores stay local and
free while "Suggest a fix" uses the stronger cloud model. To add it, put these settings alongside
the four base settings and restart OpenTrack:

```
OpenTrack__Ai__Smart__Enabled=true
OpenTrack__Ai__Smart__Provider=anthropic
OpenTrack__Ai__Smart__ApiKey=sk-ant-...             # your Anthropic Console (API) key
OpenTrack__Ai__Smart__Model=claude-haiku-4-5-20251001
```

If you leave the Smart provider out, the base provider handles **everything** (including Suggest a
fix), so a single local Ollama works fine on its own. Smart-tier cloud calls bill your **Anthropic
Console (API) account** (see the billing note above) — never your Claude Max plan.

---

# Part 6 — Confirm everything is healthy

Run these quick checks on the server (or over SSH) to be sure both services are up.

**Check Docker and OpenTrack are running:**

```bash
sudo docker compose -f /srv/ai-server/docker-compose.yml ps
```

You should see an `opentrack` service listed as **running** (also shown as "Up"). If it says
"Exited," see Troubleshooting below.

**Check Ollama is answering:**

```bash
curl http://localhost:11434/api/tags
```

You should see a short block of text listing your installed models (like `llama3.1`). If you get
"connection refused," the service may still be starting — wait a few seconds and try again.

**Ask the AI a test question (proves the model works):**

```bash
ollama run llama3.1 "Say hello in one short sentence."
```

It should print a short reply. Press **Ctrl+D** to leave the `ollama run` prompt.

**Open OpenTrack in a browser** from another computer at `http://your-server-ip:8080` and confirm
the sign-in page appears.

---

# Troubleshooting (symptom → fix)

**I can't reach OpenTrack from another computer, but it works on the server itself.**
This is almost always the firewall or the wrong address. First confirm the address: on the server
run `hostname -I` and use the first number shown. Then confirm the firewall allows the port from
your network: `sudo ufw status` should list a rule allowing your chosen port (e.g. `8080`) from
your LAN range. If it is missing, add it: `sudo ufw allow from 192.168.1.0/24 to any port 8080
proto tcp` (use your real network range and port).

**The OpenTrack page shows an error or won't load right after install.**
The first build takes several minutes and the app needs a moment to finish starting. Wait a minute
and refresh. If it still fails, check the logs: `cd /srv/ai-server && sudo docker compose logs
--tail=50`. The last lines usually name the problem.

**`docker: command not found`.**
Docker did not install, or you opened the terminal before it finished. Re-run `sudo ./setup.sh`;
it will detect what is missing and finish the job.

**`ollama: command not found`.**
Ollama did not install. Re-run the setup script, or install it by hand with
`curl -fsSL https://ollama.com/install.sh | sh`.

**Ollama works on the server but other computers can't reach it.**
Ollama is probably only listening on itself. Confirm the override file exists:
`cat /etc/systemd/system/ollama.service.d/override.conf` — it should contain
`Environment="OLLAMA_HOST=0.0.0.0:11434"`. If not, re-run the setup and choose to expose Ollama on
the LAN. Also confirm the firewall allows port `11434` from your network (`sudo ufw status`).

**The model download is very slow or stops.**
Model files are large (several gigabytes). A slow connection just takes longer. If it stops, simply
run the pull again — it resumes: `ollama pull llama3.1`.

**OpenTrack's "Suggest with AI" button does nothing / errors.**
Confirm the AI is enabled and pointed correctly: the compose file should have
`OpenTrack__Ai__Enabled=true`, `OpenTrack__Ai__Provider=openai`, and a `BaseUrl` using the
server's **real IP** (not `localhost`) ending in `/v1`. Confirm Ollama is exposed on the LAN and
the model in `OpenTrack__Ai__Model` is actually installed (`ollama list`). Restart OpenTrack after
any change: `cd /srv/ai-server && sudo docker compose up -d`.

**I forgot the server's address.**
On the server run `hostname -I` and use the first address shown. Better yet, give it a fixed
address so it never changes — see the Network Guide.

**I want to start over.**
Your data is in the data folder you chose (e.g. `/srv/ai-server/data`). To rebuild OpenTrack from
scratch **without** losing data, run `cd /srv/ai-server && sudo docker compose up -d --build`. Only
delete the data folder if you truly want to erase everything — there is no undo.

---

# What to read next

- **Maintenance & Upgrade Guide** —
  [`../maintenance-guide/MAINTENANCE_GUIDE.md`](../maintenance-guide/MAINTENANCE_GUIDE.md): keeping
  it patched, backed up, and healthy; updating Ubuntu, Ollama, models, and OpenTrack.
- **Network Usage Guide** —
  [`../network-guide/NETWORK_GUIDE.md`](../network-guide/NETWORK_GUIDE.md): fixed addresses,
  firewall details, and using both services from other computers and tools.
