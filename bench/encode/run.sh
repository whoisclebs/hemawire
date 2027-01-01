#!/usr/bin/env bash
# Writer cost by input shape and size (E4). Run from anywhere in the repository with Blood and Clang on PATH.
#   bench/encode/run.sh [OUT_DIR]   records to OUT_DIR (default bench/encode/out)
# RUNS (default 3) repeats the whole set. SAMPLES (default 30) is per benchmark.
# Only a release build is timed, and every input is built in memory before its loop.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
out=$(realpath -m "${1:-$root/bench/encode/out}")
mkdir -p "$out"
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core toon bench/encode package.lock "$work/"
rm -rf "$work/encode/out" "$work/encode/results"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "toon", "encode"]\n}\n' "$toolchain" >"$work/workspace.blood"

# env.sh asks git for the commit, so it runs in the repository.
{
    bench/encode/env.sh
    echo "runs: ${RUNS:-3}, samples: ${SAMPLES:-30}"
} >"$out/env.txt"

cd "$work"
blood pkg fetch
blood check
blood run --release hemawire_encode_bench.main >"$out/sizes.tsv"
for run in $(seq 1 "${RUNS:-3}"); do
    blood --json bench --samples "${SAMPLES:-30}" encode >"$out/bench-$run.json"
done
cat "$out/env.txt"
