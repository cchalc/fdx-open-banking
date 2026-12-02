# Tasks

Keyed to GitHub issues. Branch per issue: `cchalc/#N-desc` off `dev`.

## Done (merged to `dev`, closes when `dev` → `main`)
- [x] #1 Project scaffold: dev standards, env, living docs, CI (PR #5)
- [x] #2 Initial FDX v6 and Canada research → `docs/research/` (PR #8)
- [x] #3 FDX v6 client, auth/login, seeding, landing, mock compose (PR #7)
- [x] #4 Lakehouse bundle: DAB and the bronze/silver/gold pipeline (PR #6)

## In progress
- [ ] #10 Build the mock images in CI and publish them to GHCR (the PR into `dev`). The PR's
  `Mock images` run builds both images without pushing. After the merge, the `dev` push
  publishes `ghcr.io/cchalc/fdx-mock-{auth,resource}-server:<sha>`. **Owner:** make both
  GHCR packages public (or `podman login ghcr.io`) so the dev host can pull them.

## Next
- [ ] End to end against the mocks: `just mocks-up && just seed && just login && just ingest`.
  Then check the silver SQL field paths against the real payloads (a follow-up issue), and
  turn real payloads into test fixtures.
- [ ] First `just bundle-deploy` and pipeline run (needs the catalog and owner approval).
  `bundle validate` already passes.
- [ ] Land to the UC Volume: `just ingest --dest /Volumes/<catalog>/dev_<user>_fdx_open_banking/fdx_raw --profile fevm-cjc`.
- [ ] AI/BI dashboard on `gold_spend_by_category` and `gold_balances_daily`.
- [ ] Consent revocation demo: land a `REVOKED` consent record, re-run, and show the account
  drop out of gold.
- [ ] Update the Buildpad Idea at milestones. Submit an Asset (with `idea_id`) once the demo
  works. The ids are in `.local/buildpad.md`, which is local only.

## Decisions for the owner
- [ ] Re-authenticate the bundle profile: `databricks auth login --profile fevm-cjc` (its
  refresh token was invalid on 2026-12-01).
- [ ] Pick a license (no LICENSE file yet; the repo is public).
- [ ] Pick the Unity Catalog catalog on fevm-cjc for the bundle (`BUNDLE_VAR_catalog`). The
  dev schema becomes `dev_<user>_fdx_open_banking`.
- [ ] Merge `dev` → `main` when you're happy (a PR, which closes #1–#4).
- [ ] Optional: dbdemos usage tracking for any app or dashboard this demo ships.
- [ ] Optional: a second ingest source, the Chariot FDX v6 sandbox (credentials come from
  their support team; see `docs/research/spec-sources.md`).

## Open research questions
- [ ] Watch for the FDX Canada "Canadian local profile". No Canada-specific v6 deltas
  (Interac, TFSA, RRSP, FHSA) are published yet.
- [ ] Is the FDX data dictionary gated beyond licence acceptance? (unverified)
- [ ] Mastercard FDX YAML licence (unverified). Don't commit the YAMLs either way.
