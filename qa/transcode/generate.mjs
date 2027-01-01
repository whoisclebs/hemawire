// Writes a Blood test file that converts many documents JSON -> TOON -> JSON through `examples/convert`
// and expects the same value back. Usage: node generate.mjs <corpus directory> <output file>
import fs from 'node:fs'
import path from 'node:path'

const [corpus, output] = process.argv.slice(2)
const documents = []

// Every JSONTestSuite document that must be accepted.
const parsing = path.join(corpus, 'json/test_parsing')
for (const name of fs.readdirSync(parsing).filter((n) => n.startsWith('y_')).sort()) {
  documents.push([name, fs.readFileSync(path.join(parsing, name), 'utf8')])
}

// The value of every TOON 4.4 suite case that is not an expected error.
const fixtures = path.join(corpus, 'toon/tests/fixtures')
for (const side of ['encode', 'decode']) {
  for (const name of fs.readdirSync(path.join(fixtures, side)).filter((n) => n.endsWith('.json')).sort()) {
    const suite = JSON.parse(fs.readFileSync(path.join(fixtures, side, name), 'utf8'))
    suite.tests.forEach((test, index) => {
      if (test.shouldError) return
      documents.push([`${side}/${name}#${index}`, JSON.stringify(side === 'encode' ? test.input : test.expected)])
    })
  }
}

if (documents.length < 450) throw new Error(`only ${documents.length} suite documents: is the corpus complete?`)

// Generated trees, from a fixed seed: tables whose rows order their keys differently, nested field
// groups, keyed tables, strings that look like other types and numbers beyond `f64`.
let seed = 7
const random = (n) => {
  seed = (seed * 48271) % 2147483647
  return seed % n
}
const strings = ['', 'a', '1', 'true', 'null', '-', ' x ', 'a,b', 'a: b', '[1]', '{}', '- y', '#', '\t', '|', '"q"',
  '\\', 'é😀', '05', '1e5', '\n', '\r', 'a.b', 'k-1']
const numbers = ['0', '-0', '1.50', '1e2', '9007199254740993', '18446744073709551615', '-9223372036854775808',
  '0.000001', '1e-7', '1e21', '123456789012345678901234567890.5', '-1.5E+3']
const names = ['a', 'b', 'id', 'x y', 'a.b', '1', '', '"', 'k:', '[n]', '{f}', '-z', 'true']
const primitive = () => [
  () => JSON.stringify(strings[random(strings.length)]),
  () => numbers[random(numbers.length)],
  () => ['true', 'false', 'null'][random(3)],
][random(3)]()
const pick = (count) => {
  const left = [...names]
  return Array.from({ length: count }, () => left.splice(random(left.length), 1)[0])
}
const shuffle = (keys) => [...keys].sort(() => random(3) - 1)
const object = (keys, value) => `{${keys.map((k) => `${JSON.stringify(k)}:${value()}`).join(',')}}`
const tree = (depth) => {
  if (depth > 3) return primitive()
  const next = () => tree(depth + 1)
  switch (random(5)) {
    case 0: return primitive()
    case 1: return object(pick(random(4)), next)
    case 2: return `[${Array.from({ length: random(4) }, next).join(',')}]`
    case 3: {
      const keys = pick(1 + random(3))
      const inner = random(3) === 0 ? pick(1 + random(2)) : null
      const cell = inner ? () => object(shuffle(inner), primitive) : primitive
      return `[${Array.from({ length: 1 + random(3) }, () => object(shuffle(keys), cell)).join(',')}]`
    }
    default: {
      const inner = pick(1 + random(2))
      return object(pick(1 + random(3)), () => object(shuffle(inner), primitive))
    }
  }
}
for (let i = 0; i < 2000; i += 1) documents.push([`generated#${i}`, tree(0)])

// A raw Blood string ends at `"#`, and U+FFFD means the file was not UTF-8.
const usable = documents.filter(([, text]) => !text.includes('"#') && !text.includes('\uFFFD'))

const line = ([name, text]) => name.includes('duplicated_key')
  ? `    assert refused(r#"${text}"#)\n`
  : `    assert round_trip("${name}", r#"${text}"#)? == ""\n`

let source = `namespace convert_demo

priv fn round_trip(name: str, json: str) -> str fails { hemawire.Error } {
    let back = toon_to_json(json_to_toon(json)?)?
    if equivalent(hemawire_json.decode_value(json)?, hemawire_json.decode_value(back)?) { return "" }
    "$name changed"
}

priv fn refused(json: str) -> bool {
    let result: std.Result<str, hemawire.Error> = try json_to_toon(json)
    match result {
        .Ok(_) => false,
        .Err(error) => error.kind == .DuplicateKey,
    }
}
`
for (let start = 0; start < usable.length; start += 200) {
  source += `\ntest "sweep ${start / 200}" {\n${usable.slice(start, start + 200).map(line).join('')}}\n`
}
fs.writeFileSync(output, source)
console.log(`${usable.length} documents`)
