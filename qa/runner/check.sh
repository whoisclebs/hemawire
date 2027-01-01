#!/usr/bin/env bash
# Test the runner, prove that it fails on wrong adapters, then report on the
# pinned suites. Run with Blood, Clang, Git and Node on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root/qa/runner"

blood check --frozen
blood lint --frozen
blood test --frozen
mkdir -p build
blood build runner.main -o build/runner --frozen
blood build runner.mock.main -o build/mock --frozen

selftest="$root/qa/corpus/selftest"
# run_selftest <format> <mode> <wanted exit code> [runner options]
run_selftest() {
    local code=0
    build/runner --format "$1" --inventory "$selftest/$1.json" --corpus "$selftest/$1" \
        --adapter build/mock --adapter-arg "$2" --report "build/selftest-$1-$2.json" "${@:4}" || code=$?
    if [[ $code -ne $3 ]]; then
        echo "selftest $1 $2: exit $code, wanted $3" >&2
        exit 1
    fi
    echo "selftest $1 $2: exit $code as wanted"
}
for format in toon json; do
    run_selftest "$format" good 0
    run_selftest "$format" bad 1 2>/dev/null
    run_selftest "$format" crash 1 2>/dev/null
done
run_selftest json hang 1 --timeout-ms 200 2>build/hang.log
grep -q 'time limit' build/hang.log
run_selftest json unsupported 0
grep -q '"pending":4' build/selftest-json-unsupported.json

"$root/qa/corpus/fetch.sh"
node "$root/qa/inventory/generate.mjs" --check \
    --toon-repo "$root/build/corpus/toon" --json-repo "$root/build/corpus/json"

# No codec is wired in yet, so every case is pending. Real adapters replace this.
commit=$(git -C "$root" rev-parse HEAD)
toolchain=$(blood --version | awk '{ print $2 }')
for format in toon json; do
    build/runner --format "$format" --inventory "$root/qa/inventory/$format.json" \
        --corpus "$root/build/corpus/$format" --report "build/report-$format.json" \
        --commit "$commit" --blood "$toolchain"
done
