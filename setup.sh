#!/bin/sh
# setup (macOS and Linux): installs Node.js into .tools/ inside this folder.
# No admin rights, no system changes. Safe to re-run: it repairs a partial install.
# Usage: ./setup.sh            or   ./setup.sh -Offline <folder>
set -u

ROOT=$(cd "$(dirname "$0")" && pwd)
TOOLS="$ROOT/.tools"
DOWNLOADS="$TOOLS/downloads"
LOG="$ROOT/setup.log"
LIVE_REPO="https://github.com/SouthshoreTrading/AITrainingSession"
OFFLINE=""
if [ "${1:-}" = "-Offline" ] || [ "${1:-}" = "--offline" ]; then OFFLINE="${2:-}"; fi

[ -f "$LOG" ] && mv -f "$LOG" "$ROOT/setup.previous.log"
log() { echo "$*"; echo "[$(date +%H:%M:%S)] $*" >> "$LOG"; }
fail() { log "FAIL: $1"; [ -n "${2:-}" ] && log "Fix: $2"; exit 1; }

echo "[$(date +%H:%M:%S)] [setup-started]" >> "$LOG"
echo "Setting up the workshop tools in $TOOLS"
mkdir -p "$DOWNLOADS"

case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) PLATFORM=darwin-arm64 ;;
  Darwin-x86_64) PLATFORM=darwin-x64 ;;
  Linux-x86_64) PLATFORM=linux-x64 ;;
  *) fail "Unsupported platform: $(uname -s) $(uname -m)" "Follow your partner's shared screen and tell the trainer." ;;
esac
log "Platform: $PLATFORM; offline folder: ${OFFLINE:-none}"

VERSIONS="$ROOT/tools/versions.json"
NODE_VERSION=$(sed -n '/"node"/,/"mingit"/s/.*"version": "\([^"]*\)".*/\1/p' "$VERSIONS" | head -n 1)
NODE_BASE=$(sed -n '/"node"/,/"mingit"/s/.*"baseUrl": "\([^"]*\)".*/\1/p' "$VERSIONS" | head -n 1)
LINE=$(grep "\"$PLATFORM\"" "$VERSIONS" | head -n 1)
NODE_FILE=$(echo "$LINE" | sed 's/.*"name": "\([^"]*\)".*/\1/')
NODE_SHA=$(echo "$LINE" | sed 's/.*"sha256": "\([^"]*\)".*/\1/')

sha256() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi
}

fetch() {
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 2 -o "$2" "$1"; else wget -q -O "$2" "$1"; fi
}

# 1. Node.js
NODE="$TOOLS/node/bin/node"
if [ -x "$NODE" ] && [ "$("$NODE" --version)" = "v$NODE_VERSION" ]; then
  log "Node.js is already installed: v$NODE_VERSION"
else
  log "Installing Node.js v$NODE_VERSION ..."
  ARCHIVE="$DOWNLOADS/$NODE_FILE"
  if [ ! -f "$ARCHIVE" ] || [ "$(sha256 "$ARCHIVE")" != "$NODE_SHA" ]; then
    if [ -n "$OFFLINE" ]; then
      [ -f "$OFFLINE/$NODE_FILE" ] || fail "$NODE_FILE is not in the offline folder $OFFLINE" "Check the folder you unzipped the offline bundle into."
      cp "$OFFLINE/$NODE_FILE" "$ARCHIVE"
    else
      log "  Downloading $NODE_FILE ..."
      fetch "$NODE_BASE$NODE_FILE" "$ARCHIVE" || fail "Download blocked: $NODE_BASE$NODE_FILE" "Run ./setup.sh -Offline FOLDER with the offline bundle from the link in the Teams chat."
    fi
    if [ "$(sha256 "$ARCHIVE")" != "$NODE_SHA" ]; then
      rm -f "$ARCHIVE"
      fail "Checksum mismatch; the file has been deleted: $NODE_FILE" "Run setup again."
    fi
  fi
  log "  $NODE_FILE verified."
  rm -rf "$TOOLS/staging" "$TOOLS/node"
  mkdir -p "$TOOLS/staging"
  tar -xJf "$ARCHIVE" -C "$TOOLS/staging" || fail "Could not unpack $NODE_FILE" "Run setup again."
  mv "$TOOLS/staging/${NODE_FILE%.tar.xz}" "$TOOLS/node"
  rm -rf "$TOOLS/staging"
  log "Node.js installed: $("$NODE" --version)"
fi

# 2. Git: optional on macOS and Linux; sync downloads releases without it
HAS_GIT=no
if command -v git >/dev/null 2>&1; then
  # On macOS, /usr/bin/git is a stub that opens an installer dialog unless the developer tools exist.
  if [ "$(command -v git)" != "/usr/bin/git" ] || [ "$(uname -s)" != "Darwin" ] || xcode-select -p >/dev/null 2>&1; then
    HAS_GIT=yes
  fi
fi
if [ "$HAS_GIT" = yes ]; then
  log "Using installed Git: $(command -v git)"
  if [ ! -d "$ROOT/.git" ]; then
    log "Connecting this folder to $LIVE_REPO ..."
    (cd "$ROOT" && git init -q -b main && git remote add origin "$LIVE_REPO.git" && git fetch -q origin main \
      && git reset -q origin/main && git branch -q --set-upstream-to=origin/main main) \
      || fail "Could not reach $LIVE_REPO" "Check your connection; sync will not work until this succeeds."
    log "Folder connected."
  fi
else
  log "Git is not installed. That's fine: sync will download each release instead."
fi

# 3. Check
log "Running check ..."
"$NODE" --disable-warning=ExperimentalWarning "$ROOT/tools/check.ts" | tee -a "$LOG"
case "$(tail -n 1 "$LOG")" in
  PASS*) log "Setup finished. Next: run ./show.sh" ;;
  *) log "FAIL: check did not pass."; log "Fix: post setup.log in the Teams chat."; exit 1 ;;
esac
