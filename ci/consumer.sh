#!/usr/bin/env bash
# Check the README snippets against this commit, outside the workspace. The translated READMEs and the
# drafts in docs/launch may only show code that the English README also shows, so this covers them too.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
revision=$(git rev-parse HEAD)
project=$(mktemp -d)
trap 'rm -rf -- "$project"' EXIT
cd "$project"
export BLOOD_PKG_ALLOW_LOCAL=1

node - "$root" <<'JS'
const fs = require('node:fs')
const root = process.argv[2]
const blocks = (file) =>
  [...fs.readFileSync(`${root}/${file}`, 'utf8').matchAll(/^```(blood|sh|json|toon)\n([\s\S]*?)\n```$/gm)].map((m) => m[0])
const english = blocks('README.md')
const fail = (message) => {
  console.error(message)
  process.exit(1)
}
for (const file of ['README.pt-BR.md', 'README.es.md']) {
  if (blocks(file).join('\n') !== english.join('\n')) fail(`${file}: code blocks differ from README.md`)
}
for (const name of fs.readdirSync(`${root}/docs/launch`)) {
  for (const block of blocks(`docs/launch/${name}`)) {
    if (!english.includes(block)) fail(`docs/launch/${name}: code block is not in README.md:\n${block}`)
  }
}
JS

read_blood_block() {
    awk -v marker="<!-- $1 -->" '
        $0 == marker { marked=1; next }
        marked && /^```blood$/ { code=1; next }
        code && /^```$/ { exit }
        code { print }' "$root/README.md"
}

read_blood_block manifest | sed \
    -e "s|https://github.com/whoisclebs/hemawire.git|file://$root|" \
    -e "s/\(rev\|tag\): \"[^\"]*\"/rev: \"$revision\"/" > package.blood
grep -Fq "file://$root" package.blood
grep -Fq "$revision" package.blood
read_blood_block demo > main.blood
test -s main.blood
blood pkg lock
blood check --frozen
blood test --frozen
