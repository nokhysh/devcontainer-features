#!/usr/bin/env bash
set -euo pipefail

# Feature installers run as root during the development image build.
if [ "$(id -u)" -ne 0 ]; then
  echo "Run this Feature installer as root." >&2
  exit 1
fi
if ! command -v apt-get >/dev/null 2>&1; then
  echo "dev-tools supports Debian/Ubuntu-based containers only." >&2
  exit 1
fi
codex_version="${CODEXVERSION:-0.173.0}"
if [[ ! "$codex_version" =~ ^([0-9]+\.[0-9]+\.[0-9]+|latest)$ ]]; then
  echo "codexVersion must be an exact x.y.z version or latest." >&2
  exit 1
fi
packages=(ca-certificates curl git openssh-client ripgrep jq less procps nodejs npm)
case "${INSTALLPOSTGRESQLCLIENT:-false}" in
  true) packages+=(postgresql-client) ;;
  false) ;;
  *) echo "installPostgresqlClient must be true or false." >&2; exit 1 ;;
esac
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends "${packages[@]}"
rm -rf /var/lib/apt/lists/*
npm install -g "@openai/codex@${codex_version}"
codex --version
