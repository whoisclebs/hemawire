#!/usr/bin/env bash
# Cross-format tests (Q2). Run from anywhere in the repository with Blood and Clang on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
sha256sum --check --quiet qa/golden/SHA256SUMS
# A throwaway workspace: `qa/cross` is not a member of the repository workspace.
# It is left in the temporary directory, where it can be inspected after a failure.
work=$(mktemp -d)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon qa/cross package.lock "$work/"
# The expectations keep their repository paths, relative to the workspace.
mkdir -p "$work/examples" "$work/qa"
cp -R examples/fixtures "$work/examples/"
cp -R qa/golden "$work/qa/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "cross"]\n}\n' "$toolchain" > "$work/workspace.blood"

cd "$work"
blood pkg fetch
blood check
blood test cross
blood test cross --engine native
