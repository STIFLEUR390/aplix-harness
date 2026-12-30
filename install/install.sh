#!/usr/bin/env bash
set -euo pipefail

# Aplix Harness installer for Linux and macOS.
# Usage: curl -fsSL https://raw.githubusercontent.com/STIFLEUR390/aplix-harness/main/install/install.sh | bash

REPO="STIFLEUR390/aplix-harness"
INSTALL_DIR="${APLIX_INSTALL_DIR:-$HOME/.aplix-harness}"
BIN_DIR="${APLIX_BIN_DIR:-$HOME/.local/bin}"

echo "=== Aplix Harness Installer ==="

# Detect OS
OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Linux)  PLATFORM="linux" ;;
  Darwin) PLATFORM="macos" ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

case "$ARCH" in
  x86_64|amd64) ARCH="x86_64" ;;
  aarch64|arm64) ARCH="aarch64" ;;
  *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
esac

echo "Platform: $PLATFORM-$ARCH"

# Ensure dependencies
if ! command -v git >/dev/null 2>&1; then
  echo "git is required but not installed." >&2; exit 1
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "Rust is not installed. Installing via rustup..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  source "$HOME/.cargo/env"
fi

if ! command -v blood >/dev/null 2>&1; then
  echo "Blood is not installed. Please install Blood first:"
  echo "  https://github.com/anomalyco/blood/releases"
  echo "  Then re-run this installer."
  exit 1
fi

# Clone or update
if [ -d "$INSTALL_DIR/.git" ]; then
  echo "Updating existing installation..."
  cd "$INSTALL_DIR" && git pull --ff-only
else
  echo "Cloning repository..."
  git clone "https://github.com/$REPO.git" "$INSTALL_DIR"
  cd "$INSTALL_DIR"
fi

# Build Rust
echo "Building Rust backend..."
cd "$INSTALL_DIR/rustcore"
cargo build --release
cd "$INSTALL_DIR"
rm -f rustcore/target/release/librustcore.so

# Build Blood
echo "Building Blood core..."
blood check
blood build --release -o "$BIN_DIR/aplix-harness" 2>/dev/null || blood build --release

# Ensure bin dir on PATH
mkdir -p "$BIN_DIR"
if [ -f "$BIN_DIR/aplix-harness" ]; then
  echo "Installed binary to $BIN_DIR/aplix-harness"
fi

# PATH hint
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo ""
     echo "Add to your PATH:"
     echo "  export PATH=\"$BIN_DIR:\$PATH\""
     echo "Add this to ~/.bashrc or ~/.zshrc to make it permanent."
     ;;
esac

echo ""
echo "=== Installation complete ==="
echo "Run: aplix-harness"
