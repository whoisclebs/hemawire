// Writes the independent report of run.sh and fails when the run does not support the candidate.
import { execFileSync } from 'node:child_process'
import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { cpus, release } from 'node:os'
import { join } from 'node:path'

const [candidate, out, commit, gate, probes, ...ciLogs] = process.argv.slice(2)
const read = path => (existsSync(path) ? readFileSync(path, 'utf8') : '')
// CI logs start each line with a timestamp.
const clean = text => text.replace(/^\uFEFF?\d{4}-\d\d-\d\dT[\d:.]+Z /gm, '').replace(/\r/g, '')

// The totals a run reports: matrix rows without their times, conformance counts and test summaries.
function totals(text) {
    const found = new Set()
    for (const line of text.split('\n')) {
        const row = line.match(/^\| ([a-z-]+) \| `(.*)` \| (pass|FAIL) \|/)
        if (row) found.add(`check ${row[1]}: ${row[3]} (${row[2]})`)
        else if (/^\| (TOON|JSON|TOON, added cases) \|.*\| \d+ \|$/.test(line)) found.add(`conformance ${line}`)
        else if (/^Requirements: /.test(line)) found.add(line.replace(/\. HemaWire.*/, ''))
        else if (/^(ok|fail) listed=\d+ picked=\d+ /.test(line)) found.add(`tests ${line}`)
    }
    return found
}

const local = totals(['rc/manifest.md', 'rc/logs/check.log', 'rc/logs/conformance.log']
    .map(path => read(join(out, path))).join('\n'))
const problems = []
if (gate !== '0') problems.push(`qa/gates/rc/run.sh exited with ${gate}`)
if (probes !== '0') problems.push(`qa/release/crash.sh exited with ${probes}`)

const exits = read(join(out, 'blood-exits.log')).split('\n').filter(Boolean)
const abnormal = exits.filter(line => !/^[01] /.test(line))
if (exits.length === 0) problems.push('no compiler process was recorded')
for (const line of abnormal) problems.push(`abnormal compiler exit: ${line}`)

const reference = totals(ciLogs.map(path => clean(read(path))).join('\n'))
for (const line of reference) if (!local.has(line)) problems.push(`in CI, not reproduced: ${line}`)
if (ciLogs.length > 0) {
    for (const prefix of ['check ', 'conformance ', 'Requirements: ', 'tests ']) {
        if (![...reference].some(line => line.startsWith(prefix))) problems.push(`the CI logs hold no "${prefix.trim()}" total`)
    }
}

const run = (command, args) => execFileSync(command, args, { encoding: 'utf8' }).trim().split('\n')[0]
const file = path => read(join(candidate, path))
const sources = JSON.parse(file('qa/inventory/sources.json'))
const dependencies = [...file('package.lock').matchAll(/name: "([^"]+)"[^}]*?commit: "([0-9a-f]+)"[^}]*?hash: "([^"]+)"/g)]
    .map(([, name, revision, hash]) => `- ${name}: commit \`${revision}\`, \`${hash}\``)
const compiler = file('workspace.blood').match(/toolchain: "([^"]+)"/)[1]
const system = read('/etc/os-release').match(/^PRETTY_NAME="(.*)"/m)?.[1] ?? process.platform

writeFileSync(join(out, 'report.md'), `# Independent reproduction of the release candidate (Q5)

- Commit: \`${commit}\`, tree \`${run('git', ['-C', candidate, 'rev-parse', 'HEAD^{tree}'])}\`
- Verdict: ${problems.length === 0 ? 'reproduced, no blocker found' : 'NOT reproduced'}
- Platform: ${system}, kernel ${release()}, ${process.arch}, ${cpus().length} CPUs
- Blood ${compiler}; ${run('clang', ['--version'])}; ${run('wasm-ld', ['--version'])}; Node ${process.version}; ${run('git', ['--version'])}
- Compiler archive checksum file: ${file('ci/blood.sha256').trim()}
- TOON suite \`${sources.toon.revision}\`, JSONTestSuite \`${sources.json.revision}\`
- Reference codec: @toon-format/toon ${JSON.parse(file('qa/differential/package-lock.json')).packages['node_modules/@toon-format/toon'].version}
${dependencies.join('\n')}

## Totals

${[...local].map(line => `- ${line}`).join('\n')}

${ciLogs.length > 0 ? `Compared with CI: ${reference.size} totals.` : 'Not compared with CI: no log was given.'}

## Abnormal terminations

- Compiler processes recorded: ${exits.length}, of which ${abnormal.length} ended other than with 0 or 1.

\`\`\`
${read(join(out, 'crash.log')).trim()}
\`\`\`

## Blockers

${problems.length === 0 ? 'None.' : problems.map(line => `- ${line}`).join('\n')}
`)
console.log(read(join(out, 'report.md')))
process.exit(problems.length === 0 ? 0 : 1)
