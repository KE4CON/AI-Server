#!/usr/bin/env bash
#
# =============================================================================
#  AI-Server one-command setup script
# =============================================================================
#
#  What this does, in plain words:
#  Run this ONE script on a fresh Ubuntu Server 26.04 LTS mini-PC and it will
#  set up TWO things that everyone on your local network can use:
#
#    1. Ollama  — a free, private, local Artificial Intelligence (AI) model
#                 server. It answers over the network so any computer or tool
#                 can use it. Handles the "menial" AI work, no internet needed.
#
#    2. OpenTrack — an open-source issue / problem tracker (a .NET web app),
#                 reachable from any computer's web browser on your network.
#                 It is run inside Docker (a tidy, self-contained "box").
#
#  The script ASKS you a short list of questions. Every question shows a
#  sensible default in [square brackets]. Just press Enter to accept the
#  default, or type your own answer and press Enter.
#
#  It is SAFE to run more than once. It checks what is already installed and
#  skips work that is already done. It NEVER deletes your data.
#
#  How to run it (copy-paste these two lines into the server's terminal):
#      chmod +x setup.sh
#      sudo ./setup.sh
#
#  ("sudo" means "run as the administrator" — the script needs that to install
#  system software. It will stop with a clear message if you forget it.)
#
# =============================================================================

# --- Make the script fail safely -------------------------------------------
# -e  : stop immediately if any command fails (so we never half-finish).
# -u  : treat the use of an unset variable as an error (catches typos).
# -o pipefail : if any command in a pipe fails, the whole pipe fails.
set -euo pipefail

# =============================================================================
#  Small helper functions (colored messages + yes/no + ask-with-default)
# =============================================================================

# Colors make the output easy to read. If the terminal does not support
# colors, these simply print nothing and the text is still readable.
if [ -t 1 ]; then
  BOLD="$(tput bold 2>/dev/null || true)"
  RED="$(tput setaf 1 2>/dev/null || true)"
  GREEN="$(tput setaf 2 2>/dev/null || true)"
  YELLOW="$(tput setaf 3 2>/dev/null || true)"
  BLUE="$(tput setaf 4 2>/dev/null || true)"
  RESET="$(tput sgr0 2>/dev/null || true)"
else
  BOLD="" ; RED="" ; GREEN="" ; YELLOW="" ; BLUE="" ; RESET=""
fi

# info  — a normal progress message.
info()  { echo "${BLUE}==>${RESET} $*" ; }
# ok    — a success message.
ok()    { echo "${GREEN}[ok]${RESET} $*" ; }
# warn  — a warning that does not stop the script.
warn()  { echo "${YELLOW}[warn]${RESET} $*" ; }
# die   — print an error and STOP the whole script.
die()   { echo "${RED}${BOLD}[error]${RESET} $*" >&2 ; exit 1 ; }
# step  — a big heading between major stages.
step()  { echo ; echo "${BOLD}${BLUE}#### $* ####${RESET}" ; }

# ask VAR "Question text" "default"
#   Prints the question with the default shown in [brackets], reads the
#   reader's answer, and stores it in the named variable. Pressing Enter
#   with no typing keeps the default.
ask() {
  local __var="$1" ; local __prompt="$2" ; local __default="${3:-}"
  local __reply
  if [ -n "$__default" ]; then
    read -r -p "${BOLD}${__prompt}${RESET} [${__default}]: " __reply || true
    __reply="${__reply:-$__default}"
  else
    read -r -p "${BOLD}${__prompt}${RESET}: " __reply || true
  fi
  # Store the answer back into the caller's variable.
  printf -v "$__var" '%s' "$__reply"
}

# confirm "Question text" "default(y/n)"
#   Returns success (0) for yes, failure (1) for no. Enter accepts the default.
confirm() {
  local __prompt="$1" ; local __default="${2:-y}" ; local __hint="[Y/n]" ; local __reply
  [ "$__default" = "n" ] && __hint="[y/N]"
  read -r -p "${BOLD}${__prompt}${RESET} ${__hint}: " __reply || true
  __reply="${__reply:-$__default}"
  case "$__reply" in
    [yY]|[yY][eE][sS]) return 0 ;;
    *) return 1 ;;
  esac
}

# =============================================================================
#  0. Safety checks — refuse to run if the basics are wrong
# =============================================================================
step "Checking prerequisites"

