#!/usr/bin/env bash
# Runs once, as root, while the image is being built.
set -euo pipefail

COOLDOWN_DAYS="${COOLDOWNDAYS:-7}"
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARE=/usr/local/share/dev-base

echo "==> Installing dev-base helpers"
install -d "$SHARE"
install -m 0644 "$HERE/pick-version.py" "$SHARE/pick-version.py"
install -m 0755 "$HERE/verify-sandbox.sh" /usr/local/bin/verify-sandbox

echo "==> Installing uv (newest release at least ${COOLDOWN_DAYS} days old)"
# -I: isolated mode, so Python never imports a planted file instead of its own modules.
UV_VERSION="$(python3 -I "$SHARE/pick-version.py" pypi uv "$COOLDOWN_DAYS")"
echo "    uv ${UV_VERSION}"
python3 -I -m venv "$SHARE/uv-venv"
"$SHARE/uv-venv/bin/pip" install --disable-pip-version-check --no-cache-dir --quiet "uv==${UV_VERSION}"
ln -sf "$SHARE/uv-venv/bin/uv" /usr/local/bin/uv
ln -sf "$SHARE/uv-venv/bin/uvx" /usr/local/bin/uvx

echo "==> Recording tool versions"
{
  echo "built: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "node:  $(node --version 2>/dev/null || echo missing)"
  echo "npm:   $(npm --version 2>/dev/null || echo missing)"
  echo "python: $(python3 --version 2>/dev/null | cut -d' ' -f2 || echo missing)"
  echo "uv:    ${UV_VERSION}"
  echo "go:    $(go version 2>/dev/null | cut -d' ' -f3 || echo missing)"
  echo "gh:    $(gh --version 2>/dev/null | head -1 | cut -d' ' -f3 || echo missing)"
} > "$SHARE/versions.txt"
cat "$SHARE/versions.txt"
