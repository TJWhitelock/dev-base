#!/usr/bin/env bash
# verify-sandbox: check that every dev-base protection is actually switched on.
#   verify-sandbox           report only (always exits 0)
#   verify-sandbox --strict  exit 1 if any FAIL (used by the image build pipeline)
# FAIL = a protection that must always be on. WARN = worth knowing, depends on where it runs.

STRICT=0
[ "${1:-}" = "--strict" ] && STRICT=1
FAILS=0

# ver_ge A B: true if version A >= version B
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }

pass() { printf '  PASS  %s\n' "$1"; }
warn() { printf '  WARN  %s\n' "$1"; }
fail() { printf '  FAIL  %s\n' "$1"; FAILS=$((FAILS + 1)); }

echo "Sandbox self-check"
[ -f /usr/local/share/dev-base/versions.txt ] && sed 's/^/  /' /usr/local/share/dev-base/versions.txt

echo "Isolation"
if [ "$(id -u)" -ne 0 ]; then pass "running as non-root user ($(whoami))"; else fail "running as root"; fi
if sudo -n true 2>/dev/null; then warn "sudo works, so install scripts could become root"; else pass "sudo blocked"; fi
if [ -d /mnt/c ] && [ -n "$(ls -A /mnt/c 2>/dev/null)" ]; then fail "/mnt/c is visible, so your Windows files are reachable"; else pass "no Windows drive mounted"; fi
if [ -S /var/run/docker.sock ]; then fail "Docker socket is mounted (equals root on the host)"; else pass "no Docker socket"; fi
if [ -n "${SSH_AUTH_SOCK:-}" ] && ssh-add -l >/dev/null 2>&1; then warn "an SSH agent with keys is forwarded in"; else pass "no SSH keys reachable through an agent"; fi
for d in "$HOME/.aws" "$HOME/.azure" "$HOME/.config/gcloud" "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_rsa"; do
  if [ -e "$d" ]; then warn "found $d inside the container"; fi
done

echo "Supply chain"
if [ "$(npm config get ignore-scripts 2>/dev/null)" = "true" ]; then pass "npm install scripts off"; else fail "npm install scripts on"; fi
# npm reports settings it doesn't understand, so also check npm is new enough to enforce it.
mra="$(npm config get min-release-age 2>/dev/null)"
npmv="$(npm --version 2>/dev/null)"
if [ -z "$mra" ] || [ "$mra" = "null" ] || [ "$mra" = "undefined" ]; then fail "npm 7-day rule not set"
elif ! ver_ge "${npmv:-0}" 11.10.0; then fail "npm ${npmv:-missing} ignores the 7-day rule (needs 11.10+)"
else pass "npm 7-day rule = $mra days (npm $npmv)"; fi
uvv="$(uv --version 2>/dev/null | cut -d' ' -f2)"
if [ -z "$uvv" ]; then fail "uv not found"
elif [ -z "${UV_EXCLUDE_NEWER:-}" ]; then fail "uv 7-day rule not set"
elif ! ver_ge "$uvv" 0.9.17; then fail "uv $uvv ignores the 7-day rule (needs 0.9.17+)"
else pass "uv 7-day rule = $UV_EXCLUDE_NEWER (uv $uvv)"; fi
if [ "${PIP_REQUIRE_VIRTUALENV:-}" = "true" ]; then pass "pip requires a virtualenv"; else fail "pip can install globally"; fi
if [ "${GOFLAGS:-}" = "-mod=readonly" ]; then pass "Go modules read-only"; else fail "Go modules not read-only"; fi

echo "Tools"
for t in node npm python3 go gh git; do
  if command -v "$t" >/dev/null 2>&1; then pass "$t available"; else fail "$t missing"; fi
done

if [ -n "${CODESPACES:-}" ]; then
  echo "  INFO  in Codespaces the built-in GITHUB_TOKEN can push to THIS repo. Review diffs before pushing."
fi

if [ "$FAILS" -gt 0 ]; then
  echo "Result: $FAILS check(s) failed"
  [ "$STRICT" -eq 1 ] && exit 1
else
  echo "Result: all required protections are on"
fi
exit 0
