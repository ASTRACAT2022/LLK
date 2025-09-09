#!/usr/bin/env bash
set -euo pipefail
# install_and_check.sh - install deps, build ASTRACAT-Resolver, enable capability, run smoke tests
# Usage: sudo ./scripts/install_and_check.sh
# Note: script performs package manager installs, so run with sudo.

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN_PATH="$PROJECT_ROOT/bin/astracat"
SYSTEMD_UNIT="/etc/systemd/system/astracat.service"
TEMP_PORT=53535
TEST_LOG="/tmp/astracat_test.log"

echo "ASTRACAT Installer & Smoke-test"
echo "Project root: $PROJECT_ROOT"
echo

# Helper: detect package manager and install packages
install_packages() {
  pkgs="$1"
  if command -v apt-get >/dev/null 2>&1; then
    echo "Detected apt (Debian/Ubuntu). Installing: $pkgs"
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y $pkgs
  elif command -v dnf >/dev/null 2>&1; then
    echo "Detected dnf (Fedora/RHEL). Installing: $pkgs"
    dnf install -y $pkgs
  elif command -v yum >/dev/null 2>&1; then
    echo "Detected yum (RHEL/CentOS). Installing: $pkgs"
    yum install -y $pkgs
  elif command -v pacman >/dev/null 2>&1; then
    echo "Detected pacman (Arch). Installing: $pkgs"
    pacman -Syu --noconfirm $pkgs
  else
    echo "Unsupported package manager. Please install these packages manually: $pkgs"
    return 1
  fi
}

# Minimal required developer packages (might differ by distro)
REQ_PKGS="build-essential pkg-config git"
echo "Installing build tools and pkg-config..."
install_packages "$REQ_PKGS" || true

# Check for pkg-config and libkres
if ! command -v pkg-config >/dev/null 2>&1; then
  echo "ERROR: pkg-config not found. Install pkg-config and rerun."
  exit 2
fi

echo "Checking pkg-config for libkres..."
if pkg-config --exists libkres; then
  echo "libkres found via pkg-config"
else
  echo "libkres not found in pkg-config paths."
  echo "If you have libkres installed in a custom location, set PKG_CONFIG_PATH."
  echo "Continuing build attempt (may fail)."
fi

# Build project
echo
echo "Building project..."
cd "$PROJECT_ROOT"
if [ -f Makefile ]; then
  make clean || true
  make -j"$(nproc || echo 1)"
else
  echo "No Makefile found in project root. Exiting."
  exit 3
fi

if [ ! -x "$BIN_PATH" ]; then
  echo "Build failed or binary not present at $BIN_PATH"
  exit 4
fi
echo "Build succeeded: $BIN_PATH"

# Set capability to bind low ports (optional)
echo
echo "Setting capability cap_net_bind_service on binary (requires setcap)..."
if command -v setcap >/dev/null 2>&1; then
  setcap 'cap_net_bind_service=+ep' "$BIN_PATH" || echo "setcap failed."
  getcap "$BIN_PATH" || true
else
  echo "setcap not found; skipping capability assignment."
fi

# Simple smoke test: start binary on TEMP_PORT
echo
echo "Starting smoke test on port $TEMP_PORT..."
"$BIN_PATH" --port="$TEMP_PORT" > "$TEST_LOG" 2>&1 &
PID=$!
sleep 1

# Check process and port
if ps -p $PID >/dev/null 2>&1; then
  echo "Process running: PID $PID"
else
  echo "Process not running. Check $TEST_LOG"
fi

echo "Smoke test logs (last 20 lines):"
tail -n 20 "$TEST_LOG"

# Cleanup
kill "$PID" || true
echo "Done."
