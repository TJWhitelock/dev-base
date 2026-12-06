# dev-base

A hardened, supply-chain-aware development container image, built and tested automatically by GitHub Actions and published to GitHub Container Registry.

```
ghcr.io/tjwhitelock/dev-base:1
```

Projects use it with a single line in their `.devcontainer/devcontainer.json` (see [dev-template](https://github.com/TJWhitelock/dev-template)). Code runs in a disposable container, not on your own machine, and every install goes through the protections below.

## What's in the image

**Tools:** Node.js 26 (the current LTS) with npm, Python 3 (Ubuntu's own) with `uv`, Go, GitHub CLI. Deliberately minimal: extra tools are added per project, so they go through the cooldown.

**Protections:**
| Protection | What it stops |
|---|---|
| Runs as a normal user, `sudo` blocked, no host folders mounted, no Docker socket | Code reaching your machine, files, SSH keys or browser data |
| npm install scripts off | Packages running code automatically when installed (the most common attack) |
| 7-day release cooldown (npm, uv, and the tools baked into the image) | Installing a freshly published malicious version before it's caught |
| Go modules read-only, checksums verified | Dependencies changing silently |
| Optional extras in every installer switched off | ~20 extra tools installing at their newest versions, skipping the cooldown |
| Short extension list from verified publishers | Malicious editor extensions |

Run `verify-sandbox` inside any container built from this image to check every protection is on.

## How it's built

`.github/workflows/build-image.yml` runs on every push to `main`, on pull requests, weekly (Mondays), and on demand:

1. **Build** the image from scratch (no cache, so weekly builds pick up security patches)
2. **Test** it: start the container and run `verify-sandbox --strict`, which fails the build if any protection is off
3. **Publish** to `ghcr.io/tjwhitelock/dev-base`, only if the test passed, and only from `main`

Pull requests (including Dependabot's) are built and tested but never published, so every change is proven before it's merged.

## Versioning

| Tag | Meaning |
|---|---|
| `1` | Latest build of major version 1. What projects use. |
| `1-YYYYMMDD` | Fixed copy of a specific build, kept for rollback |

- **Routine updates** (patches, new tool versions, Dependabot bumps) are published under `1`. Projects pick them up the next time a codespace is created or rebuilt.
- **Breaking changes** (removing a tool, changing a default) should go out as `2`, so projects move over deliberately.
- **Rollback:** if a build breaks a project, point that project at the last good `1-YYYYMMDD` tag until it's fixed.

## Repository layout

| Path | Purpose |
|---|---|
| `.devcontainer/devcontainer.json` | Image definition: tools, security settings, extensions |
| `.devcontainer/Dockerfile` | Base layer (Ubuntu 24.04 dev container image) and image labels |
| `.devcontainer/hardening/` | Local feature: installs `uv` with the cooldown, plus `verify-sandbox` |
| `.github/workflows/build-image.yml` | Build, test and publish pipeline |
| `.github/dependabot.yml` | Weekly update PRs for features and Actions, with a 7-day cooldown |

## Making a change

1. Edit on a branch and open a pull request
2. Wait for the pipeline to go green (it builds and runs the strict self-check)
3. Merge. The pipeline publishes the new image under `1`.
