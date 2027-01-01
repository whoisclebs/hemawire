// Builds the case inventory of the pinned TOON and JSON reference suites.
// It lists cases. It never runs a codec, so every case is written as pending.
//
//   node qa/inventory/generate.mjs           rewrite toon.json and json.json
//   node qa/inventory/generate.mjs --check   fail if the committed files differ
//
// --toon-repo DIR and --json-repo DIR read existing clones and need no network.
// Files are read from the git object database at the pinned revision, so local
// edits and line-ending conversion in a working tree cannot change the result.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

const here = fileURLToPath(new URL('.', import.meta.url))
const sources = JSON.parse(readFileSync(join(here, 'sources.json'), 'utf8'))
const { values: options } = parseArgs({
  options: {
    check: { type: 'boolean', default: false },
    'toon-repo': { type: 'string' },
    'json-repo': { type: 'string' },
  },
})

const git = (repo, ...args) =>
  execFileSync('git', ['-C', repo, ...args], { maxBuffer: 64 * 1024 * 1024 })
const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex')
const blob = (repo, revision, path) => git(repo, 'cat-file', 'blob', `${revision}:${path}`)

// Byte order of the path, independent of locale and of directory listing order.
const byBytes = (a, b) => Buffer.compare(Buffer.from(a), Buffer.from(b))
const list = (repo, revision, path) =>
  git(repo, 'ls-tree', '-r', '-z', '--name-only', revision, '--', `${path}/`)
    .toString('utf8')
    .split('\0')
    .filter(Boolean)
    .sort(byBytes)

function expect(actual, wanted, label) {
  if (actual !== wanted) throw new Error(`${label}: expected ${wanted}, found ${actual}`)
}

function fetchPinned(source, scratch, name) {
  const repo = join(scratch, name)
  execFileSync('git', ['init', '-q', repo])
  git(repo, 'fetch', '-q', '--depth', '1', source.repository, source.revision)
  if (source.tag) {
    const ref = `refs/tags/${source.tag}`
    const remote = git(repo, 'ls-remote', source.repository, ref, `${ref}^{}`).toString().trim()
    // An annotated tag adds a peeled `^{}` line, listed last, that names the commit.
    expect(remote.split('\n').at(-1).split('\t')[0], source.revision, `${name} tag ${source.tag}`)
  }
  return repo
}

function license(repo, source) {
  const bytes = blob(repo, source.revision, source.license.file)
  const text = bytes.toString('utf8')
  if (!text.startsWith('MIT License') || !text.includes(source.license.copyright)) {
    throw new Error(`${source.repository}: ${source.license.file} no longer matches sources.json`)
  }
  return { ...source.license, sha256: sha256(bytes) }
}

function header(repo, source) {
  const { repository, revision, tag, path } = source
  return { repository, revision, tag, path, license: license(repo, source) }
}

function toonInventory(repo) {
  const source = sources.toon
  const files = []
  const cases = []
  const counts = { files: 0, encode: 0, decode: 0, decodeValues: 0, decodeErrors: 0 }
  for (const path of list(repo, source.revision, source.path)) {
    const bytes = blob(repo, source.revision, path)
    const fixture = JSON.parse(bytes.toString('utf8'))
    const direction = path.split('/').at(-2)
    expect(fixture.category, direction, `${path} category`)
    files.push({ path, sha256: sha256(bytes), cases: fixture.tests.length })
    counts.files += 1
    fixture.tests.forEach((test, index) => {
      // A case newer than the targeted spec would have to be skipped, not counted.
      const [major, minor] = (test.minSpecVersion ?? fixture.version).split('.').map(Number)
      const [targetMajor, targetMinor] = source.specVersion.split('.').map(Number)
      if (major > targetMajor || (major === targetMajor && minor > targetMinor)) {
        throw new Error(`${path}#${index} needs a spec newer than ${source.specVersion}`)
      }
      const expectsError = test.shouldError === true
      counts[direction] += 1
      if (direction === 'decode') counts[expectsError ? 'decodeErrors' : 'decodeValues'] += 1
      else if (expectsError) throw new Error(`${path}#${index}: unexpected encode error case`)
      cases.push({
        id: `${path}#${index}`,
        direction,
        expect: expectsError ? 'error' : 'output',
        options: test.options ?? {},
        minSpecVersion: test.minSpecVersion ?? fixture.version,
        specSection: test.specSection ?? null,
        status: 'pending',
      })
    })
  }
  for (const [key, wanted] of Object.entries(source.expected)) expect(counts[key], wanted, `toon ${key}`)
  return {
    format: 'toon',
    source: { ...header(repo, source), specVersion: source.specVersion, specStatus: source.specStatus },
    counts,
    files,
    cases,
  }
}

function jsonInventory(repo) {
  const source = sources.json
  const classes = { y: 'accept', n: 'reject', i: 'implementation-defined' }
  const counts = { files: 0, y: 0, n: 0, i: 0 }
  const cases = list(repo, source.revision, source.path).map((path) => {
    const prefix = path.slice(source.path.length + 1).match(/^([yni])_.*\.json$/)?.[1]
    if (!prefix) throw new Error(`${path}: not a y_, n_ or i_ case`)
    const bytes = blob(repo, source.revision, path)
    counts.files += 1
    counts[prefix] += 1
    // `bytes` and `sha256` describe the raw input, which need not be valid UTF-8.
    return { id: path, expect: classes[prefix], bytes: bytes.length, sha256: sha256(bytes), status: 'pending' }
  })
  for (const [key, wanted] of Object.entries(source.expected)) expect(counts[key], wanted, `json ${key}`)
  return { format: 'json', source: { ...header(repo, source), rfc: source.rfc }, counts, cases }
}

// One array element per line keeps a change of pinned revision reviewable.
function render(inventory) {
  const fields = Object.entries(inventory).map(([key, value]) => {
    const body = Array.isArray(value)
      ? `[\n${value.map((item) => `    ${JSON.stringify(item)}`).join(',\n')}\n  ]`
      : JSON.stringify(value)
    return `  ${JSON.stringify(key)}: ${body}`
  })
  return `{\n${fields.join(',\n')}\n}\n`
}

const scratch = mkdtempSync(join(tmpdir(), 'hemawire-inventory-'))
try {
  const toonRepo = options['toon-repo'] ?? fetchPinned(sources.toon, scratch, 'toon')
  const jsonRepo = options['json-repo'] ?? fetchPinned(sources.json, scratch, 'json')
  const outputs = { 'toon.json': toonInventory(toonRepo), 'json.json': jsonInventory(jsonRepo) }
  for (const [name, inventory] of Object.entries(outputs)) {
    const text = render(inventory)
    const target = join(here, name)
    if (!options.check) writeFileSync(target, text)
    else if (readFileSync(target, 'utf8') !== text) {
      throw new Error(`${name} is stale. Run node qa/inventory/generate.mjs and review the diff.`)
    }
    console.log(`${options.check ? 'verified' : 'wrote'} ${name} ${JSON.stringify(inventory.counts)}`)
  }
} finally {
  rmSync(scratch, { recursive: true, force: true })
}
