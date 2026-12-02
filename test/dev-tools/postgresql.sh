#!/usr/bin/env bash
set -euo pipefail
source dev-container-features-test-lib
check "PostgreSQL client starts" psql --version
check "Codex starts" codex --version
reportResults
