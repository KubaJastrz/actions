# actions

Reusable GitHub Actions for KubaJastrz projects.

## Actions

| Action | Description |
|--------|-------------|
| [`login-ghcr`](login-ghcr) | Log in to GitHub Container Registry |
| [`build-image`](build-image) | Build a Docker image and push it to GHCR, tagged with the commit SHA |
| [`setup-vps-ssh`](setup-vps-ssh) | Load VPS secrets from 1Password and configure SSH |
| [`deploy-preflight`](deploy-preflight) | Turbo affected check + deploy infra path filter |
| [`sync-artifacts`](sync-artifacts) | Render stack.yml and compose.yml with GIT_SHA and rsync deploy artifacts to the VPS |
| [`remote-deploy-stack`](remote-deploy-stack) | SSH to VPS and run vps-install-site + vps-stack-deploy |
| [`remote-deploy-static`](remote-deploy-static) | SSH to VPS and run vps-install-site + vps-static-deploy |
| [`remote-deploy-homelab`](remote-deploy-homelab) | SSH to VPS and run vps-homelab-deploy, then vps-install-site when the app ships a site.caddy |
| [`gitleaks`](gitleaks) | Scan the commits of a push or a pull request for secrets |

## Usage

Reference by tag from any workflow in the org:

```yaml
- uses: kubajastrz/actions/login-ghcr@v2

- uses: kubajastrz/actions/setup-vps-ssh@v2
  env:
    OP_SERVICE_ACCOUNT_TOKEN: ${{ secrets.OP_SERVICE_ACCOUNT_TOKEN }}
  with:
    op-vps-host: op://vault/item/host
    op-vps-user: op://vault/item/user
    op-vps-port: op://vault/item/port
    op-ssh-private-key: op://vault/item/private key?ssh-format=openssh

- uses: kubajastrz/actions/deploy-preflight@v2
  id: check
  with:
    packages: server web
    path-filters: |
      workflows:
        - '.github/workflows/**'
        - 'apps/*/Dockerfile'
        - 'deploy/**'

- uses: kubajastrz/actions/sync-artifacts@v2
  if: steps.check.outputs.should-deploy == 'true'
  with:
    deploy-directory: deploy

- uses: kubajastrz/actions/remote-deploy-stack@v2
  if: steps.check.outputs.should-deploy == 'true'
```

### Homelab app

A homelab app runs as a Docker Compose project on the homelab, deployed through the VPS relay. For the app repo contract, see [homelab-apps.md](https://github.com/KubaJastrz/home/blob/main/docs/homelab-apps.md).

`deploy/compose.yml` must use `${GIT_SHA}` in its image tag:

```yaml
services:
  web:
    image: ghcr.io/kubajastrz/<repo>:${GIT_SHA}
```

`.github/workflows/deploy.yml`:

```yaml
name: Deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

concurrency:
  group: deploy-production
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: read
      packages: write
    steps:
      - uses: actions/checkout@v7

      - uses: kubajastrz/actions/build-image@v2

  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v7

      - uses: kubajastrz/actions/setup-vps-ssh@v2
        env:
          OP_SERVICE_ACCOUNT_TOKEN: ${{ secrets.OP_SERVICE_ACCOUNT_TOKEN }}
        with:
          op-vps-host: op://vault/item/host
          op-vps-user: op://vault/item/user
          op-vps-port: op://vault/item/port
          op-ssh-private-key: op://vault/item/private key?ssh-format=openssh

      - uses: kubajastrz/actions/sync-artifacts@v2

      - uses: kubajastrz/actions/remote-deploy-homelab@v2
```

`build-image` builds `linux/arm64` by default (inputs: `platforms`, `context`, `file`). `file` is a path from the repo root, not from `context`. On an `ubuntu-latest` runner it emulates arm64 with QEMU. A native arm64 runner (`runs-on: ubuntu-24.04-arm`) skips QEMU and is much faster. The build cache lives in GHCR as the image's `buildcache` tag.

#### Exposed homelab app

An exposed homelab app is a homelab app that the VPS edge also serves on a public hostname, proxying to the homelab over WireGuard. See [ADR 0002](https://github.com/KubaJastrz/home/blob/main/docs/adr/0002-exposed-homelab-apps.md).

Add `deploy/site.caddy` next to `deploy/compose.yml`. The workflow stays the same: `sync-artifacts` syncs both files, and `remote-deploy-homelab` runs `vps-install-site` in the same SSH session, only after `vps-homelab-deploy` succeeds. A failed homelab deploy fails the run and leaves the site unchanged.

When the deploy directory is not `deploy`, pass it to both actions:

```yaml
- uses: kubajastrz/actions/sync-artifacts@v2
  with:
    deploy-directory: infra/deploy

- uses: kubajastrz/actions/remote-deploy-homelab@v2
  with:
    deploy-directory: infra/deploy
```

### Secret scan

`gitleaks` checks out the repo with its full history and runs [Gitleaks](https://github.com/gitleaks/gitleaks) on the new commits. A finding fails the job and is listed in the job summary. The rules are the Gitleaks defaults plus [`gitleaks/gitleaks.toml`](gitleaks/gitleaks.toml), which skips lines with an `op://` reference. The job needs `pull-requests: read` to list the commits of a pull request.

`.github/workflows/secret-scan.yml`:

```yaml
name: Secret scan

on:
  push:
    branches: [main]
  pull_request:

jobs:
  gitleaks:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: read
    steps:
      - uses: kubajastrz/actions/gitleaks@v2
```

A false positive in one repo goes in that repo's `.gitleaksignore`, one fingerprint (`<commit>:<file>:<rule>:<line>`) per line. Gitleaks prints the fingerprint with each finding.
