#!/usr/bin/env bash
# The conversion workflow of examples/convert, run and compared with what it documents.
# Needs Blood, Clang, Git, Node and network access (for the pinned corpus).
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

echo '== the example prints what is committed'
blood pkg fetch
blood run convert_demo.main --frozen | diff - examples/convert/expected-output.txt

echo '== the README shows only text the example prints'
node <<'JS'
const fs = require('node:fs')
const readme = fs.readFileSync('examples/convert/README.md', 'utf8')
const output = fs.readFileSync('examples/convert/expected-output.txt', 'utf8')
const blocks = [...readme.matchAll(/^```(?:json|toon|text)\n([\s\S]*?\n)```$/gm)]
if (blocks.length === 0) throw new Error('no examples in the README')
for (const [, block] of blocks) {
  if (!output.includes(block)) throw new Error(`not in expected-output.txt:\n${block}`)
}
console.log(`ok: ${blocks.length} blocks`)
JS

echo '== round trips over both suites and generated trees'
qa/corpus/fetch.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
mkdir "$work/examples"
cp -R core json toon package.lock "$work/"
cp -R examples/convert "$work/examples/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "examples/convert"]\n}\n' \
    "$toolchain" > "$work/workspace.blood"
node qa/transcode/generate.mjs "$root/build/corpus" "$work/examples/convert/sweep_tests.blood"
cd "$work"
blood pkg fetch
blood test examples/convert --engine native