# 0a. Must be run as root (via sudo). Installing system packages requires it.
if [ "$(id -u)" -ne 0 ]; then
  die "Please run this script with sudo, like this:  sudo ./setup.sh"
fi
ok "Running with administrator (root) privileges."

# 0b. Must be Ubuntu. We read /etc/os-release, the standard file that every
#     modern Linux uses to describe itself.
if [ ! -r /etc/os-release ]; then
  die "Cannot find /etc/os-release. This does not look like Ubuntu Server."
fi
# shellcheck disable=SC1091
. /etc/os-release   # this loads variables like ID and VERSION_ID
if [ "${ID:-}" != "ubuntu" ]; then
  die "This script is written for Ubuntu Server. Detected: ${PRETTY_NAME:-unknown}."
fi
# We WANT 26.04. If it is a different Ubuntu, warn but let the reader continue,
# because most steps still work — we just cannot promise it.
if [ "${VERSION_ID:-}" != "26.04" ]; then
  warn "This guide targets Ubuntu 26.04 LTS. You are on: ${PRETTY_NAME:-unknown}."
  confirm "Continue anyway?" "n" || die "Stopped at your request. No changes were made."
fi
ok "Operating system: ${PRETTY_NAME:-Ubuntu}."

# 0c. Detect this machine's own network address (its LAN IP). We use it later
#     for the summary and for pointing OpenTrack at the local AI. The command
#     below asks the system "which of my addresses would I use to reach the
#     internet?" — that is almost always the LAN address we want.
DETECTED_IP="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}' || true)"
[ -z "$DETECTED_IP" ] && DETECTED_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
[ -z "$DETECTED_IP" ] && DETECTED_IP="127.0.0.1"

# Guess the LAN subnet (used for firewall rules) as the first three octets + .0/24.
# This is correct for the overwhelmingly common home/office network. The reader
# can override it if their network is different.
LAN_SUBNET_GUESS="$(echo "$DETECTED_IP" | awk -F. '{printf "%s.%s.%s.0/24", $1,$2,$3}')"

ok "This machine's network address looks like: ${BOLD}${DETECTED_IP}${RESET}"

# =============================================================================
#  Gather ALL the reader's choices up front, so the long installs can then
#  run without stopping to ask more questions.
# =============================================================================
step "A few quick questions (press Enter to accept each default)"

# The real network address other computers will use to reach this server.
ask SERVER_IP "This server's network address (IP) that other computers will use" "$DETECTED_IP"

# The LAN subnet the firewall will trust. Everything outside it is blocked.
ask LAN_SUBNET "Your local network range (used for firewall rules)" "$LAN_SUBNET_GUESS"

# --- Ollama (local AI) questions ---
INSTALL_OLLAMA=yes
confirm "Install the local AI server (Ollama)?" "y" || INSTALL_OLLAMA=no

OLLAMA_LAN=no
OLLAMA_MODEL="llama3.1"
EMBED_MODEL="nomic-embed-text"
if [ "$INSTALL_OLLAMA" = yes ]; then
  # Exposing Ollama on the LAN lets OTHER computers (and the OpenTrack
  # container) reach it. If you say no, Ollama only answers this machine.
  if confirm "Let other computers on your network use the AI (expose Ollama on the LAN)?" "y"; then
    OLLAMA_LAN=yes
  fi
  ask OLLAMA_MODEL "Which chat model to download (a 7-8B model suits this hardware)" "$OLLAMA_MODEL"
  ask EMBED_MODEL  "Which embedding model to download (for search features)" "$EMBED_MODEL"
fi

# --- OpenTrack questions ---
INSTALL_OPENTRACK=yes
confirm "Install the OpenTrack issue tracker?" "y" || INSTALL_OPENTRACK=no

