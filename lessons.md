# Lessons

Append-only, dated. Newest at the bottom.

## 2026-11-26: jj can't run inside a worktrunk (git) worktree
`wt switch --create` makes a plain git worktree. In it, `jj st` fails with "There is no jj repo",
and `jj git init --colocate` refuses: "Cannot create a colocated jj repo inside a Git worktree"
(jj 0.45.1). **Do:** use plain `git` for commits inside wt worktrees. Keep jj in the main
checkout, where `jj git fetch` (or the automatic import) shows the worktree branches as bookmarks.
`jj workspace add` is jj's own alternative, but it isn't what `wt` creates.

## 2026-11-26: Don't commit uv.lock
On the dev host, public PyPI is unreachable and uv resolves through a private proxy index set in
the user's uv config. `uv.lock` would record those proxy URLs: CI on GitHub couldn't fetch them,
and the public repo would expose the internal URL. **Do:** keep `uv.lock` gitignored. CI runs
`uv sync` straight from PyPI.

## 2026-11-26: The GitHub Python .gitignore template ignores `.envrc`
The template lists `.envrc` under "Environments", so add `!.envrc` after it to keep the
direnv entry point tracked.

## 2026-11-26: gh's active account is the EMU account, which has READ on this repo
`cchalc/fdx-open-banking` is on the personal `cchalc` account. Pushes over SSH work either way,
but `gh` calls (issues, PRs, branch protection) need `gh auth switch --user cchalc`.

## 2026-11-26: The commit-msg hook enforces `type(scope): subject`
A home-manager git template hook (`.git/hooks/commit-msg.py`) rejects the dev-standards
`[#N] Subject` header. It requires `type(scope): description`: type is one of feat, fix,
docs, style, refactor, perf, test or chore; the subject is lowercase and imperative with no
trailing dot; the header is at most 50 chars; line 2 is blank; every line is at most 72 chars.
**Do:** put the issue id in the scope, `chore(#1): add project scaffold`, and keep the
Problem/Solution body from dev standards.

## 2026-11-27: The FDX mocks can't be built on the dev host
Neither Mastercard mock publishes images, so they have to be built from source. Their
Dockerfiles run `mvn package`, and the auth server also runs a Node/Yarn frontend build.
From this host, Maven Central and the Yarn registry are unreachable (curl can't connect,
the same policy that blocks PyPI), so a local `podman build` fails during dependency
download. Also, the upstream Dockerfiles use EOL Alpine 3.17 and the deprecated
`maven:3-openjdk-17` image. **Do:** build on a network that can reach Maven Central (or a
CI job that publishes images), or point Maven and Yarn at an approved mirror. The client,
seeding and landing code is covered by respx tests in the meantime.

## 2026-11-27: The Mastercard mock differs from "textbook" FDX v6
- List items are flat (with `accountCategory`), not wrapped as `{"depositAccount": {...}}`.
- No pagination (only `page.total`). `startTime`/`endTime` are read as headers and ignored.
- Scopes are `fdx:<scope>:read` strings, not FDX enum names; `normalize_scope` maps them.
- Client-credentials tokens carry no `account_id` claim. Account data needs the
  auth-code + consent flow (`just login`).
**Do:** keep the client tolerant of both shapes; the tests cover both.

## 2026-11-27: jj bookmark names with `#` must be quoted
`jj bookmark create cchalc/#1-x` fails with a revset syntax error. **Do:** quote the name as a
string literal: `jj bookmark create '"cchalc/#1-x"' -r @`, and the same for
`jj git push --bookmark '"..."'`. jj doesn't run git hooks, so the commit-msg format and SSH
signing aren't applied to jj commits. Format the subject by hand; jj commits are unsigned.

## 2026-12-01: github.com and ghcr.io are reachable from the dev host; Maven Central isn't
`git clone` from github.com works (so `just mocks-fetch` works locally), and ghcr.io answers.
Maven Central, the Yarn registry and PyPI don't. **Do:** build anything that needs Maven in
GitHub Actions and pull the result from GHCR (#10). Upstream mock images don't exist.

## 2026-12-01: Running outside direnv makes uv build a repo-local `.venv`
Agent shells don't load `.envrc`, so `just check` there runs `uv` without
`UV_PROJECT_ENVIRONMENT` and creates `./.venv` instead of using
`~/.virtualenvs/fdx-open-banking`. It's gitignored, so it's harmless. `direnv exec .` only
works once the owner has run `direnv allow` in that checkout. **Do:** run
`UV_PROJECT_ENVIRONMENT=~/.virtualenvs/fdx-open-banking just check`, which needs no trust.

## 2026-12-01: Both mock servers load their resources from the classpath
The upstream Dockerfiles copy `src/main/resources` next to the jar, but the code reads keys and
fixtures through `ClassPathResource`, so the jar alone has everything. Our Containerfiles keep
the copy for parity with upstream. The auth server's `frontend-maven-plugin` downloads Node and
Yarn from the internet during `mvn package`, so the auth image build needs open egress.

## 2026-12-01: `eclipse-temurin:17-jre-alpine` is amd64-only
A multi-arch buildx build fails in seconds with "no match for platform in manifest" because
the Temurin 17 Alpine JRE has no arm64 image (21-jre-alpine does). **Do:** use
`eclipse-temurin:17-jre-noble` (multi-arch). Before you pick a base tag, check its platforms
in the registry manifest list.
