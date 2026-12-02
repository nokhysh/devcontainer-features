#!/usr/bin/env bash
set -euo pipefail
source dev-container-features-test-lib
for tool in git ssh curl rg jq less node npm codex; do
  check "${tool} is available" bash -c "command -v '${tool}'"
done
check "Codex starts" codex --version
check "Git repository can be created" bash -c 'dir=$(mktemp -d); git -C "$dir" init -q; git -C "$dir" status --porcelain; rm -rf "$dir"'
reportResults
