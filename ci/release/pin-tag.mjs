// Point the READMEs, the quickstart and the consumer applications at a release tag, and drop the "no release yet"
// wording. Run it from the repository root just before the release:
//
//   node ci/release/pin-tag.mjs v0.1.0
//
// It changes files only. It fails, and writes nothing, when a text it expects is missing.
import fs from 'node:fs'

const tag = process.argv[2]
if (!/^v\d+\.\d+\.\d+$/.test(tag ?? '')) {
  console.error('usage: node ci/release/pin-tag.mjs vX.Y.Z')
  process.exit(2)
}

const pinned = [
  'README.md',
  'README.pt-BR.md',
  'README.es.md',
  'docs/quickstart/README.md',
  'examples/consumer/json-and-toon/package.blood',
  'examples/consumer/json-only/package.blood',
  'examples/consumer/toon-only/package.blood',
]
const prose = [
  ['README.md', /pre-1\.0 and has no release yet\./, 'pre-1.0.'],
  ['README.md', /All three packages come from the same commit\./, 'All three packages come from the same release.'],
  ['README.pt-BR.md', /em pré-1\.0 e ainda não tem release\./, 'em pré-1.0.'],
  ['README.pt-BR.md', /Os três pacotes vêm do mesmo commit\./, 'Os três pacotes vêm da mesma release.'],
  ['README.es.md', /en pre-1\.0 y todavía no tiene ninguna versión publicada\./, 'en pre-1.0.'],
  ['README.es.md', /Los tres paquetes vienen del mismo commit\./, 'Los tres paquetes vienen de la misma versión.'],
  ['docs/quickstart/README.md', /\| Git dependency pinned to a commit, `rev: "[0-9a-f]+"` \|/, `| Git dependency on the release tag, \`tag: "${tag}"\` |`],
  ['docs/quickstart/README.md', /\| Git tag or package registry \| Not available, there is no release yet \|/, '| Package registry | Blood has no central registry |'],
  ['docs/quickstart/README.pt-BR.md', /fixada em um commit\n\(`[0-9a-f]+`\)/, `na tag da release\n(\`${tag}\`)`],
  ['docs/quickstart/README.pt-BR.md', / Ainda não há release\./, ''],
  ['docs/demo/README.md', /pinned to one commit\./, 'pinned to one release tag.'],
  ['docs/demo/README.md', /The lock file records the exact commit\./, 'The lock file records the exact commit of the tag.'],
  ['docs/demo/README.md', /HemaWire has no release yet\. Do not present it as stable/, 'HemaWire is pre-1.0. Do not present it as stable'],
]

const files = new Map()
const read = (file) => files.get(file) ?? fs.readFileSync(file, 'utf8')
const replace = (file, pattern, text) => {
  const before = read(file)
  if (!pattern.test(before)) {
    console.error(`${file}: nothing matches ${pattern}`)
    process.exit(1)
  }
  files.set(file, before.replace(pattern, () => text))
}
// Prose first: one pattern still reads the commit that the pins below replace.
for (const [file, pattern, text] of prose) replace(file, pattern, text)
for (const file of pinned) replace(file, /rev: "[0-9a-f]{40,64}"/g, `tag: "${tag}"`)
for (const [file, text] of files) fs.writeFileSync(file, text)
console.log(`pinned ${tag} in ${files.size} files`)
