#!/usr/bin/env bash
# Linux x86-64 runner. Install only the compiler pinned in this checkout.
set -euo pipefail

version=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
archive="blood-$version-linux-x86_64.tar.gz"
dest="${RUNNER_TEMP:?}/blood-$version"
mkdir -p "$dest"
curl -fsSL --retry 3 "https://github.com/anomalyco/blood/releases/download/v$version/$archive" -o "$dest/$archive"
(cd "$dest" && sha256sum -c -) < ci/blood.sha256
tar -xzf "$dest/$archive" -C "$dest"
"$dest/blood" --version
echo "$dest" >> "${GITHUB_PATH:?}"
