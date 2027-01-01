#!/usr/bin/env bash
# Generative tests of the TOON writer (E4). Run from anywhere in the repository with Blood and Clang on PATH.
# SEEDS=START:COUNT widens the VM sweep.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
# A throwaway workspace: `qa/encode_properties` is not a member of the repository workspace.
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core toon qa/encode_properties package.lock "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "toon", "encode_properties"]\n}\n' "$toolchain" >"$work/workspace.blood"

cd "$work"
blood pkg fetch
blood check
blood test encode_properties --engine vm --seeds "${SEEDS:-0:100}"
blood test encode_properties --engine native
