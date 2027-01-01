# JSON: what `std.json` guarantees

Task J0, [issue #4](https://github.com/whoisclebs/hemawire/issues/4). Measured with Blood 0.0.30 (`blood 0.0.30 (#b47e811c, store vintage #0a10e4f8)`) on Linux x86-64.

## Recommendation for the adapter

Proposed here, to be settled in A1.

- Read with `std.json.Value.parse_bytes`. It keeps member order, repetitions and the exact text of every number.
- Do not build the adapter on `std.json.Doc.to_value`. It rewrites decimals (`1.10` becomes `1.1`).
- Validate numbers before writing. The writer turns a malformed number into `null` without an error.
- Decide what to do with lone surrogates. `Value` replaces them with U+FFFD and has no option to refuse them. A first pass with `std.json.Doc.parse_bytes_with` and `surrogates: .Reject` can refuse them, at the cost of reading twice.
- Publish the depth limit of 128 and enforce it on output as well.
- Never convert a number through `f64` unless the model field is `f64`, and then reject non-finite results.

## Numbers

"Expected" is what HemaWire needs. Every observed result is pinned in [the probe tests](../../experiments/json/probe_tests.blood).

| Input | Expected | `Value` read and write | `decode<u64>` | `decode<f64>` | Class |
| --- | --- | --- | --- | --- | --- |
| `9007199254740993` | Exact | Same text | Exact | `9007199254740992.0` | Exact as text or `u64`. Lossy as `f64` |
| `18446744073709551615` | Exact | Same text | Exact | `1.8446744073709552e19` | Exact as text or `u64`. Lossy as `f64` |
| `18446744073709551616` | Out of range for `u64` | Same text | Error | Rounded | Rejected for `u64` |
| `1.10` | Text preserved | Same text | Error | `1.1` | Preserved as text |
| `-0` | Text preserved | Same text | Error | `-0.0` | Preserved as text. `decode<i64>` gives `0` |
| `1e400` | Preserve or reject | Same text | Error | Error | Preserved as text. Rejected as `f64` |

`std.num.parse_f64` differs from `decode<f64>`: it returns infinity for `1e400` and zero for `1e-400`, with no error. A 100001-digit integer also round-trips through `Value`. That is one measured size, not a promise of unlimited input. This task did not measure memory or time limits.

## Members and strings

| Input | Expected | Observed | Class |
| --- | --- | --- | --- |
| `{"b":1,"a":2,"b":3}` | All three members, in order | Same | Preserved |
| `{"a":1,"\u0061":2}` | Two members named `a` | Same. `get("a")` returns `2` | Preserved. Never use `get` before checking for repetitions |
| Repeated field in a `@derive(std.Json)` struct | Error | Error, `a unique field` | Rejected |
| Unknown field in a derived struct | Policy of the model | Ignored | HemaWire needs its own check to reject |
| `"\u0041\n\/"`, paired surrogates | Decoded | Decoded | Accepted |
| `"\ud800"`, `"\udc00"` | Error or documented replacement | U+FFFD | Silent change |
| Bad escape, raw tab or newline in a string | Error | Error | Rejected |
| Invalid, overlong or surrogate UTF-8 in `parse_bytes` | Error | Error | Rejected |

## Malformed and trailing input

All of these are rejected: empty or blank input, `01`, `+1`, `.5`, `1.`, `1e`, `-`, `NaN`, `Infinity`, `[1,]`, `{"a":1,}`, comments, a byte order mark, a non-breaking space or form feed before the value, and a NUL after it. Space, tab, CR and LF around the value are accepted.

For `42 x` and `{} {}` the error points at the second token (byte 3). For garbage glued to a number, as in `42x`, it points at the start of the number (byte 0). Diagnostics should not assume the offset marks the bad byte.

## Nesting depth

| Reader or writer | Observed boundary |
| --- | --- |
| `Value.parse` | 128 nested containers accepted, 129 refused with `at most 128 levels of nesting`. Same for arrays, objects and mixes of both |
| `decode_value_bytes` | The caller can raise the limit, up to 256 |
| One million `[` | Refused at level 129 without crashing |
| `Value.encode` | No limit seen. It wrote 1000 levels that the reader then refuses. Deeper values were not measured |

## Writer and hand-built values

| Value | Written as |
| --- | --- |
| `Number` with text `""`, `01`, `+1`, `NaN`, `Infinity`, `1.`, ` 1`, `1 `, `abc` or `1,"admin":true` | `null` |
| `Number` with text `1e400` | `1e400`, which is valid JSON grammar |
| Non-finite `f64` | `null` |
| Object with two keys and one value | `{"a":null}`, the extra key is dropped |

The replacement with `null` prevents injection, but it hides a bug in the caller. `core/model.blood` or the adapter has to report it as an error first.

## `Doc` rewrites decimals

| Input | `Doc.parse(...).to_value().encode()` |
| --- | --- |
| `1.10`, `2.50` | `1.1`, `2.5` |
| `1e2` | `100.0` |
| `0.1000000000000000000001` | `0.1` |
| `18446744073709551616`, `-0`, `1e400` | Unchanged |

## Reproduce

```sh
cd experiments/json
blood check
blood test
blood test --engine native
```

The package is not a workspace member, so `ci/check.sh` does not run it.
