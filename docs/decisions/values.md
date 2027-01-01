# Ordered values and field semantics (C0)

Status: proposal for the A1 review ([#9](https://github.com/whoisclebs/hemawire/issues/9)).
Measured with Blood 0.0.30 on Linux x86-64. Evidence is in [`experiments/value`](../../experiments/value).

## Recommendation

1. Keep `std.json.Value` as the shared ordered tree, unwrapped, as `hemawire.Model` already does.
2. Keep numbers as `std.json.Number.text`. Convert from the token to the target type once, at the model.
3. Resolve fields by walking members in source order. Never use `get`, `get_view` or `get_first_view` to read a model field.
4. Check every number token before writing it. The standard writer replaces an invalid one with `null` and reports nothing.

## `Number.text`: direct or encapsulated

| Question | Direct `std.json.Number` | Wrapper with a `priv` token |
| --- | --- | --- |
| Can a caller forge `"1,2"`? | Yes, `text` is public | Not from another package: Blood rejects the struct literal with `privacy_violation` |
| Does it protect the tree? | No | No. `Value.Number` still holds a `std.json.Number`, so hand-built nodes bypass the wrapper |
| Cost at the boundary | None | A conversion, or a parallel tree type if the whole DOM is hidden |
| Exact digits | Kept | Kept |

A wrapper around the number alone closes nothing. Hiding the whole `Value` would work, but it duplicates the DOM
and its accessors before any caller needs that. Validate where tokens are consumed and written instead.
`core/model.blood` already does this when reading `u64`. Writers in the JSON and TOON adapters need the same check
and should fail with `ErrorKind.Syntax`.

## Field mapping

Each row is one property of one object. "Error" names the `hemawire.ErrorKind`.

| Field declaration | Missing key | Explicit `null` | Right type | Wrong type | Key twice |
| --- | --- | --- | --- | --- | --- |
| Required `T` | `Missing` | `Type` | value | `Type` | `DuplicateKey` |
| `Option<T>` | `None` | `None` | `Some(value)` | `Type` | `DuplicateKey` |
| `T` with default `d` | `d` | `Type` | value | `Type` | `DuplicateKey` |
| `Option<T>` with default `d` | `d` | `None` | `Some(value)` | `Type` | `DuplicateKey` |
| Skipped field | substitute | substitute | substitute | substitute | substitute |

Rules that go with the table:

- A default replaces only a missing key. It never hides `null` or a bad value.
- Duplicates fail even when both values are equal or the first is `null`.
- Keys are compared after escape decoding, so `id` and `\u0069d` are the same key.
- A value that is not an object is `Type` with `expected: "object"`, including for optional fields.
- Writing `Option.None` emits `null`. Omitting the key is opt-in per field.
- A skipped field is never read or written. An input key with its name is an unknown key.
- `Option<Option<T>>` is refused, because missing and `null` cannot round-trip through it.

| Object-level case | Default | Opt-in "ignore unknown" |
| --- | --- | --- |
| Unknown key | Error | Ignored |
| Unknown key twice | Error at the first | Ignored, as `hemawire.required` does today |
| Alias and canonical name both present | `DuplicateKey` on the field | `DuplicateKey` on the field |
| Dynamic map with a repeated key | `DuplicateKey` | not applicable |

## Types

| Target | Accepted node | Rules |
| --- | --- | --- |
| `bool` | `Bool` | No `0`, `1` or `"true"` |
| `str` | `Str` | No number-to-text conversion |
| `u64` | `Number` | No fraction or exponent. `-0`, negatives and overflow are `Range` |
| `i64` | `Number` | No fraction or exponent, overflow is `Range`. The standard accessor reads `-0` as `0` |
| `f64` | `Number` | Finite only. A token that does not fit, such as `1e400`, is `Range` |
| `Vec<T>` | `List` | Keep order. The error path carries the index |
| `Option<T>` | `Null` or `T` | See the field table |
| Nested struct | `Object` | Same field rules, path extends |
| Unit enum | `Str` | Exact variant name or declared rename. Unknown name is `Type` |
| Ordered map | `Object` | Keeps source order. Repeated key fails |

Only `u64` and required fields exist in `core` today. `optional` and `or_default` are prototypes in the
experiment. The other rows are proposals for C1, D3 and D4.

## Known limits of the standard DOM

| Limit | Consequence for HemaWire | Evidence |
| --- | --- | --- |
| `get` and `get_view` return the last duplicate, `get_first_view` the first | Any lookup hides a repeated key | test |
| `Number.text` is public and unchecked | An invalid token is written as `null`, silently | test |
| `Value.from_f64` maps NaN and infinity to `null` (infinity tested) | Writers must reject non-finite values before this call | test, source |
| `as_f64` rounds `9007199254740993` to the same value as `...992` | Never route integers through `f64` | test |
| Number equality is textual: `1.0 != 1.00` | Compare converted values when meaning matters | test |
| Object equality depends on member order | Round-trip tests must compare in order | test |
| `Value.parse` refuses more than 128 nested containers | `decode_value_bytes` allows up to 256. A1 should fix one limit | test, source |
| Nodes carry no line or column | Positions must be captured by the reader, beside the tree | source |
| `get` and `at` clone the child | Prefer the `_view` accessors or indexed buffers | source |

Finding every repeated key without a seeded map is quadratic in the member count, and a seeded `std.SecureMap`
needs `std.sys.Random`, which a `caps: []` package cannot provide and the pure `Model` methods cannot ask for. The per-field scan in `required` costs one pass
per field. Large untrusted objects need a size limit (C1).

## Requested changes outside this task

- C1: add an unknown-key `ErrorKind`. None of the current five fits the "Error" cells for unknown keys.
- C1: decide how `required` composes with optional and default fields, so each object is scanned once.
- A0 or A1: decide whether experiments join the workspace. This one pins `core` by commit to avoid editing `workspace.blood`,
  so `ci/check.sh` does not run it.

## Reproduce

```sh
cd experiments/value
blood pkg lock          # first run only, fetches the pinned core
blood check
blood lint
blood test
blood test --engine native
blood run value_experiment.main
```

Expected output of the run:

```text
member 0: id = 9007199254740993
member 1: name = "Ana"
member 2: id = 9007199254740995
repeated id: members 0 and 2
id as u64: 9007199254740993
id written back: 9007199254740993
null limit is None: true
missing size uses default: 20
wrapped: 9007199254740993, encoded: 9007199254740993
```
