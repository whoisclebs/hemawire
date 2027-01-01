#!/usr/bin/env bash
# Gate A5, what no earlier check covers: the reports of the typed calls seen from another package, and both
# adapters' typed calls in Wasm. Run from anywhere in the repository with Blood, Clang, wasm-ld and Node on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon package.lock qa/gates/rc/checks qa/gates/rc/wasm "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "checks", "wasm"]\n}\n' \
    "$toolchain" > "$work/workspace.blood"
cd "$work"
blood pkg fetch
blood check
blood lint

echo '== error reports'
blood test checks
blood test checks --engine native

echo '== typed JSON and TOON in Wasm, with no host imports'
blood build rc_wasm.main --target wasm32-unknown -o smoke.wasm
node <<'JS'
const fs = require('node:fs')
const assert = require('node:assert/strict')
const wasm = new WebAssembly.Module(fs.readFileSync('smoke.wasm'))
assert.deepEqual(WebAssembly.Module.imports(wasm), [])
const { exports: app } = new WebAssembly.Instance(wasm)
app.__wasm_call_ctors()
assert.equal(app.main(), 0)
console.log('ok: typed decode, encode and a positioned error in Wasm')
JS
