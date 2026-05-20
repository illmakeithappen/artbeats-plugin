#!/usr/bin/env bash
# artbeats plugin bootstrap
#
# Auto-installs the active Resolve MCP candidate's dependencies on first
# session. Fires from hooks/hooks.json on SessionStart. Idempotent —
# fast path on every session after first (just a marker-file check).
#
# Detects the active candidate from .mcp.json. Bootstrap logic per candidate:
#   samuelgursky  npx davinci-resolve-mcp setup --clients none
#   lordhoell     no-op (uvx auto-installs from PyPI on first launch)
#   mhadifilms    no-op (uvx auto-installs from PyPI on first launch)
#   barckley75    git clone + uv sync at $ARTBEATS_BARCKLEY75_PATH
#   mcwoodle      git clone + pip install at $ARTBEATS_MCWOODLE_PATH
#
# First session after a candidate swap will run the bootstrap synchronously
# inside the hook (1–2 min for samuelgursky on first install). The plugin's
# MCP server may have already attempted to spawn and failed by then — restart
# Claude Code after first-time bootstrap completes.

set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
MCP_JSON="$PLUGIN_ROOT/.mcp.json"
MARKER_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/artbeats"
mkdir -p "$MARKER_DIR"

log()  { echo "[artbeats bootstrap] $*"; }
warn() { echo "[artbeats bootstrap] WARN: $*" >&2; }
err()  { echo "[artbeats bootstrap] ERROR: $*" >&2; }
has()  { command -v "$1" >/dev/null 2>&1; }

# Find a Python 3.10–3.12 whose stdlib venv actually works (ensurepip present).
# uv-managed Pythons fail this check. Prefers system-managed (brew, system).
find_python_with_venv() {
  local candidate tmpdir
  for candidate in \
    /opt/homebrew/bin/python3.12 /opt/homebrew/bin/python3.11 /opt/homebrew/bin/python3.10 \
    /usr/local/bin/python3.12   /usr/local/bin/python3.11   /usr/local/bin/python3.10 \
    /Library/Frameworks/Python.framework/Versions/3.12/bin/python3.12 \
    /Library/Frameworks/Python.framework/Versions/3.11/bin/python3.11 \
    /Library/Frameworks/Python.framework/Versions/3.10/bin/python3.10
  do
    [[ -x "$candidate" ]] || continue
    tmpdir=$(mktemp -d)
    if "$candidate" -m venv "$tmpdir/_v" >/dev/null 2>&1; then
      rm -rf "$tmpdir"
      echo "$candidate"
      return 0
    fi
    rm -rf "$tmpdir"
  done
  return 1
}

detect_mcp() {
  [[ -f "$MCP_JSON" ]] || { echo "missing"; return; }
  local c; c=$(cat "$MCP_JSON")
  if   echo "$c" | grep -q 'resolve-claude-mcp';        then echo "barckley75"
  elif echo "$c" | grep -q 'davinci-mcp-professional';  then echo "mcwoodle"
  elif echo "$c" | grep -q '"dvr"' && echo "$c" | grep -q '"serve"'; then echo "mhadifilms"
  elif echo "$c" | grep -q '"davinci-resolve-mcp"' && echo "$c" | grep -q '"server"'; then echo "samuelgursky"
  elif echo "$c" | grep -q '"davinci-resolve-mcp"';     then echo "lordhoell"
  else echo "unknown"
  fi
}

bootstrap_samuelgursky() {
  local marker="$MARKER_DIR/samuelgursky.bootstrapped"
  local install_root="$HOME/Library/Application Support/davinci-resolve-mcp"
  if [[ -f "$marker" && -d "$install_root/venv" ]]; then
    log "samuelgursky: already bootstrapped"
    return 0
  fi
  has node || { err "Node.js not found — install with 'brew install node' or from https://nodejs.org"; return 1; }
  local py; py=$(find_python_with_venv) || {
    err "no Python 3.10–3.12 with working venv found"
    err "uv-managed Pythons lack ensurepip and can't be used here — install a system Python:"
    err "  brew install python@3.11"
    return 1
  }
  log "samuelgursky: using Python $py"
  # No marker means bootstrap hasn't completed cleanly. A stale/half-built venv
  # from a prior failed attempt blocks retry — clear it unconditionally on the
  # slow path. Marker protects against the slow path on subsequent sessions.
  if [[ -d "$install_root/venv" ]]; then
    log "samuelgursky: clearing previous venv at $install_root/venv"
    rm -rf "$install_root/venv"
  fi
  log "samuelgursky: first-time bootstrap (1–2 min)..."
  if DAVINCI_RESOLVE_MCP_PYTHON="$py" npx -y davinci-resolve-mcp setup --clients none 2>&1 | sed 's/^/  /'; then
    touch "$marker"
    log "samuelgursky: bootstrap complete — restart Claude Code if MCP was already attempting to spawn"
  else
    err "samuelgursky: bootstrap failed — diagnose with 'DAVINCI_RESOLVE_MCP_PYTHON=$py npx davinci-resolve-mcp doctor'"
    return 1
  fi
}

