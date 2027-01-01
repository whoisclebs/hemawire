#!/usr/bin/env bash
# Runs the tests behind the guide and checks that the documents only show inputs and outputs they contain.
# Run from anywhere in the repository with Blood, Clang and Node on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

echo '== every json and toon block in the documents is in the tests'
node <<'JS'
const fs = require('node:fs')
const tests = fs.readFileSync('docs/guide/tests/guide_tests.blood', 'utf8')
let checked = 0
for (const dir of ['docs/guide', 'docs/compatibility']) {
  for (const name of fs.readdirSync(dir).filter((n) => n.endsWith('.md'))) {
    const text = fs.readFileSync(`${dir}/${name}`, 'utf8')
    for (const [, block] of text.matchAll(/^```(?:json|toon)\n([\s\S]*?)\n```$/gm)) {
      // A JSON block may show several one-line documents.
      const lines = block.split('\n')
      const wanted = lines.every((l) => l.startsWith('{') || l.startsWith('[{')) ? lines : [block]
      for (const example of wanted) {
        if (!tests.includes(`r#"${example}"#`)) {
          console.error(`${dir}/${name}: not in the tests:\n${example}`)
          process.exit(1)
        }
        checked += 1
      }
    }
  }
}
if (checked === 0) {
  console.error('no examples found')
  process.exit(1)
}
console.log(`ok: ${checked} examples`)
JS

echo '== the tests'
# A throwaway workspace: the guide's package is not a member of the repository workspace.
# It is left in the temporary directory, where it can be inspected after a failure.
work=$(mktemp -d)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
cp -R core json toon package.lock "$work/"
cp -R docs/guide/tests "$work/guide"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "guide"]\n}\n' "$toolchain" > "$work/workspace.blood"
cd "$work"
blood pkg fetch
blood check
blood lint
blood test guide
blood test guide --engine native
