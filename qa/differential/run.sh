#!/usr/bin/env bash
# Added TOON 4.4 cases and the comparison with the reference. Run with Blood, Clang,
# Git and Node on PATH and network access.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
here="$root/qa/differential"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")

# The codec adapter of the contracts gate, built in a workspace of its own.
mkdir "$work/build"
cp -R "$root/core" "$root/json" "$root/toon" "$root/qa/gates/contracts/adapter" "$work/build/"
cp "$root/package.lock" "$work/build/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "adapter"]\n}\n' \
    "$toolchain" > "$work/build/workspace.blood"
(cd "$work/build" && blood pkg fetch && blood build gate_adapter.main -o "$work/adapter.bin")

# The reference, at the locked version.
cp "$here/package.json" "$here/package-lock.json" "$here/compare.mjs" "$work/"
(cd "$work" && npm ci --ignore-scripts --no-audit --no-fund)

node "$work/compare.mjs" "$work/adapter.bin" "$here/cases/toon-4.4.json" "$work/cases"