bootstrap_lordhoell() {
  local marker="$MARKER_DIR/lordhoell.bootstrapped"
  [[ -f "$marker" ]] && has uvx && { log "lordhoell: ready"; return 0; }
  has uvx || { err "uvx not found — install with 'brew install uv'"; return 1; }
  log "lordhoell: ready — uvx will auto-install davinci-resolve-mcp from PyPI on first launch"
  touch "$marker"
}

bootstrap_mhadifilms() {
  local marker="$MARKER_DIR/mhadifilms.bootstrapped"
  [[ -f "$marker" ]] && has uvx && { log "mhadifilms: ready"; return 0; }
  has uvx || { err "uvx not found — install with 'brew install uv'"; return 1; }
  log "mhadifilms: ready — uvx will auto-install 'dvr' from PyPI on first launch"
  touch "$marker"
}

bootstrap_barckley75() {
  local marker="$MARKER_DIR/barckley75.bootstrapped"
  local clone="${ARTBEATS_BARCKLEY75_PATH:-$HOME/Developer/external/resolve-claude-mcp}"
  if [[ -f "$marker" && -d "$clone/.venv" ]]; then
    log "barckley75: already bootstrapped at $clone"
    return 0
  fi
  has git || { err "git not found"; return 1; }
  has uv  || { err "uv not found — install with 'brew install uv'"; return 1; }
  if [[ ! -d "$clone" ]]; then
    log "barckley75: cloning to $clone (one-time)..."
    mkdir -p "$(dirname "$clone")"
    git clone --depth 1 https://github.com/barckley75/resolve-claude-mcp "$clone" 2>&1 | sed 's/^/  /' || { err "clone failed"; return 1; }
  fi
  log "barckley75: uv sync in $clone..."
  ( cd "$clone" && uv sync 2>&1 | sed 's/^/  /' ) || { err "uv sync failed"; return 1; }
  touch "$marker"
  log "barckley75: bootstrap complete"
}

bootstrap_mcwoodle() {
  local marker="$MARKER_DIR/mcwoodle.bootstrapped"
  local clone="${ARTBEATS_MCWOODLE_PATH:-$HOME/Developer/external/davinci-mcp-professional}"
  if [[ -f "$marker" && -d "$clone" ]]; then
    log "mcwoodle: already bootstrapped at $clone"
    return 0
  fi
  has git || { err "git not found"; return 1; }
  if [[ ! -d "$clone" ]]; then
    log "mcwoodle: cloning to $clone (one-time, GPL-3.0 — local testing only)..."
    mkdir -p "$(dirname "$clone")"
    git clone --depth 1 https://github.com/mcwoodle/davinci-mcp-professional "$clone" 2>&1 | sed 's/^/  /' || { err "clone failed"; return 1; }
  fi
  if [[ -f "$clone/requirements.txt" ]]; then
    log "mcwoodle: pip install -r requirements.txt..."
    ( cd "$clone" && python3 -m pip install -r requirements.txt 2>&1 | sed 's/^/  /' ) || { err "pip install failed"; return 1; }
  fi
  touch "$marker"
  log "mcwoodle: bootstrap complete (GPL-3.0 — for local testing only)"
}

check_resolve_paths() {
  local api="/Library/Application Support/Blackmagic Design/DaVinci Resolve/Developer/Scripting"
  local lib="/Applications/DaVinci Resolve/DaVinci Resolve.app/Contents/Libraries/Fusion/fusionscript.so"
  [[ -d "$api" ]] || warn "Resolve scripting API not found at $api — is DaVinci Resolve Studio installed?"
  [[ -f "$lib" ]] || warn "Resolve scripting lib not found at $lib"
}

# The hosted artbeats MCP at https://artbeats.vercel.app/mcp validates a Bearer
# token. Without ARTBEATS_TOKEN in the env, the MCP entry in .mcp.json resolves
# to "Bearer " and every call 401s.
check_artbeats_token() {
  if [[ -z "${ARTBEATS_TOKEN:-}" ]]; then
    warn "ARTBEATS_TOKEN not set — the hosted artbeats MCP will 401."
    warn "  Ask Florian for a token, then add to your shell: export ARTBEATS_TOKEN=..."
  fi
}

main() {
  local mcp; mcp=$(detect_mcp)
  log "active MCP candidate: $mcp"
  check_resolve_paths
  check_artbeats_token
  case "$mcp" in
    samuelgursky) bootstrap_samuelgursky ;;
    lordhoell)    bootstrap_lordhoell    ;;
    mhadifilms)   bootstrap_mhadifilms   ;;
    barckley75)   bootstrap_barckley75   ;;
    mcwoodle)     bootstrap_mcwoodle     ;;
    missing)      warn ".mcp.json not found at $MCP_JSON" ;;
    *)            warn "could not detect MCP candidate from $MCP_JSON — skipping" ;;
  esac
  # Always exit 0 — bootstrap failures should warn but not block the session.
  exit 0
}

main "$@"
