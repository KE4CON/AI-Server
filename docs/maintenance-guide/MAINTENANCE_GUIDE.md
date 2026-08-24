# AI-Server Maintenance & Upgrade Guide

How to keep your AI-Server — the local Artificial Intelligence (AI) plus the OpenTrack issue
tracker — patched, backed up, healthy, and running for years.

---

## In a nutshell (the routine, in one minute)

- **Once a month:** update Ubuntu (`sudo apt update && sudo apt upgrade`), update OpenTrack
  (`cd /srv/ai-server && sudo docker compose up -d --build`), and update Ollama (re-run its
  installer). Reboot if a kernel update asks you to.
- **Backups:** OpenTrack already backs up its database **daily** by itself. Copy those backups to a
  second place (another drive or computer) now and then so a single disk failure can't wipe them.
- **Health check:** confirm both services answer — OpenTrack in a browser, and
  `curl http://localhost:11434/api/tags` for Ollama.
- **Watch disk space:** AI models and backups are large. Run `df -h` occasionally; clean up old
  models you don't use with `ollama rm <model>`.

If you only do the monthly update and keep an off-box copy of the backups, you are in good shape.
The rest of this guide explains each task click by click and lists what to do when something looks
wrong.

---

## Words you will see (defined once)

| Term | Plain meaning |
|---|---|
| **`apt`** | Ubuntu's software manager — installs and updates system packages. |
| **Package** | A piece of installed software. |
| **Reboot** | Restart the whole machine. |
| **Docker image** | The built "template" a container runs from. Rebuilding it updates the app. |
| **Container** | The running instance of an image. OpenTrack runs in one. |
| **Volume / data folder** | Where OpenTrack keeps its database and backups — this survives rebuilds. |
| **Snapshot / backup** | A complete copy of the database taken at a moment in time. |
| **systemd** | The part of Ubuntu that starts and supervises background services (like Ollama). |
| **`ufw`** | Ubuntu's simple firewall. |

Throughout, `/srv/ai-server` is the example folder from the setup script and `192.168.1.50` is an
example address. **Use your own real folder and address.** If you are not sure of the server's
address, run `hostname -I` on the server and use the first number shown.

---

# Part 1 — Routine updates

Keeping software current is the single most important maintenance habit — it is how security holes
get closed. There are four things that get updated, and they are independent: **Ubuntu**, **Docker
itself**, **OpenTrack**, and **Ollama + models**.

## 1.1 Update Ubuntu (the operating system)

### Quick version

Run two commands, then reboot if it tells you to.

### Steps

1. Log in to the server (directly, or over SSH from another computer).
2. Refresh the list of available updates:
   ```bash
   sudo apt update
   ```
   You will see it contact Ubuntu's servers and report how many packages can be upgraded.
3. Install the updates:
   ```bash
   sudo apt upgrade
   ```
   It lists what will change and asks to continue — type **Y** and press Enter. (To skip the
   question next time, use `sudo apt upgrade -y`.)
4. Occasionally an update includes a new **kernel** (the core of the operating system). If, after
   upgrading, you see a message about a reboot being required, restart the machine:
   ```bash
   sudo reboot
   ```
   The machine goes away for a minute, then comes back. Your services start again on their own
   because they are set to start on boot.

### Optional: unattended security updates

Ubuntu can install important security fixes automatically. To turn that on:

```bash
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure --priority=low unattended-upgrades
```

When it asks whether to automatically download and install stable updates, choose **Yes**. This
does **not** reboot on its own, so still check in monthly.

> **VERIFY:** The `unattended-upgrades` package name and the `dpkg-reconfigure` step are standard
> across recent Ubuntu releases; confirm they behave the same on 26.04 if you rely on them.

## 1.2 Update Docker itself

Docker was installed from Docker's official package repository, so it updates **together with
Ubuntu** when you run `sudo apt upgrade`. There is nothing separate to do. To confirm your version
any time:

```bash
docker --version
docker compose version
```

## 1.3 Update OpenTrack

### Quick version

Pull the newest OpenTrack code and rebuild the container. Your data is untouched.

### Steps

1. Move into the OpenTrack folder:
   ```bash
   cd /srv/ai-server
   ```
2. Download the newest OpenTrack source code:
   ```bash
   sudo git -C OpenTrack pull
   ```
   This updates the `OpenTrack` sub-folder with the latest code from GitHub.