OPENTRACK_DIR="/srv/ai-server"      # where the repo + generated compose file live
OPENTRACK_DATA="/srv/ai-server/data" # where the database + backups live
OPENTRACK_PORT="8080"                # host port; 8080 is OpenTrack's own default
OPENTRACK_AI=no
OPENTRACK_AI_MODEL="$OLLAMA_MODEL"
if [ "$INSTALL_OPENTRACK" = yes ]; then
  ask OPENTRACK_DIR  "Folder to hold OpenTrack's files (source + settings)" "$OPENTRACK_DIR"
  ask OPENTRACK_DATA "Folder to hold OpenTrack's DATA (database + backups) — keep this on your big drive" "$OPENTRACK_DIR/data"
  ask OPENTRACK_PORT "Web port for OpenTrack (visit http://your-ip:PORT). 8080 is the default" "$OPENTRACK_PORT"
  # Turn on OpenTrack's optional AI helper, pointed at the local Ollama.
  if [ "$INSTALL_OLLAMA" = yes ] && confirm "Turn on OpenTrack's AI helper, using this box's local Ollama?" "n"; then
    OPENTRACK_AI=yes
    ask OPENTRACK_AI_MODEL "Which local model should OpenTrack's AI use" "$OLLAMA_MODEL"
    # If AI is on but Ollama is NOT exposed on the LAN, the OpenTrack container
    # (which is on its own private Docker network) cannot reach it. Warn and
    # offer to fix it by turning LAN exposure on.
    if [ "$OLLAMA_LAN" = no ]; then
      warn "OpenTrack runs inside Docker and reaches Ollama over the network."
      warn "For that to work, Ollama must listen on the LAN, not just on itself."
      if confirm "Enable Ollama LAN exposure so OpenTrack can reach it?" "y"; then
        OLLAMA_LAN=yes
      else
        warn "Leaving Ollama private. OpenTrack's AI calls to it will fail until you expose it."
      fi
    fi
  fi
fi

# --- Show a summary of what WILL happen, and get one final go-ahead ---
step "Here is what I am about to do"
echo "  Server address (IP)........ $SERVER_IP"
echo "  Trusted network (firewall). $LAN_SUBNET"
echo "  Install Ollama (local AI).. $INSTALL_OLLAMA"
if [ "$INSTALL_OLLAMA" = yes ]; then
  echo "     - expose on LAN......... $OLLAMA_LAN"
  echo "     - chat model........... $OLLAMA_MODEL"
  echo "     - embedding model...... $EMBED_MODEL"
fi
echo "  Install OpenTrack.......... $INSTALL_OPENTRACK"
if [ "$INSTALL_OPENTRACK" = yes ]; then
  echo "     - files folder......... $OPENTRACK_DIR"
  echo "     - data folder.......... $OPENTRACK_DATA"
  echo "     - web port............. $OPENTRACK_PORT"
  echo "     - AI helper on......... $OPENTRACK_AI"
  [ "$OPENTRACK_AI" = yes ] && echo "        (model $OPENTRACK_AI_MODEL via http://$SERVER_IP:11434/v1)"
fi
echo
confirm "Proceed with these settings?" "y" || die "Stopped at your request. No changes were made."

# =============================================================================
#  1. Update the system's software list and installed packages
# =============================================================================
step "Updating Ubuntu and installing basic tools"
info "Refreshing the package list (apt update)..."
apt-get update -y
info "Upgrading installed packages (apt upgrade) — this can take a while..."
DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
info "Installing helper tools: curl, git, ca-certificates, ufw..."
DEBIAN_FRONTEND=noninteractive apt-get install -y ca-certificates curl git ufw
ok "System is up to date and basic tools are installed."

# =============================================================================
#  2. Install Docker (only if it is not already there)
# =============================================================================
if [ "$INSTALL_OPENTRACK" = yes ]; then
  step "Installing Docker (used to run OpenTrack)"
  if command -v docker >/dev/null 2>&1; then
    ok "Docker is already installed — skipping."
  else
    info "Downloading and running Docker's official install script..."
    # get.docker.com is Docker Inc.'s own convenience installer. It adds
    # Docker's package repository and installs Docker Engine plus the
    # 'docker compose' plugin.
    curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
    sh /tmp/get-docker.sh
    rm -f /tmp/get-docker.sh
    ok "Docker installed."
  fi
  # Make sure Docker starts automatically when the machine boots.
  systemctl enable --now docker
  ok "Docker is enabled and running (starts on boot)."
fi

