#!/usr/bin/env bash
# Measures the TOON reader on the shapes of reader_bench.blood, in release. Run from anywhere in the repository
# with Blood and Clang on PATH. Results go to bench/decode/out/, which is not committed.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
out="$root/bench/decode/out"
mkdir -p "$out"
environment=$(bench/datasets/env.sh)

cp -R core json toon bench/decode package.lock "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "decode"]\n}\n' "$toolchain" > "$work/workspace.blood"

cd "$work"
blood pkg fetch
{
    echo "$environment"
    echo
    blood bench decode --samples 30
} | tee "$out/record.txt"
blood --json bench decode --samples 30 > "$out/bench.json"
