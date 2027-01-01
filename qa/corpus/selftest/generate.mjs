// Rewrites the inventories of the self-test corpus after a fixture changes.
//   node qa/corpus/selftest/generate.mjs
import { createHash } from 'node:crypto'
import { readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = fileURLToPath(new URL('.', import.meta.url))
const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex')
const write = (name, value) => writeFileSync(join(here, name), `${JSON.stringify(value, null, 2)}\n`)
const source = { repository: 'self-test', revision: 'local' }

const files = []
const toonCases = []
for (const direction of ['decode', 'encode']) {
  const path = `tests/fixtures/${direction}/smoke.json`
  const bytes = readFileSync(join(here, 'toon', path))
  files.push({ path, sha256: sha256(bytes) })
  JSON.parse(bytes).tests.forEach((_, index) => toonCases.push({ id: `${path}#${index}` }))
}
write('toon.json', { source: { ...source, specVersion: '4.4' }, files, cases: toonCases })

const classes = { y: 'accept', n: 'reject', i: 'implementation-defined' }
const jsonCases = readdirSync(join(here, 'json/test_parsing')).sort().map((name) => ({
  id: `test_parsing/${name}`,
  expect: classes[name[0]],
  sha256: sha256(readFileSync(join(here, 'json/test_parsing', name))),
}))
write('json.json', { source, cases: jsonCases })
