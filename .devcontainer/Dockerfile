# Base layer for the dev-base image. Tools and hardening are added on top by the
# features listed in devcontainer.json.
# Pinned to one exact build (the digest after @), so every build starts from the same tested base. Dependabot
# proposes Microsoft's newer builds in pull requests (.github/dependabot.yml); Ubuntu's patches are added below.
FROM mcr.microsoft.com/devcontainers/base:noble@sha256:88171bb581e19bbb45db77a16a3a5475e2f9ddce025b044c2e5a69a6a1e24fa1

# Install Ubuntu's latest security and bug-fix updates on top of the pinned base. Microsoft republishes the base only
# every few weeks, so without this the image falls behind Ubuntu's patches and the vulnerability scan stops the
# build. Packages come from Ubuntu's own archive and apt checks their signatures. Every build is still tested and
# scanned before it is published.
RUN export DEBIAN_FRONTEND=noninteractive \
    && apt-get update \
    && apt-get -y upgrade \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Links the published image to its source repo on GitHub.
LABEL org.opencontainers.image.source="https://github.com/TJWhitelock/dev-base"
LABEL org.opencontainers.image.description="Hardened, supply-chain-aware development container"
