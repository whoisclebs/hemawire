# TOON 4.4 conformance checklist

One row per requirement of [TOON 4.4 sections 13.1 and 13.2](https://github.com/toon-format/spec/blob/d09c3d33e37389345a74bd96981eb96dd9be6c5e/SPEC.md#13-conformance-and-options).
**HemaWire does not yet conform.** Only `pass` counts as met.

| Status | Meaning |
| --- | --- |
| pass | Every test listed runs and passes |
| fail | A reproduction shows behaviour the specification does not allow |
| pending | Part of the requirement uses a form the reader refuses (R3) |
| exception | A deliberate deviation. It does not count as met |

Case IDs such as `E05-quoting` are in [`qa/differential/cases/toon-4.4.json`](../differential/cases/toon-4.4.json) and
run with `qa/differential/run.sh`. Other tests run with `blood test` (`core/`, `json/`, `toon/`). The pinned TOON
suite runs with `qa/gates/contracts/run.sh`. All results are for Blood 0.0.30 on Linux x86_64.

## 13.1 Encoder

| # | Requirement | Status | Tests | Rationale and reproduction |
| --- | --- | --- | --- | --- |
| E1 | UTF-8 output with LF line endings | pass | `E01-lf` | A CR in a string is escaped, so the output has no CR |
| E2 | Consistent indentation, default 2 spaces, no tabs | **fail** | `E02-indent-default`, `E02-indent-4`, `E02-indent-1`, `E02-indent-0` | `encode_value` accepts `indent: 0`. `{"a":{"b":1},"c":2}` becomes `a:`, `b: 1`, `c: 2` on three unindented lines, which reads back as `{"a":{},"b":1,"c":2}`. No error is raised |
| E3 | Only the escapes of section 7.1 | pass | `E03-controls`, [emit_scalar_tests](../../toon/emit_scalar_tests.blood) "controls, quotes and backslashes are escaped" | Lowercase hex for other controls |
| E4 | The document delimiter in every header | pass | `E04-delim-pipe`, `E04-delim-tab`, [emit_document_tests](../../toon/emit_document_tests.blood) "the delimiter and the indent apply to a table" | Includes nested field groups |
| E5 | Quote strings per section 7.2 | pass | `E05-quoting`, `E05-quoting-pipe`, `E05-root-bom`, [emit_scalar_tests](../../toon/emit_scalar_tests.blood) "strings that would read as something else are quoted" | Each condition and some bare look-alikes |
| E6 | Quote exactly the keys that do not match section 7.3 | pass | `E06-keys`, `E06-field-names`, `E06-entry-keys` | Object keys, field names and entry keys |
| E7 | The form follows shape and position | pass | `E07-forms`, `E07-not-tabular`, `E07-nested-fields`, [emit_document_tests](../../toon/emit_document_tests.blood) "records of different shapes stay a list" | Also the 160 encode cases of the suite |
| E8 | Declared lengths match | pass | `E08-lengths` | Empty, inline, list and nested lists |
| E9 | Key order, except where a header reorders | pass | `E09-order`, `E09-header-order` | |
| E10 | Numbers per section 2 | pass | `E10-forms`, `E10-integers`, `E10-decimal-digits`, [number_tests](../../core/number_tests.blood) | The last two cases are decided by the specification, not the reference |
| E11 | Lowercase booleans and null | pass | `E11-literals` | |
| E12 | NaN and ±Infinity become null | **exception** | [scalar_tests](../../core/scalar_tests.blood) "non finite floats fail in both directions", [typed_tests](../../json/typed_tests.blood) "a non-finite number is not written as null" | HemaWire fails with `Range`, as the [contracts](../architecture/contracts.md) decide: writing `null` would lose the value silently. Reproduce with a model that holds an infinite `f64` |
| E13 | Error on an unpaired surrogate | pass | No runtime test, see the rationale. [value_tests](../../json/value_tests.blood) "lone surrogates and invalid UTF-8 are refused" covers the JSON input path | A `str` cannot be written with one: `"\u{D800}"` in a test is rejected by the compiler with `invalid Unicode scalar` |
| E14 | No trailing spaces, blank lines or trailing newline | pass | `E14-trailing`, `E14-empty-root` | The runner compares the suite byte for byte |
| E15 | No comment lines | pass | `E15-hash` | Leading `#` is quoted in keys and values |

## 13.2 Decoder

| # | Requirement | Status | Tests | Rationale and reproduction |
| --- | --- | --- | --- | --- |
| D1 | Line preparation in the order of section 12 | pass | `D01-order`, `D01-second-bom`, [scan_tests](../../toon/scan_tests.blood) "section 12: ..." | |
| D2 | Only SP and HTAB are whitespace, tokens trim spaces only | pass | `D02-nbsp`, `D02-trailing-tab` | |
| D3 | Array and keyed headers per section 6 | **pending** | `D03-delimiters`, `D03-keyed` (pending), `D03-space-before-bracket`, `D03-leading-zero`, `D03-delimiter-mismatch` | Keyed headers and field groups are not read |
| D4 | Empty arrays in all forms | **pending** | `D04-field`, `D04-root` (pass), `D04-item`, `D04-item-legacy`, `D04-legacy-field`, `D04-legacy-root` (pending) | Only `key: []` and `[]` are read |
| D5 | Split on the active delimiter only | **pending** | `D05-row` (pass), `D05-inline`, `D05-entry` (pending) | Only table rows are read |
| D6 | Unescape per section 7.1 | pass | `D06-escapes`, `D06-unknown`, `D06-short`, `D06-surrogate`, `D06-open`, [scan_tests](../../toon/scan_tests.blood) "section 7.1: ..." | |
| D7 | Types of unquoted primitives | pass | `D07-literals`, `D07-not-numbers`, `D07-negative-zero`, `D07-large`, `D07-large-cell` | A number keeps its own digits, so no precision is lost |
| D8 | Any unquoted key is literal | pass | `D08-keys` | |
| D9 | Every key is an own entry, including `__proto__` | pass | `D09-proto` | Objects are ordered lists of keys, with no prototype |
| D10 | Every error of section 14, and only the recoveries of 14.4 without `strict` | **pending** | `D10-strict-*`, `D10-lenient-*` | Count and width errors of inline arrays, lists and keyed tables cannot be checked until those forms are read |
| D11 | Array and key order | **pending** | `D11-order`, `D11-rows` (pass), `D11-keyed` (pending) | |
| D12 | Ill-formed UTF-8 in byte input is an error | pass | `D12-ill-formed`, `D12-surrogate-bytes`, `D12-comment`, [scan_tests](../../toon/scan_tests.blood) "section 4: ill-formed UTF-8 is refused where it starts" | |
| D13 | Document the out-of-range policy and any key-order deviation | pass | [docs/numbers.md](../numbers.md) | A documentation requirement, checked by reading. Tokens are kept as text, and a model fails with `Range`. There is no key-order deviation to record |

## Found outside these rows

- The README does not state `toon-spec: 4.4`. Section 13 says implementations SHOULD declare it. Only the
  [contracts](../architecture/contracts.md) do.
- The decoder keeps a number as written (`1.5000` stays `1.5000`), where the reference returns `1.5`. The value is the
  same, and the [contracts](../architecture/contracts.md) ask for the token.
