// Reads the reports of crash.sh and runs the added TOON cases through each probe.
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'

const [work, casesFile] = process.argv.slice(2)
const report = (name, format) => JSON.parse(readFileSync(join(work, `${name}-${format}.json`), 'utf8'))
const errorDirections = { toon: 'decode-error', json: 'reject' }

for (const format of ['toon', 'json']) {
    const control = report('refuse', format).directions.find(d => d.direction === errorDirections[format])
    assert.ok(control.counts.passed > 0 && control.counts.failed === 0, `${format}: the positive control failed`)
    console.log(`control ${format}: ${control.counts.passed} expected errors pass when the adapter refuses`)
    for (const name of ['error', 'trap', 'segfault', 'killed', 'hang']) {
        const { totals, cases } = report(name, format)
        const ran = cases.filter(c => c.status !== 'pending')
        assert.ok(ran.length > 0)
        assert.equal(totals.passed, 0, `${name} ${format}: a crash passed a case`)
        assert.equal(totals.pending, 0, `${name} ${format}: a case did not run`)
        assert.equal(totals.failed, cases.length, `${name} ${format}: a crash was not counted as a failure`)
        console.log(`${name} ${format}: 0 passed, ${totals.failed} failed`)
    }
}

// The added cases use their own comparison (qa/differential/compare.mjs), which treats only exit 3 as an error.
const added = JSON.parse(readFileSync(casesFile, 'utf8')).filter(test => test.error)
assert.ok(added.length > 0)
const source = readFileSync(join(casesFile, '..', '..', 'compare.mjs'), 'utf8')
assert.match(source, /run\.status === 3\) return \{ kind: 'error' \}/)
assert.match(source, /test\.error \? got\.kind === 'error'/)
for (const name of ['error', 'trap', 'segfault', 'killed']) {
    const run = spawnSync(join(work, name))
    assert.notEqual(run.status, 3, `${name} looks like a refusal`)
}
console.log(`added cases: ${added.length} expected errors accept only exit 3`)
