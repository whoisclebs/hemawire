#!/usr/bin/env bash
# Gate A5: every mandatory check, together, on one commit. Clones HEAD into a temporary directory, runs the matrix
# there and writes build/rc/manifest.md. Fails when a check fails or a check changes a tracked file.
# Needs Blood, Clang, wasm-ld, Git and Node on PATH and network access. Nothing is tagged or published.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
commit=$(git -C "$root" rev-parse HEAD)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")
[[ "$(blood --version)" == "blood $toolchain "* ]] || { echo "expected Blood $toolchain" >&2; exit 1; }
out="$root/build/rc"
rm -rf -- "$out"
mkdir -p "$out/logs"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
git clone -q "$root" "$work/candidate"
cd "$work/candidate"
git checkout -q --detach "$commit"

rows=""
failed=0
# run <name> <command>...: one row of the matrix. A failure does not stop the others.
run() {
    local name=$1 started result=pass
    shift
    started=$SECONDS
    echo "== $name: $*"
    if ! "$@" > "$out/logs/$name.log" 2>&1; then
        result=FAIL
        failed=1
        tail -n 40 "$out/logs/$name.log"
    fi
    echo "   $result in $((SECONDS - started)) s"
    rows+="| $name | \`$*\` | $result | $((SECONDS - started)) s |"$'\n'
}

run check ci/check.sh
run readme-install ci/consumer.sh
run toolchain ci/toolchain/verify.sh
run runner qa/runner/check.sh
run contracts qa/gates/contracts/run.sh
run smoke qa/gates/smoke/run.sh
run conformance qa/gates/conformance/run.sh
run cross qa/cross/run.sh
run json qa/json/run.sh
run read-properties qa/read_properties/run.sh
run properties qa/properties/run.sh
run guide docs/guide/run.sh
run apps-candidate examples/consumer/verify.sh HEAD
run apps-pinned examples/consumer/verify.sh
run rc qa/gates/rc/checks.sh

changed=$(git status --porcelain)
[[ -z "$changed" ]] || { failed=1; echo "the checks changed the checkout:"; echo "$changed"; }

{
    echo "# HemaWire release candidate"
    echo
    echo "- Commit: \`$commit\`"
    echo "- Result: $([[ $failed == 0 ]] && echo 'every check passed' || echo 'FAILED')"
    echo "- $(blood --version)"
    echo "- $(clang --version | head -n 1)"
    echo "- Node $(node --version), $(uname -sm)"
    echo
    echo "| Check | Command | Result | Time |"
    echo "| --- | --- | --- | --- |"
    printf '%s' "$rows"
    echo
    # The limitations live in the committed gate document, so the manifest cannot drift from it.
    sed -n '/^## Known limitations$/,/^## /{/^## Known limitations$/p;/^## /!p}' docs/gates/04.md
} > "$out/manifest.md"
cat "$out/manifest.md"
exit "$failed"
