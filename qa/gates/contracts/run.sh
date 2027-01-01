#!/usr/bin/env bash
# Gate A2: the contracts between the packages. Run with Blood, Clang, Git and Node
# on PATH and network access. The install check reads the committed HEAD.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
gate="$root/qa/gates/contracts"
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

# workspace <directory> <member>...: copies of the named packages and nothing else.
workspace() {
    local dir=$1 list=""
    shift
    mkdir -p "$dir"
    for member in "$@"; do
        if [[ -d "$root/$member" ]]; then cp -R "$root/$member" "$dir/"; else cp -R "$gate/$member" "$dir/"; fi
        list+="\"$member\", "
    done
    printf 'Workspace {\n    toolchain: "%s"\n    members: [%s]\n}\n' "$toolchain" "${list%, }" > "$dir/workspace.blood"
    cp "$root/package.lock" "$dir/"
}

echo "== dependency graph"
blood pkg fetch
# The exact edges of docs/architecture/contracts.md. A new edge or a cycle fails here.
diff <(blood pkg graph --frozen) - <<'GRAPH'
convert_demo (examples/convert): hemawire, hemawire_json, hemawire_toon
custom_format (examples/custom_format): hemawire
custom_type (examples/custom_type): hemawire, hemawire_json, hemawire_toon
hemawire (core)
hemawire_json (json): hemawire
hemawire_toon (toon): hemawire, toon
orders (examples): hemawire
orders_demo (examples/orders): hemawire, hemawire_json, hemawire_toon
GRAPH
for member in core json toon; do
    grep -Eq '^[[:space:]]*caps: \[\]$' "$member/package.blood" || { echo "$member must declare caps: []" >&2; exit 1; }
done

# Each package compiles and passes its tests with only the packages it declares.
for set in "core" "core json" "core toon"; do
    echo "== isolated: $set"
    # shellcheck disable=SC2086
    workspace "$work/${set// /-}" $set
    (cd "$work/${set// /-}" && blood pkg fetch && blood check && blood test)
done

echo "== manual consumer and JSON adapter"
workspace "$work/all" core json toon consumer adapter
(
    cd "$work/all"
    blood pkg fetch
    blood check
    blood lint
    blood test consumer
    blood test consumer --engine native
    blood build gate_adapter.main -o "$work/adapter.bin"
)

echo "== the same consumer, with the packages fetched from this commit"
revision=$(git rev-parse HEAD)
mkdir "$work/installed"
cp "$gate"/consumer/order*.blood "$work/installed/"
{
    printf 'Package {\n    name: "gate_consumer"\n    caps: []\n    deps: [\n'
    for pair in hemawire:core hemawire_json:json hemawire_toon:toon; do
        printf '        Dep { name: "%s", source: .Git { url: "file://%s", rev: "%s", path: "%s" } },\n' \
            "${pair%:*}" "$root" "$revision" "${pair#*:}"
    done
    printf '    ]\n}\n'
} > "$work/installed/package.blood"
(cd "$work/installed" && export BLOOD_PKG_ALLOW_LOCAL=1 && blood pkg lock && blood check --frozen && blood test --frozen)

echo "== fixture runner against the real codecs"
(cd qa/runner && blood build runner.main -o "$work/runner" --frozen)
qa/corpus/fetch.sh
mkdir -p build
for format in json toon; do
    "$work/runner" --format "$format" --inventory "$root/qa/inventory/$format.json" \
        --corpus "$root/build/corpus/$format" --adapter "$work/adapter.bin" --work "$work/cases-$format" \
        --report "$root/build/gate-01-$format.json" --commit "$revision" --blood "$toolchain"
done
# The runner exits 0 with pending cases, so read the reports.
node - <<'JS'
const assert = require('node:assert/strict')
const fs = require('node:fs')
const read = format => JSON.parse(fs.readFileSync(`build/gate-01-${format}.json`, 'utf8'))
const json = read('json')
assert.equal(json.complete, true, 'every JSON case must run')
assert.equal(json.totals.failed, 0)
assert.ok(json.totals.passed > 0)
const toon = read('toon')
assert.equal(toon.complete, true, 'every TOON case must run')
assert.equal(toon.totals.failed, 0, 'a case differs from the TOON suite')
assert.ok(toon.totals.passed > 0)
console.log(`JSON: ${JSON.stringify(json.totals)}`)
console.log(`TOON: ${JSON.stringify(toon.totals)}`)
JS

# bench/datasets is its own workspace, so no other check compiles it.
echo "== benchmark datasets"
(cd bench/datasets && blood check --frozen && blood test --frozen)
echo "gate A2 passed"
