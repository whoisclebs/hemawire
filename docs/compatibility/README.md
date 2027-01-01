# Compatibility: tested and planned

HemaWire is pre-1.0. This page lists what has a test today and what is only planned. Nothing here claims
conformance to JSON or TOON as a whole. The [guide](../guide/README.md) explains the behavior with examples.

## References

| Subject | Version |
| --- | --- |
| Compiler | Blood 0.0.30 |
| JSON | [RFC 8259](https://www.rfc-editor.org/rfc/rfc8259.html) |
| TOON | [4.4](https://github.com/toon-format/spec/blob/v4.4.0/SPEC.md) (`toon-spec: 4.4`), a working draft |

## Features

| Feature | JSON | TOON | Tested by |
| --- | --- | --- | --- |
| Typed `decode` and `encode` of objects, lists and tables | Tested | Tested | `one model reads and writes both formats` |
| `bool`, `str`, `i64`, `u64`, finite `f64` | Tested | Tested through the shared models | [core tests](../../core/scalar_tests.blood) |
| `Vec<T>`, `std.Map<str, V>`, `Option<T>` | Tested | Tested | [core tests](../../core/collection_tests.blood) |
| Derived models for structs with named fields, with `rename` | Tested | Tested | [derive consumer](../../qa/derive_consumer/consumer/order_tests.blood) |
| Field path in errors | Tested | Tested | `a wrong field is reported and can be corrected` |
| One-line report of an error, `error.report()` | Tested | Tested | [error tests](../../core/error_tests.blood) |
| Line and column in errors from a model | Not planned for 0.1.0 | Tested | `a wrong field is reported and can be corrected` |
| Reading TOON lists, keyed tables and field groups | | Tested | `a TOON list reads back`, [read cases](../toon-read.md) |
| Writing NaN or ±Infinity | Refused with `Range`, or `null` with `non_finite: .Null` | Refused with `Range` by default. TOON 4.4 asks for `null`, which `non_finite: .Null` writes | [scalar tests](../../core/scalar_tests.blood), [JSON](../../json/typed_tests.blood), [TOON](../../toon/typed_tests.blood) |
| [Alias, default, skip and omitting `None`](../attributes.md) on derived fields | Tested | Tested through the shared models | [derive policy](../../qa/derive_policy/consumer/policy_tests.blood) |
| [Enums without data](../attributes.md#enums-without-data) in derived models, with nested models and ordered maps | Tested | Tested | [derive diagnostics](../../qa/derive_diagnostics/consumer/shop_tests.blood) |
| [Converting between formats without a model](../../examples/convert/README.md) | Tested | Tested | [convert tests](../../examples/convert/convert_tests.blood), [round trips](../../qa/transcode/run.sh) |

## Conformance suites

The [conformance gate](../gates/03.md) runs both suites in CI and fails on a failed or pending case. The
[TOON 4.4 checklist](../../qa/checklists/toon-4.4-conformance.md) and the
[RFC 8259 list](../../qa/gates/conformance/rfc8259.md) map each requirement to its tests. One TOON requirement is a
deliberate exception of the default (NaN and ±Infinity above), so HemaWire does not claim full TOON conformance.
`non_finite: .Null` on `hemawire_toon.EncodeOptions` makes the typed `encode` write `null` for an `f64` written through
`hemawire.Model`. It is off unless a call sets it, and it changes nothing else: reading, `encode_value` and every other
requirement are the same with or without it.

| Suite | Result |
| --- | --- |
| TOON encode | 160 of 160 pass |
| TOON decode | 246 of 246 values pass and 158 of 158 expected errors are refused. The suite does not fix error categories or positions |
| JSONTestSuite | 95 of 95 accept and 188 of 188 reject pass. Of 35 implementation-defined cases, 10 are accepted and 25 rejected, as [reported](../../qa/json/report.md) |

## Platforms

| Target | What is tested |
| --- | --- |
| Linux x86-64 | Tests and the order example, in CI |
| `wasm32-unknown` | Typed JSON and TOON `decode` and `encode` of one order, and one order ID through a manual model, with no host imports |
| Linux arm64, macOS Apple silicon | Package tests and the order samples, in CI |
| Windows | Experimental in Blood, untested here |

## Limits

The readers stop at 16 MiB of input, 128 levels of nesting and 10,000 members in one object by default. Lists have no
length limit of their own. Going over a limit fails with `Limit`. The defaults are choices, not measurements, and may
change ([#39](https://github.com/whoisclebs/hemawire/issues/39)). The TOON reader has two more bounds, described in
the [module contracts](../architecture/contracts.md).
