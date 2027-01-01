#!/usr/bin/env bash
# Generated inputs against the limits and diagnostics of the TOON reader (R4). Run from anywhere in the
# repository with Blood and Clang on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
# A throwaway workspace: `qa/read_properties` is not a member of the repository workspace.
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon qa/read_properties package.lock "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "read_properties"]\n}\n' "$toolchain" > "$work/workspace.blood"

cd "$work"
blood pkg fetch
blood check
blood test read_properties --engine native
