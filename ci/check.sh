#!/usr/bin/env bash
# Run from the repository root with Blood, Clang, wasm-ld and Node on PATH.
set -euo pipefail

# The pinned TOON writer has to be in the cache before any --frozen command.
blood pkg fetch
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --engine native --frozen
blood test --engine vm --seeds 0:100 --frozen
core/derive_schema_check.sh
qa/derive_consumer/run.sh
qa/derive_policy/run.sh
qa/encode_properties/run.sh
examples/custom_format/boundary.sh
qa/derive_diagnostics/run.sh
blood run orders.main --frozen
blood run orders_demo.main --frozen | diff - examples/orders/expected-output.txt
blood run orders.smoke.main --frozen
qa/transcode/run.sh
blood bench --samples 5 --warmup-ms 50 --min-ms 50
mkdir -p build
blood build orders.smoke.main --target wasm32-unknown -o build/smoke.wasm --frozen
node <<'JS'
const fs = require('node:fs')
const assert = require('node:assert/strict')
const wasm = new WebAssembly.Module(fs.readFileSync('build/smoke.wasm'))
assert.deepEqual(WebAssembly.Module.imports(wasm), [])
const { exports: app } = new WebAssembly.Instance(wasm)
app.__wasm_call_ctors()
assert.equal(app.main(), 0)
console.log('Wasm order ID round trip passed without host imports')
JS
