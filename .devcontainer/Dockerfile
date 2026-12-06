# Base layer for the dev-base image. Tools and hardening are added on top by the
# features listed in devcontainer.json.
# Pinned to one exact build (the digest after @), so every build starts from the same tested base. Dependabot
# proposes Microsoft's newer builds, with their security patches, in pull requests (.github/dependabot.yml).
FROM mcr.microsoft.com/devcontainers/base:noble@sha256:88171bb581e19bbb45db77a16a3a5475e2f9ddce025b044c2e5a69a6a1e24fa1

# Links the published image to its source repo on GitHub.
LABEL org.opencontainers.image.source="https://github.com/TJWhitelock/dev-base"
LABEL org.opencontainers.image.description="Hardened, supply-chain-aware development container"
