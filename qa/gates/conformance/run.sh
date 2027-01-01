#!/usr/bin/env bash
# Gate A4: the JSON and TOON conformance matrix. Run from a clean checkout with Blood, Clang, Git and Node on
# PATH and network access. Writes build/conformance/report.md and fails when a criterion is not met.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
started=$(date +%s)
commit=$(git rev-parse HEAD)
dirty=$(git status --porcelain)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
[[ "$(blood --version)" == "blood $toolchain "* ]] || { echo "expected Blood $toolchain" >&2; exit 1; }
out="$root/build/conformance"
rm -rf -- "$out"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

echo "== package tests, which the checklists cite"
blood pkg fetch
blood test --frozen

echo "== adapter over the real codecs, and the fixture runner"
mkdir "$work/build"
cp -R core json toon qa/gates/contracts/adapter "$work/build/"
cp package.lock "$work/build/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "adapter"]\n}\n' \
    "$toolchain" > "$work/build/workspace.blood"
(cd "$work/build" && blood pkg fetch && blood build gate_adapter.main -o "$work/adapter.bin")
(cd qa/runner && blood build runner.main -o "$work/runner" --frozen)
qa/corpus/fetch.sh
for format in json toon; do
    "$work/runner" --format "$format" --inventory "$root/qa/inventory/$format.json" \
        --corpus "$root/build/corpus/$format" --adapter "$work/adapter.bin" --work "$work/cases-$format" \
        --report "$out/$format.json" --commit "$commit" --blood "$toolchain"
done

echo "== added TOON cases"
qa/differential/run.sh | tee "$out/differential.log"

echo "== criteria"
COMMIT="$commit" DIRTY="$dirty" BLOOD="$(blood --version)" CLANG="$(clang --version | head -n 1)" \
    STARTED="$started" node qa/gates/conformance/check.mjs