# =============================================================================
#  3. Install Ollama (the local AI), only if not already there
# =============================================================================
if [ "$INSTALL_OLLAMA" = yes ]; then
  step "Installing Ollama (the local AI server)"
  if command -v ollama >/dev/null 2>&1; then
    ok "Ollama is already installed — skipping the installer."
  else
    info "Downloading and running Ollama's official install script..."
    # This is Ollama's own installer. It installs Ollama and sets it up as a
    # background service named 'ollama' that starts on boot.
    curl -fsSL https://ollama.com/install.sh | sh
    ok "Ollama installed."
  fi

  # ---- Expose Ollama on the LAN (opt-in) ----
  if [ "$OLLAMA_LAN" = yes ]; then
    info "Configuring Ollama to listen on the whole network (0.0.0.0:11434)..."
    # By default Ollama only answers requests from itself (127.0.0.1). To let
    # other computers use it, we set the OLLAMA_HOST environment variable via a
    # systemd 'drop-in' override file. This is the method Ollama documents.
    mkdir -p /etc/systemd/system/ollama.service.d
    cat > /etc/systemd/system/ollama.service.d/override.conf <<'EOF'
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
EOF
    systemctl daemon-reload
    systemctl restart ollama
    ok "Ollama now listens on the LAN (port 11434)."
  else
    info "Leaving Ollama private (answers only this machine). Enabling it on boot."
  fi
  systemctl enable ollama >/dev/null 2>&1 || true

  # Give the service a moment to come up before we pull models.
  info "Waiting for the Ollama service to be ready..."
  for _ in $(seq 1 30); do
    if curl -fsS "http://127.0.0.1:11434/api/tags" >/dev/null 2>&1; then break; fi
    sleep 1
  done

  # ---- Download the models ----
  # 'ollama pull' downloads a model. Re-pulling an existing model just checks
  # it is up to date, so this is safe to run again.
  info "Downloading the chat model '$OLLAMA_MODEL' (this can be several gigabytes)..."
  ollama pull "$OLLAMA_MODEL"
  ok "Chat model '$OLLAMA_MODEL' is ready."

  if [ -n "$EMBED_MODEL" ]; then
    info "Downloading the embedding model '$EMBED_MODEL'..."
    ollama pull "$EMBED_MODEL"
    ok "Embedding model '$EMBED_MODEL' is ready."
  fi
fi

# =============================================================================
#  4. Deploy OpenTrack with Docker
# =============================================================================
if [ "$INSTALL_OPENTRACK" = yes ]; then
  step "Setting up OpenTrack"

  # 4a. Get the OpenTrack source code (it ships its own Dockerfile).
  mkdir -p "$OPENTRACK_DIR"
  if [ -d "$OPENTRACK_DIR/OpenTrack/.git" ]; then
    info "OpenTrack source already present — updating it (git pull)..."
    git -C "$OPENTRACK_DIR/OpenTrack" pull --ff-only || warn "Could not fast-forward; keeping the existing copy."
  else
    info "Downloading the OpenTrack source code from GitHub..."
    git clone https://github.com/KE4CON/OpenTrack.git "$OPENTRACK_DIR/OpenTrack"
  fi
  ok "OpenTrack source is in $OPENTRACK_DIR/OpenTrack"

  # 4b. Create the DATA folder (database + backups live here, on your big drive).
  mkdir -p "$OPENTRACK_DATA"
  ok "Data folder ready: $OPENTRACK_DATA"

  # 4c. Write a small docker-compose file that builds OpenTrack from that source
  #     using the project's own Dockerfile, publishes it on your chosen port,
  #     stores data in your chosen folder, and turns backups on. This mirrors
  #     the settings in OpenTrack's own docker-compose.yml (port 8080 inside the
  #     container, /data volume, daily backups) and only changes what you chose.
  info "Writing the OpenTrack compose file..."
  COMPOSE_FILE="$OPENTRACK_DIR/docker-compose.yml"
  {
    echo "# Generated by AI-Server setup.sh — safe to edit."
    echo "# Builds OpenTrack from its own Dockerfile in ./OpenTrack."
    echo "services:"
    echo "  opentrack:"
    echo "    build: ./OpenTrack"
    echo "    image: opentrack:latest"
    echo "    ports:"
    echo "      - \"${OPENTRACK_PORT}:8080\"   # host ${OPENTRACK_PORT} -> container 8080"
    echo "    volumes:"
    echo "      - \"${OPENTRACK_DATA}:/data\"  # database + backups on your drive"
    echo "    environment:"
    echo "      - ConnectionStrings__Default=Data Source=/data/opentrack.db;Cache=Shared"
    echo "      - OpenTrack__Backup__Enabled=true"
    echo "      - OpenTrack__Backup__Directory=/data/backups"
    echo "      - OpenTrack__Backup__IntervalHours=24"
    echo "      - OpenTrack__Backup__Retention=14"
    if [ "$OPENTRACK_AI" = yes ]; then
      echo "      # --- Optional AI helper, pointed at this box's local Ollama ---"
      echo "      - OpenTrack__Ai__Enabled=true"
      echo "      - OpenTrack__Ai__Provider=openai"
      echo "      - OpenTrack__Ai__BaseUrl=http://${SERVER_IP}:11434/v1"
      echo "      - OpenTrack__Ai__Model=${OPENTRACK_AI_MODEL}"
    fi
    echo "    restart: unless-stopped"
  } > "$COMPOSE_FILE"
  ok "Wrote $COMPOSE_FILE"

  # 4d. Build and start OpenTrack. The first build downloads the .NET tools and
  #     can take several minutes. '-d' runs it in the background.
  info "Building and starting OpenTrack (first build is slow — please wait)..."
  ( cd "$OPENTRACK_DIR" && docker compose up -d --build )
  ok "OpenTrack is building/running."
