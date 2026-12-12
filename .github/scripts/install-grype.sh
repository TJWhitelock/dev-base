#!/bin/sh
# Installs Grype (Anchore's vulnerability scanner) for CI: one exact release, downloaded from Anchore's own GitHub
# releases and checked against the SHA-256 published in that release's checksums file
# (grype_<version>_checksums.txt). A binary checked like this, not a third-party scanning action, is the design:
# in March 2026 the Trivy action and binary were compromised, and a pinned checksum means a swapped download fails.
# To update: pick a release at least 14 days old, and copy its linux_amd64.tar.gz line from the checksums file.
set -eu
VERSION=0.122.1
SHA256=f1ba7e2917ee1395618de20a98da0aa7c0fb1788927797651047c50502a37538
BIN="$HOME/.local/bin"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --proto '=https' --proto-redir '=https' --tlsv1.2 -o "$TMP/grype.tgz" \
  "https://github.com/anchore/grype/releases/download/v${VERSION}/grype_${VERSION}_linux_amd64.tar.gz"
echo "${SHA256}  $TMP/grype.tgz" | sha256sum -c -
mkdir -p "$BIN"
tar -xzf "$TMP/grype.tgz" -C "$BIN" grype
echo "$BIN" >> "${GITHUB_PATH:-/dev/null}"
"$BIN/grype" version
