#!/usr/bin/env sh
set -eu

# Public distribution repo — holds only the compiled binaries (as releases) and
# this installer. The source lives in the private escapevelocitylabs/oursidequests
# repo; binaries are published here by that repo's cli-release workflow so the
# installer below can download them without authentication.
REPO="escapevelocitylabs/sidequests-cli"
BIN_NAME="sidequests"
INSTALL_DIR="${SIDEQUESTS_INSTALL_DIR:-$HOME/.local/bin}"

echo "Installing the sidequests CLI…"

os=$(uname -s)
case "$os" in
  Darwin) os="darwin" ;;
  Linux) os="linux" ;;
  *) echo "✗ Unsupported OS: $os (macOS and Linux only)." >&2; exit 1 ;;
esac

arch=$(uname -m)
case "$arch" in
  arm64|aarch64) arch="arm64" ;;
  x86_64|amd64) arch="x64" ;;
  *) echo "✗ Unsupported architecture: $arch." >&2; exit 1 ;;
esac

asset="sidequests-${os}-${arch}"
echo "  detected ${os}/${arch} → ${asset}"

# /latest excludes prereleases — installs the stable channel only.
api="https://api.github.com/repos/${REPO}/releases/latest"
url=$(curl -fsSL "$api" | grep -o "https://github.com/${REPO}/releases/download/[^\"]*/${asset}" | head -n1)
if [ -z "$url" ]; then
  echo "✗ Could not find a ${asset} binary in the latest release." >&2
  echo "  Download manually: https://github.com/${REPO}/releases" >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "  downloading…"
curl -fsSL "$url" -o "$tmp"
chmod +x "$tmp"
mv "$tmp" "$INSTALL_DIR/${BIN_NAME}"
echo "✓ Installed ${BIN_NAME} to ${INSTALL_DIR}/${BIN_NAME}"

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo ""
    echo "⚠ ${INSTALL_DIR} is not on your PATH. Add to your shell profile:"
    echo "    export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac

echo ""
echo "Next: run \`${BIN_NAME} login\` to authenticate against production."
