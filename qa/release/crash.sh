#!/usr/bin/env bash
# A crash must never satisfy an expected error. Runs the pinned suites of a checkout against adapters that only
# end abnormally, and requires that no case passes. An adapter that refuses every input is the positive control.
# Usage: qa/release/crash.sh <checkout>, with Blood, Clang, Git and Node on PATH and network access.
set -euo pipefail

root=$(cd "${1:?usage: qa/release/crash.sh <checkout>}" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$root"
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
[[ -d build/corpus/toon && -d build/corpus/json ]] || qa/corpus/fetch.sh
(cd qa/runner && blood build runner.main -o "$work/runner" --frozen)

probe() { # <name> <shell line>
    printf '#!/usr/bin/env bash\n%s\n' "$2" >"$work/$1"
    chmod +x "$work/$1"
}
probe refuse 'exit 3'
probe error 'exit 1'
probe trap 'exit 101'
probe segfault 'kill -SEGV $$'
probe killed 'kill -KILL $$'
probe hang 'exec sleep 5'

for name in refuse error trap segfault killed hang; do
    for format in toon json; do
        code=0
        "$work/runner" --format "$format" --inventory "$root/qa/inventory/$format.json" \
            --corpus "$root/build/corpus/$format" --adapter "$work/$name" --work "$work/cases-$name-$format" \
            --report "$work/$name-$format.json" --commit probe --blood "$toolchain" --timeout-ms 100 \
            >"$work/$name-$format.log" 2>&1 || code=$?
        # 1 means that cases failed. Anything else means the probe itself did not run.
        [[ $code == 1 ]] || { echo "$name $format: runner exit $code" >&2; tail -n 20 "$work/$name-$format.log" >&2; exit 1; }
    done
done
node "$here/crash.mjs" "$work" "$root/qa/differential/cases/toon-4.4.json"