fi

# =============================================================================
#  5. Firewall — allow ONLY the LAN to reach the chosen ports
# =============================================================================
step "Configuring the firewall (ufw)"
# Uncomplicated Firewall (ufw) is Ubuntu's simple firewall. We allow SSH so you
# do not lock yourself out, then allow the app ports FROM YOUR LAN ONLY. The
# rest of the world stays blocked. Adding the same rule twice is harmless.
info "Allowing SSH (so you keep remote access)..."
ufw allow OpenSSH >/dev/null 2>&1 || ufw allow 22/tcp >/dev/null 2>&1 || true

if [ "$INSTALL_OPENTRACK" = yes ]; then
  info "Allowing OpenTrack on port $OPENTRACK_PORT from $LAN_SUBNET..."
  ufw allow from "$LAN_SUBNET" to any port "$OPENTRACK_PORT" proto tcp
fi
if [ "$INSTALL_OLLAMA" = yes ] && [ "$OLLAMA_LAN" = yes ]; then
  info "Allowing Ollama on port 11434 from $LAN_SUBNET..."
  ufw allow from "$LAN_SUBNET" to any port 11434 proto tcp
fi

# Turn the firewall on. '--force' skips the interactive "are you sure?" prompt.
if ufw status | grep -q "Status: active"; then
  ok "Firewall was already active; rules updated."
else
  info "Turning the firewall on..."
  ufw --force enable
  ok "Firewall is now active."
fi

# =============================================================================
#  6. All done — print a clear summary with the exact addresses to visit
# =============================================================================
step "Setup complete"
echo
echo "${GREEN}${BOLD}Everything is ready. Here is how to reach your services:${RESET}"
echo
if [ "$INSTALL_OPENTRACK" = yes ]; then
  echo "  ${BOLD}OpenTrack (issue tracker):${RESET}"
  echo "      From THIS machine:      http://localhost:${OPENTRACK_PORT}"
  echo "      From other computers:   http://${SERVER_IP}:${OPENTRACK_PORT}"
  echo "      The FIRST account you create becomes the administrator."
  echo
fi
if [ "$INSTALL_OLLAMA" = yes ]; then
  echo "  ${BOLD}Ollama (local AI):${RESET}"
  if [ "$OLLAMA_LAN" = yes ]; then
    echo "      Network address:        http://${SERVER_IP}:11434"
    echo "      OpenAI-compatible URL:  http://${SERVER_IP}:11434/v1"
  else
    echo "      This machine only:      http://localhost:11434"
    echo "      OpenAI-compatible URL:  http://localhost:11434/v1"
  fi
  echo "      Installed models:       ${OLLAMA_MODEL}${EMBED_MODEL:+, ${EMBED_MODEL}}"
  echo
fi
echo "  ${BOLD}Next steps & help:${RESET}"
echo "      Installation guide:  docs/installation-guide/INSTALLATION_GUIDE.md"
echo "      Maintenance guide:   docs/maintenance-guide/MAINTENANCE_GUIDE.md"
echo "      Network guide:       docs/network-guide/NETWORK_GUIDE.md"
echo
if [ "$INSTALL_OPENTRACK" = yes ]; then
  echo "  Tip: it can take a minute for OpenTrack to finish its first startup."
  echo "  If the page does not load right away, wait a moment and refresh."
fi
echo
ok "Done."
