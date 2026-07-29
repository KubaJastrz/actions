# actions

Reusable GitHub Actions for KubaJastrz projects.

## Actions

| Action | Description |
|--------|-------------|
| [`login-ghcr`](login-ghcr) | Log in to GitHub Container Registry |
| [`setup-vps-ssh`](setup-vps-ssh) | Load VPS secrets from 1Password and configure SSH |
| [`deploy-preflight`](deploy-preflight) | Turbo affected check + deploy infra path filter |
| [`sync-artifacts`](sync-artifacts) | Render stack.yml with GIT_SHA and rsync deploy artifacts to the VPS |
| [`remote-deploy-stack`](remote-deploy-stack) | SSH to VPS and run vps-install-site + vps-stack-deploy |
| [`remote-deploy-static`](remote-deploy-static) | SSH to VPS and run vps-install-site + vps-static-deploy |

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
