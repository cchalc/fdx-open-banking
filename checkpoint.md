# Checkpoint

_Last updated: 2026-12-01_

## Where things stand
- `main` and `dev` are protected (PR-only, no force-push or deletion, enforced for admins).
  `main` still holds only the initial commit. Everything else is on `dev`, awaiting the
  owner's `dev` → `main` PR. Issues #1–#4 stay open until then.
- On `dev`: the scaffold (#1), the research (#2), the Python client, login, seeding and landing
  (#3, 36 tests), and the bundle and SQL pipeline (#4, never deployed).
- **#10 (PR open into `dev`):** the mock images are built in GitHub Actions and published to
  GHCR, because the dev host can't reach Maven Central. Pieces:
  - `mock/versions.env`: the pinned SHAs and the registry, read by both the justfile and CI.
  - `mock/*.Containerfile`: Temurin bases in place of upstream's EOL ones.
  - `.github/workflows/mock-images.yml`: builds amd64 and arm64 images.
  - `just mocks-up` now pulls the images, and `just mocks-build` is the local fallback.
- CI (ruff and pytest) is green. actionlint is clean on both workflows.

## Blockers
- Nothing has run end to end yet. It waits on #10 merging, its images publishing, and the
  owner making the GHCR packages public (or `podman login ghcr.io`).
- The `fevm-cjc` CLI token is expired, so re-authenticate before any bundle work.
- The bundle catalog isn't chosen yet (an owner decision).

## Next session
1. Check that the `Mock images` run on the `dev` push published both images. Then run
   `just mocks-up` (it starts the podman VM) and confirm both containers report healthy.
2. `just seed && just login && just ingest`. Then fix the silver field paths against the
   real payloads in a follow-up issue.
