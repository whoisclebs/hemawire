// Runs the added cases through HemaWire and, in the common domain only, through the reference.
// The expected result of a case is written from TOON 4.4. The reference never replaces it.
import { spawnSync } from 'node:child_process'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { decode, encode } from '@toon-format/toon'

const [adapter, casesFile, work] = process.argv.slice(2)
if (!work) throw new Error('usage: compare.mjs <adapter> <cases.json> <work directory>')
mkdirSync(work, { recursive: true })
const delimiters = { comma: ',', tab: '\t', pipe: '|' }

// A double cannot stand for every number: such a case never reaches the reference.
function outsideDoubles(text) {
    for (const [token] of text.matchAll(/-?\d+(\.\d+)?([eE][+-]?\d+)?/g)) {
        const digits = token.split(/[eE]/)[0].replace(/[-.]/g, '').replace(/^0+/, '').replace(/0+$/, '')
        if (Math.abs(Number(token)) > Number.MAX_SAFE_INTEGER || digits.length > 15) return true
    }
    return false
}

function hemawire(test, options) {
    const input = join(work, test.id)
    writeFileSync(input, test.input_hex === undefined ? test.input : Buffer.from(test.input_hex, 'hex'))
    const run = spawnSync(adapter, [`toon-${test.op}`, input, String(options.indent), options.delimiter,
        String(options.strict)], { encoding: 'utf8', timeout: 5000 })
    if (run.status === 0) return { kind: 'ok', output: run.stdout }
    if (run.status === 3) return { kind: 'error' }
    if (run.status === 4) return { kind: 'pending' }
    return { kind: 'crash', output: `status ${run.status}, signal ${run.signal}` }
}

// Returns null when the reference agrees with the expectation of the case.
function referenceDifference(test, options) {
    let result
    try {
        result = test.op === 'encode'
            ? { output: encode(JSON.parse(test.input), { indent: options.indent, delimiter: delimiters[options.delimiter] }) }
            : { output: JSON.stringify(decode(test.input, { indent: options.indent, strict: options.strict })) }
    } catch (error) {
        return test.error ? null : `error: ${error.message}`
    }
    if (test.error) return `accepted: ${JSON.stringify(result.output)}`
    const expected = test.op === 'encode' ? test.expect : JSON.stringify(JSON.parse(test.expect))
    return result.output === expected ? null : JSON.stringify(result.output)
}

const totals = { passed: 0, failed: 0, known_failures: 0, pending: 0 }
const reference = { agreed: 0, differs: 0, not_consulted: 0 }
const problems = []
for (const test of JSON.parse(readFileSync(casesFile, 'utf8'))) {
    const options = { indent: 2, delimiter: 'comma', strict: true, ...test.options }
    const got = hemawire(test, options)
    const passed = test.error ? got.kind === 'error' : got.kind === 'ok' && got.output === test.expect
    if (got.kind === 'pending') {
        totals.pending++
        console.log(`pending ${test.id}`)
    } else if (passed && test.known_failure) {
        problems.push(`${test.id}: listed as a known failure but passes, update the case and the checklist`)
    } else if (passed) {
        totals.passed++
    } else if (test.known_failure) {
        totals.known_failures++
        console.log(`FAIL (known) ${test.id}: ${JSON.stringify(got.output ?? got.kind)}`)
    } else {
        totals.failed++
        problems.push(`${test.id}: expected ${test.error ? 'an error' : JSON.stringify(test.expect)}, got ${JSON.stringify(got.output ?? got.kind)}`)
    }

    if (test.reference === false || outsideDoubles(`${test.input ?? ''} ${test.expect ?? ''}`)) {
        reference.not_consulted++
        continue
    }
    const difference = referenceDifference(test, options)
    if (difference === null) reference.agreed++
    else {
        reference.differs++
        problems.push(`${test.id}: the reference differs from the expectation: ${difference}`)
    }
}
console.log(`HemaWire: ${JSON.stringify(totals)}`)
console.log(`Reference 4.4.0: ${JSON.stringify(reference)}`)
for (const problem of problems) console.error(problem)
process.exitCode = problems.length === 0 ? 0 : 1