3. Rebuild and restart the container with the new code:
   ```bash
   sudo docker compose up -d --build
   ```
   - `--build` tells Docker to rebuild using the newer code.
   - `-d` runs it in the background.
   - The rebuild can take a few minutes. When it finishes, OpenTrack restarts automatically.
4. Confirm it came back up:
   ```bash
   sudo docker compose ps
   ```
   The `opentrack` service should show as **running / Up**.

**Your data is safe during an update.** The database and backups live in your data folder (a
mounted volume), which is *outside* the disposable container — rebuilding the container never
touches it.

> **Tip:** Take a fresh backup right before a big update (see Part 2). Then if anything looks wrong
> afterward, you can restore in a minute.

## 1.4 Update Ollama and your models

### Update the Ollama program

Re-run Ollama's official installer. It replaces the program with the newest version and leaves your
downloaded models in place:

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

After it finishes, the service restarts automatically. Confirm the version:

```bash
ollama --version
```

### Update a model to its newest build

Model publishers occasionally release improved builds under the same name. To refresh one:

```bash
ollama pull llama3.1
```

If there is a newer build, it downloads the changed parts; if not, it finishes instantly. Do the
same for any other models you use (for example `ollama pull nomic-embed-text`).

### See what you have

```bash
ollama list
```

This prints each installed model, its size, and when it was last changed.

---

# Part 2 — Backups (do not skip this)

There are **two** things worth backing up: **OpenTrack's data** (your issues — the important one)
and the **server's setup** (easy to rebuild, but nice to save).

## 2.1 What OpenTrack already does for you

OpenTrack is configured (by the setup script and its own Docker defaults) to make an **automatic
snapshot of its database once every 24 hours**, keeping the newest **14**. These snapshots land in
the `backups` folder inside your data folder — for example:

```
/srv/ai-server/data/backups/
```

Each snapshot is a single file named like `opentrack-YYYYMMDD-HHMMSS.db`, where the middle part is
the date and time it was taken. For example, `opentrack-20260812-031500.db` is a backup from
August 12, 2026 at 03:15:00. These are made with SQLite's safe `VACUUM INTO` method, so they are
clean copies even though the app keeps running.

You can change this behavior with these settings in the compose file (`docker-compose.yml`):

| Setting | Default | Meaning |
|---|---|---|
| `OpenTrack__Backup__Enabled` | `true` | Turn scheduled backups on or off. |
| `OpenTrack__Backup__IntervalHours` | `24` | Hours between backups. Use `6` for four times a day. |
| `OpenTrack__Backup__Directory` | `/data/backups` | Where snapshots are written (inside the container). |
| `OpenTrack__Backup__Retention` | `14` | How many recent snapshots to keep. |

After changing any of these, restart OpenTrack: `cd /srv/ai-server && sudo docker compose up -d`.

## 2.2 The one thing you must add: copy backups OFF the box

Automatic backups protect you from mistakes, but **not** from the whole drive failing or the whole
machine being lost. So copy the backups somewhere else regularly — another drive, a NAS, or your
main computer.

**Copy the backups to your normal computer over the network** (run this on your normal computer,
not the server):

- **On Windows (PowerShell) or Mac/Linux (Terminal):**
  ```bash
  scp -r admin@192.168.1.50:/srv/ai-server/data/backups ./opentrack-backups
  ```
  Replace `admin` with your server username and `192.168.1.50` with the server's real address.
  `scp` means "secure copy." This pulls the whole `backups` folder into a new folder named
  `opentrack-backups` in your current location.

**Or copy to a USB drive plugged into the server:**

1. Plug the USB drive into the server.
2. Find it and its mount point:
   ```bash
   lsblk
   ```
   Look for your drive (often `/dev/sdb1`). If it is not already mounted, mount it:
   ```bash
   sudo mkdir -p /mnt/usb
   sudo mount /dev/sdb1 /mnt/usb
   ```
   Replace `/dev/sdb1` with the real name from `lsblk`.
3. Copy the backups onto it:
   ```bash
   sudo cp -r /srv/ai-server/data/backups /mnt/usb/opentrack-backups
   ```
4. Safely unmount before unplugging:
   ```bash
   sudo umount /mnt/usb
   ```

> **VERIFY:** Device names like `/dev/sdb1` differ per machine — always confirm with `lsblk` before
> mounting or copying, so you never touch the wrong drive.

**Make it automatic (optional).** You can schedule a nightly copy with `cron`, Ubuntu's built-in
task scheduler. Edit your schedule with `crontab -e` and add a line like:

```
30 3 * * * cp -r /srv/ai-server/data/backups /mnt/usb/opentrack-backups
```

That copies the backups every day at 3:30 in the morning. (This assumes the USB drive stays mounted
at `/mnt/usb`; for a permanent drive, add it to `/etc/fstab` so it mounts on boot — an advanced
step you can look up when needed.)

## 2.3 How to restore from a backup

If you ever need to roll back to an earlier copy of your data:

1. Stop OpenTrack so nothing is using the database:
   ```bash
   cd /srv/ai-server
   sudo docker compose down
   ```
2. Copy your chosen snapshot over the live database file, replacing it. The live file is
   `opentrack.db` in your data folder:
   ```bash
   sudo cp /srv/ai-server/data/backups/opentrack-20260812-031500.db /srv/ai-server/data/opentrack.db
   ```
   Use the real name of the snapshot you want.
3. Start OpenTrack again:
   ```bash
   sudo docker compose up -d
   ```

Your data is now back to the moment that snapshot was taken.

## 2.4 Back up the setup itself (optional)

The server's setup is easy to recreate, but you can save yourself time by keeping a copy of the
compose file and the generated settings:

```bash
sudo cp /srv/ai-server/docker-compose.yml /srv/ai-server/data/backups/docker-compose.yml.bak
```

Because it lands in the `backups` folder, your off-box copy step picks it up too.

---

# Part 3 — Health checks

A two-minute check that everything is alive and well.

## 3.1 Are the services running?

**OpenTrack:**
```bash
cd /srv/ai-server && sudo docker compose ps
```
Look for `opentrack` as **Up / running**. Then open `http://192.168.1.50:8080` in a browser (use
your real address) and confirm the sign-in page appears.

**Ollama:**
```bash
systemctl status ollama
```
Look for **active (running)** in green. Press **q** to exit that screen. Then confirm it answers:
```bash
curl http://localhost:11434/api/tags
```
You should see your models listed.

## 3.2 Read the logs when something looks off

**OpenTrack logs** (the last 100 lines):
```bash
cd /srv/ai-server && sudo docker compose logs --tail=100
```

**Follow the logs live** (watch new lines as they appear; press **Ctrl+C** to stop watching):
```bash
cd /srv/ai-server && sudo docker compose logs -f
```

**Ollama logs:**
```bash
journalctl -u ollama --no-pager -n 100
```

## 3.3 Restarting services

**Restart OpenTrack** (does not lose data):
```bash
cd /srv/ai-server && sudo docker compose restart
```

**Stop OpenTrack:**
```bash
cd /srv/ai-server && sudo docker compose down
```

**Start OpenTrack:**
```bash
cd /srv/ai-server && sudo docker compose up -d
```

**Restart Ollama:**
```bash
sudo systemctl restart ollama
```

**Restart the whole machine** (services come back on their own):
```bash
sudo reboot
```

---

# Part 4 — Disk space management

AI models and database backups are the two things that grow. Running out of disk space is the most
common cause of a server misbehaving, so keep an eye on it.

## 4.1 See how much space is used

```bash
df -h
```

This lists each drive and how full it is. The line for `/` is your main system drive. If any drive
is near **90%** full, free some space.

**See what is using space in a folder** (for example your data folder):
```bash
sudo du -sh /srv/ai-server/* | sort -h
```

## 4.2 Free up space safely

**Remove AI models you don't use.** Each model is several gigabytes. List them, then remove the
ones you no longer want:
```bash
ollama list
ollama rm some-old-model
```
Removing a model does **not** affect OpenTrack unless OpenTrack's `Model` setting points at the one
you removed.

**Clean up leftover Docker build junk.** When you rebuild OpenTrack, old, unused image layers can
pile up. This command removes the unused ones (it does **not** touch running containers or your
data):
```bash
sudo docker image prune -f
```
For a deeper clean of everything unused (still safe for running containers and named volumes, but
read the prompt):
```bash
sudo docker system prune
```
It shows what it will remove and asks to confirm — type **y** only if you understand it. **Never**
add the `--volumes` flag unless you are certain, because that can delete data volumes.

**Old backups** are pruned automatically by OpenTrack's retention setting (default: keep 14). If you
lowered the interval and they still grow too fast, lower `OpenTrack__Backup__Retention` and restart.

## 4.3 Move data to the second drive (if you set it up on the small drive)

If OpenTrack's data ended up on the small system drive and you want it on your big NVMe drive:

