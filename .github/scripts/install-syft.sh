#!/bin/sh
# Installs Syft (Anchore's SBOM generator, the list of everything in the image) for CI: one exact release, downloaded
# from Anchore's own GitHub releases and checked against the SHA-256 published in that release's checksums file
# (syft_<version>_checksums.txt). Same design as install-grype.sh, and the same Syft version that Grype is built with.
# To update: pick a release at least 14 days old, and copy its linux_amd64.tar.gz line from the checksums file.
set -eu
VERSION=1.57.2
SHA256=ad92bd3ec1b94a3df01d4d0aec199afa9c42b72e86da436ff5f837914d32706b
BIN="$HOME/.local/bin"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --proto '=https' --proto-redir '=https' --tlsv1.2 -o "$TMP/syft.tgz" \
  "https://github.com/anchore/syft/releases/download/v${VERSION}/syft_${VERSION}_linux_amd64.tar.gz"
echo "${SHA256}  $TMP/syft.tgz" | sha256sum -c -
mkdir -p "$BIN"
tar -xzf "$TMP/syft.tgz" -C "$BIN" syft
echo "$BIN" >> "${GITHUB_PATH:-/dev/null}"
"$BIN/syft" version
