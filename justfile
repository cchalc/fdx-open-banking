# fdx-open-banking recipes. See CLAUDE.md for the workflow.
# bash (not fish) so recipes behave the same on Linux CI.

set shell := ["bash", "-euo", "pipefail", "-c"]

# Pinned mock SHAs and image registry, exported to every recipe (also read by CI)
set dotenv-path := "mock/versions.env"

# Databricks profile for the bundle's dev target (see databricks.yml)
profile := "fevm-cjc"

# Show recipes
default:
    @just --list

# === ENV ===

# Create/refresh the shared venv (~/.virtualenvs/fdx-open-banking)
setup:
    uv sync

# === QUALITY ===

# Lint + format check
lint:
    uv run ruff check .
    uv run ruff format --check .

# Auto-fix lint + format
fmt:
    uv run ruff check --fix .
    uv run ruff format .

# Run the test suite
test *args:
    uv run pytest {{args}}

# lint + test (same gate as CI)
check: lint test

# === LOCAL FDX MOCKS (podman) ===

# Upstream sources are pinned in mock/versions.env (Apache-2.0). Bump deliberately.

# Clone the pinned mock server sources into vendor/ (gitignored)
mocks-fetch:
    #!/usr/bin/env bash
    set -euo pipefail
    for pair in "Fdx-Mock-Auth-Server:$MOCK_AUTH_SHA" "Fdx-Mock-Resource-Server:$MOCK_RES_SHA"; do
      repo="${pair%%:*}"; sha="${pair##*:}"; dir="vendor/$repo"
      [ -d "$dir/.git" ] || git clone --quiet "https://github.com/Mastercard/$repo.git" "$dir"
      git -C "$dir" fetch --quiet origin "$sha"
      git -C "$dir" -c advice.detachedHead=false checkout --quiet "$sha"
      echo "$repo @ $sha"
    done

# Start the podman VM if it isn't running (macOS only; Linux podman needs no VM)
mocks-machine:
    #!/usr/bin/env bash
    set -euo pipefail
    [ "$(uname)" = Darwin ] || exit 0
    [ "$(podman machine inspect --format '{{{{.State}}')" = running ] || podman machine start

# Pull the published mock images (if missing), start both servers and wait until healthy
mocks-up: mocks-machine
    podman compose -f mock/compose.yaml up -d --pull missing --no-build --wait

# Build the mock images locally instead of pulling (needs Maven Central; lessons.md 2026-11-27)
mocks-build: mocks-fetch mocks-machine
    podman compose -f mock/compose.yaml build

# Stop the mock servers
mocks-down:
    podman compose -f mock/compose.yaml down

# Seed synthetic Canadian accounts/transactions into the resource mock
seed *args:
    uv run python -m fdx_open_banking.seed {{args}}

# Log in through the mock's consent screen (auth code + PKCE) and save .local/token.json
login *args:
    uv run python -m fdx_open_banking.login {{args}}

# Pull FDX data from the mocks and land raw JSON (local dir or UC Volume)
ingest *args:
    uv run python -m fdx_open_banking.land {{args}}

# === DATABRICKS BUNDLE ===

# Validate the bundle against the dev target
bundle-validate target="dev":
    databricks bundle validate -t {{target}} --profile {{profile}}

# Deploy the bundle (ask before running against a shared workspace)
bundle-deploy target="dev":
    databricks bundle deploy -t {{target}} --profile {{profile}}
