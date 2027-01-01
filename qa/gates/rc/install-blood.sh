#!/usr/bin/env bash
# The pinned compiler for the hosts that ci/install-blood.sh does not cover. Used by the candidate workflow.
set -euo pipefail

case "$(uname -s)-$(uname -m)" in
    Linux-aarch64) host=linux-arm64 sum=db755c912a1de54152ba1cb7bebcc0cf7266356416df4f29e650df3bae96a387 ;;
    Darwin-arm64) host=macos-arm64 sum=302e8fa1c7cdf15822870f8c4577eb7fd1f4796f06beedba6f545f2ac55007ed ;;
    *) echo "no pinned archive for $(uname -sm)" >&2; exit 1 ;;
esac
version=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
[[ "$version" == 0.0.30 ]] || { echo "update the checksums in $0 for Blood $version" >&2; exit 1; }
archive="blood-$version-$host.tar.gz"
dest="${RUNNER_TEMP:?}/blood-$version"
mkdir -p "$dest"
curl -fsSL --retry 3 "https://github.com/anomalyco/blood/releases/download/v$version/$archive" -o "$dest/$archive"
echo "$sum  $dest/$archive" | shasum -a 256 -c -
tar -xzf "$dest/$archive" -C "$dest"
"$dest/blood" --version
echo "$dest" >> "${GITHUB_PATH:?}"
