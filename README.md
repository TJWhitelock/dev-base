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
3. **Scan** it for known vulnerabilities (see below), which fails the build on any fixable high or critical one
4. **Publish** to `ghcr.io/tjwhitelock/dev-base`, only if the test and the scan passed, and only from `main`, with a signed provenance and a signed SBOM (the list of everything in the image)

Pull requests (including Dependabot's) are built, tested and scanned but never published, so every change is proven before it's merged.

Anyone can check an image came from this workflow, and read its signed SBOM:

```
gh attestation verify oci://ghcr.io/tjwhitelock/dev-base:1 --repo TJWhitelock/dev-base
gh attestation verify oci://ghcr.io/tjwhitelock/dev-base:1 --repo TJWhitelock/dev-base --predicate-type https://cyclonedx.org/bom
```

## Vulnerability scanning

- **Every build** (including pull requests): Syft lists everything in the new image and Grype checks that list against Anchore's vulnerability database, before anything is published.
- **Every day** (`.github/workflows/rescan.yml`, 06:17 UTC): the published `dev-base:1` is checked to be a signed build from this repo, then scanned again, because new vulnerabilities are found in software that hasn't changed.
- Both **fail on a high or critical vulnerability that has a fix available**. Ones with no fix yet don't fail anything: there is nothing to update to until the fix ships, and the daily rescan catches it when it does.
- Findings appear under **Security > Code scanning**. A failed daily rescan also sends GitHub's failed-workflow email.
- Grype and Syft are pinned releases installed by `.github/scripts/`, each checked against the SHA-256 Anchore publishes for it. No third-party scanning action is used.
- **Accepted findings** live in `.github/grype-accepted.yaml`: only for a flagged package whose fix hasn't reached it yet (for example a library bundled inside npm), each matched to one package, version and location, with a reason. The whole file has an expiry date, at most three months ahead; after it the build fails until someone checks again.

**When a scan fails:** open the failed run (or Security > Code scanning) to see which package is affected and the version that fixes it, then follow the dev-base vulnerability runbook, kept with the project's docs (not in this repo). In short, the fix arrives through a pull request: Dependabot's base-image update, a feature update, or a rebuild. Whatever fixes it, that pull request's own scan must pass before it is merged. A build whose scan fails publishes nothing, so `1` stays on the last image that passed.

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
| `.github/workflows/build-image.yml` | Build, test, scan and publish pipeline |
| `.github/workflows/rescan.yml` | Daily vulnerability rescan of the published `dev-base:1` |
| `.github/scripts/` | Pinned, checksum-verified installers for Grype and Syft |
| `.github/dependabot.yml` | Weekly update PRs for features and Actions, with a 7-day cooldown |

## Making a change

1. Edit on a branch and open a pull request
2. Wait for the pipeline to go green (it builds, runs the strict self-check and scans for vulnerabilities)
3. Merge. The pipeline publishes the new image under `1`.