1. Stop OpenTrack: `cd /srv/ai-server && sudo docker compose down`.
2. Move the data folder to the new location (for example a mounted drive at `/mnt/data`):
   ```bash
   sudo mkdir -p /mnt/data/opentrack
   sudo mv /srv/ai-server/data/* /mnt/data/opentrack/
   ```
3. Edit the compose file (`sudo nano /srv/ai-server/docker-compose.yml`) and change the volume line
   under `opentrack:` from `/srv/ai-server/data:/data` to `/mnt/data/opentrack:/data`. Save
   (**Ctrl+O**, **Enter**) and exit (**Ctrl+X**).
4. Start it again: `sudo docker compose up -d`.

> **VERIFY:** Making the second NVMe drive mount automatically at boot (an `/etc/fstab` entry using
> the drive's UUID) is a standard but machine-specific step — confirm the UUID with
> `sudo blkid` before editing `/etc/fstab`.

---

# Part 5 — Security upkeep (trusted-LAN reminders)

This server is designed for a **trusted local network**, running plain HTTP. Keep it that way and
these light habits are enough:

- **Keep the firewall on and narrow.** `sudo ufw status` should show the app ports allowed **only
  from your LAN range** (e.g. `192.168.1.0/24`), plus SSH. Nothing should be open to "Anywhere"
  except SSH if you need remote access.
- **Never forward these ports on your router to the internet.** Ollama has no password, and
  OpenTrack over plain HTTP is unencrypted — neither is meant to face the open internet. To use
  them while away from home, use a Virtual Private Network (VPN) into your network instead. See the
  Network Guide's security section.
- **Apply updates monthly** (Part 1). This is the main defense.
- **Use strong passwords** for the server login and for OpenTrack accounts.
- **If this ever must face the internet,** turn on encryption in OpenTrack by setting
  `OpenTrack__RequireHttps=true` and putting it behind a reverse proxy (such as Caddy or Nginx)
  that provides the HTTPS certificate. This is an advanced step covered by OpenTrack's own
  deployment notes.

---

# Troubleshooting (symptom → fix)

**OpenTrack was working, now the page won't load.**
Check the container: `cd /srv/ai-server && sudo docker compose ps`. If it says **Exited**, read the
last log lines: `sudo docker compose logs --tail=50`. A common cause is a full disk — run `df -h`
and free space (Part 4). Then restart: `sudo docker compose up -d`.

**After an update, OpenTrack behaves oddly.**
Restore the backup you took before updating (Part 2.3), then try the update again later. If you did
not take one, you still have the automatic daily snapshots in the `backups` folder.

**Ollama is slow.**
Local AI on a processor (without a dedicated graphics card) runs at a few words per second — that is
normal for this hardware. Use a **small** model (7–8B or smaller). If it is unusually slow, check
whether something else is using all the memory: run `free -h` (look at the "available" column) and
`htop` (press **q** to quit) to see what is busy.

**"No space left on device."**
The disk is full. Free space with the steps in Part 4 — remove unused models (`ollama rm`), prune
Docker (`sudo docker image prune -f`), and check `df -h` until there is comfortable room.

**A service did not come back after a reboot.**
Check it: `systemctl status ollama` for Ollama, and `sudo docker compose ps` (from
`/srv/ai-server`) for OpenTrack. Start whichever is down with the commands in Part 3.3. Both are
configured to start on boot, so if one repeatedly fails to, read its logs for the reason.

**I can't log in over SSH anymore.**
Confirm you are using the right username and address, and that the firewall still allows SSH
(`sudo ufw status` from the server console should list SSH/22 as allowed). If you locked yourself
out, you will need to plug a monitor and keyboard back into the server to fix it.

**Docker command asks for a password every time / says "permission denied".**
You are running it without `sudo`. These maintenance commands use `sudo docker …`. (You can add
your user to the `docker` group to skip `sudo`, but that grants broad power — only do it knowingly.)

---

# A simple maintenance schedule to copy

| How often | Task |
|---|---|
| **Weekly** | Glance at disk space (`df -h`) and confirm both services answer (Part 3.1). |
| **Monthly** | Update Ubuntu, OpenTrack, and Ollama (Part 1). Reboot if asked. |
| **Monthly** | Copy the OpenTrack backups off the box (Part 2.2). |
| **Before any big change** | Take a fresh OpenTrack backup and save the compose file. |
| **Yearly** | Review firewall rules and passwords; remove models and accounts you no longer use. |
