# Numbers

A number is a token of text, `std.json.Number.text`, from the reader to the model or the writer. No integer ever
passes through `f64`. `hemawire.canonical_number` gives the one canonical text of a token, working on its digits.

## Equivalence

Two tokens are the same number exactly when `canonical_number` returns the same text for both. `1.5`, `1.500`,
`15e-1` and `0.15E1` are one number. `9007199254740992` and `9007199254740993` are two.

Comparing `std.json.Value` nodes compares the tokens as written, so `1.0` and `1.00` are different nodes.

## Canonical form

This is the encoder form of [TOON 4.4, section 2](https://github.com/toon-format/spec/blob/d09c3d33e37389345a74bd96981eb96dd9be6c5e/SPEC.md).

| Value | Form |
| --- | --- |
| Zero, in any spelling, with or without a sign | `0` |
| From `1e-6` up to, not including, `1e21` in magnitude | Plain decimal, no leading zeros, no trailing fraction zeros |
| Any other | One digit, the remaining significant digits after a point, `e`, then the power with `+` when positive |

Every significant digit is kept. An integer of `1e21` or more is therefore written in exponent form with all its
digits: `123456789012345678901234567890` becomes `1.2345678901234567890123456789e+29`. Both `i64` and `u64` stay
below `1e21`, so their values are always written as plain integers.

## Boundaries

| Token | `canonical_number` | `u64` | `i64` | `f64` |
| --- | --- | --- | --- | --- |
| `9007199254740993` | same | exact | exact | `9007199254740992.0` |
| `18446744073709551615` | same | exact | `Range` | rounded |
| `18446744073709551616` | same | `Range` | `Range` | rounded |
| `-9223372036854775808` | same | `Range` | exact | rounded |
| `-0` | `0` | `Range` | `0` | `-0.0` |
| `1.500` | `1.5` | `Type` | `Type` | `1.5` |
| `1.0` | `1` | `Type` | `Type` | `1.0` |
| `1E3` | `1000` | `Type` | `Type` | `1000.0` |
| `0.0000010` | `0.000001` | `Type` | `Type` | rounded |
| `0.0000001` | `1e-7` | `Type` | `Type` | rounded |
| `999999999999999999999` | same | `Range` | `Range` | rounded |
| `1000000000000000000000` | `1e+21` | `Range` | `Range` | rounded |
| `1e400` | `1e+400` | `Type` | `Type` | `Range` |
| `1e-400` | same | `Type` | `Type` | `0.0` |
| `1e1000000001`, `10e1000000000` | refused | `Type` | `Type` | not covered |
| `01`, `+1`, `1.`, `.5`, ` 1`, `NaN` | refused | `Syntax` | `Syntax` | `Syntax` |

## Readers and writers

| Path | What happens to a token |
| --- | --- |
| JSON reader and writer | Kept as written, including `-0` and `1.500` |
| TOON reader | Kept as written, except that a negative zero becomes `0` (TOON 4.4, section 4) |
| TOON writer | `canonical_number`. An exponent beyond one billion is `Range`, a broken token is `Syntax` |
| Integer models | Integer tokens only. A fraction or an exponent is `Type`, even when the value is whole |
| `f64` model | Rounds to the nearest value. A token too large is `Range`, one too small becomes zero |

## Resource limits

- The exponent must be within one billion, both as written and after normalization. This also makes the canonical
  text a valid input again.
- A result has at most about 25 bytes more than its token. `1e1000000000` is never expanded.
- Time and memory grow with the length of the token. There is no separate digit limit: `Limits.max_bytes` bounds the
  input of a decoder. A value built in memory has no size check.
