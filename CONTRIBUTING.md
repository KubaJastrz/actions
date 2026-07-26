# Contributing

## Releasing

Actions are consumed by tag (for example `kubajastrz/actions/login-ghcr@v1`). We use two kinds of tags:

| Tag | Purpose |
|-----|---------|
| `v1` | Rolling tag — always points at the latest release on the v1 line. Consumers who pin `@v1` get new compatible changes automatically. |
| `v1.x.y` | Immutable semver pins — never moved after creation. Use when you need a fixed version. |

### Cutting a release

1. Decide the semver bump on the v1 line:
   - **Patch** (`v1.0.x`) — bug fixes, dependency pins, docs.
   - **Minor** (`v1.x.0`) — backward-compatible features or behavior changes.
   - **Major** (`v2.0.0`) — breaking changes; create a new rolling tag (`v2`) when starting a v2 line.

2. Tag the release commit:

```bash
git tag v1.x.y
git push origin v1.x.y
```

3. Move the rolling tag to the same commit:

```bash
git tag -f v1
git push origin v1 --force
```

Force-pushing `v1` is intentional — it is a moving pointer, not an immutable release marker.

### Backfilling `v1`

If `v1` fell behind (new semver tags were created but `v1` was not updated), move it to the latest v1-line release:

```bash
git tag -f v1 v1.x.y   # or: git tag -f v1 HEAD
git push origin v1 --force
```

To add a missing semver tag for an older commit (as we did for `v1.0.0`):

```bash
git tag v1.0.0 <commit>
git push origin v1.0.0
```
