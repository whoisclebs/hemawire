// The criteria of gate A4 (docs/gates/03.md), checked over the reports that run.sh leaves in build/conformance.
import assert from 'node:assert/strict'
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'

const out = 'build/conformance'
const read = path => readFileSync(path, 'utf8')
const json = JSON.parse(read(`${out}/json.json`))
const toon = JSON.parse(read(`${out}/toon.json`))

// The runner exits 0 with pending cases, so every count is pinned here.
const wanted = {
    toon: { encode: 160, 'decode-value': 246, 'decode-error': 158 },
    json: { accept: 95, reject: 188, 'implementation-defined': 35 },
}
const counts = []
for (const [format, report] of [['toon', toon], ['json', json]]) {
    assert.equal(report.complete, true, `${format}: a case did not run`)
    assert.equal(report.totals.failed, 0, `${format}: a case failed`)
    assert.equal(report.totals.pending, 0, `${format}: a case is pending`)
    for (const [direction, expected] of Object.entries(wanted[format])) {
        const found = report.directions.find(entry => entry.direction === direction)
        assert.ok(found, `${format} ${direction}: missing`)
        const decided = direction === 'implementation-defined' ? found.counts.informational : found.counts.passed
        assert.equal(decided, expected, `${format} ${direction}`)
        counts.push([format.toUpperCase(), direction, decided])
    }
}

const log = read(`${out}/differential.log`)
const added = JSON.parse(log.match(/^HemaWire: (.*)$/m)[1])
assert.deepEqual([added.failed, added.known_failures, added.pending], [0, 0, 0], 'added TOON cases')

// Every requirement names tests that exist. A deliberate deviation has to be listed here to be accepted.
const exceptions = ['E12']
const caseIds = JSON.parse(read('qa/differential/cases/toon-4.4.json')).map(test => test.id)
const checklists = [
    { path: 'qa/checklists/toon-4.4-conformance.md', ids: [...range('E', 15), ...range('D', 13)] },
    { path: 'qa/gates/conformance/rfc8259.md', ids: range('J', 9) },
]

function range(prefix, last) {
    return Array.from({ length: last }, (_, index) => `${prefix}${index + 1}`)
}

const requirements = []
for (const { path, ids } of checklists) {
    const rows = read(path).split('\n').filter(line => /^\| [EDJ]\d+ \|/.test(line))
        .map(line => line.split(/(?<!\\)\|/).slice(1, -1).map(cell => cell.trim()))
    assert.deepEqual(rows.map(row => row[0]), ids, `${path}: a requirement is missing or repeated`)
    for (const [id, requirement, status, tests] of rows) {
        const plain = status.replaceAll('*', '')
        if (exceptions.includes(id)) assert.equal(plain, 'exception', `${id}: update the exception list`)
        else assert.equal(plain, 'pass', `${id}: ${requirement}`)
        let checks = 0
        for (const [, name] of tests.matchAll(/`([ED]\d{2}-[^`]*)`/g)) {
            const pattern = new RegExp(`^${name.replaceAll('*', '.*')}$`)
            assert.ok(caseIds.some(caseId => pattern.test(caseId)), `${id}: no added case ${name}`)
            checks += 1
        }
        // [file](link) "test name" "another name of the same file"
        for (const [, link, names] of tests.matchAll(/\]\(([^)]+\.blood)\)((?: "[^"]+",?)+)/g)) {
            const source = read(join(dirname(path), link))
            for (const [, name] of names.matchAll(/"([^"]+)"/g)) {
                assert.ok(source.includes(`test "${name.replace(/\.\.\.$/, '')}`), `${id}: no test "${name}" in ${link}`)
                checks += 1
            }
        }
        // D13 is a documentation requirement.
        assert.ok(checks > 0 || id === 'D13', `${id}: no test is named`)
        requirements.push([id, plain])
    }
}

const informational = json.cases.filter(test => test.direction === 'implementation-defined')
const documented = read('qa/json/report.md')
for (const test of informational) {
    const name = test.id.split('/').pop()
    assert.ok(documented.includes(name), `${name} is not documented in qa/json/report.md`)
}
const accepted = informational.filter(test => test.observed === 'accept').length

const { COMMIT, DIRTY, BLOOD, CLANG, STARTED } = process.env
const report = `# Conformance report

- Commit: \`${COMMIT}\`${DIRTY ? ' (with uncommitted changes)' : ''}
- Versions: ${BLOOD}; ${CLANG}; Node ${process.version}; TOON suite \`${toon.revision}\`; JSONTestSuite \`${json.revision}\`
- Duration: ${Math.round(Date.now() / 1000) - Number(STARTED)} s

| Suite | Direction | Cases with the expected decision |
| --- | --- | ---: |
${counts.map(([suite, direction, count]) => `| ${suite} | ${direction} | ${count} |`).join('\n')}
| TOON, added cases | | ${added.passed} |

The ${informational.length} \`i_\` files have no required decision: ${accepted} are accepted and ${informational.length - accepted} rejected, listed
one by one in qa/json/report.md.

Requirements: ${requirements.filter(([, status]) => status === 'pass').length} of ${requirements.length} met. Deliberate exception, not met: ${exceptions.join(', ')}. HemaWire does not claim full
TOON conformance while it stands.
`
writeFileSync(`${out}/report.md`, report)
console.log(report)
