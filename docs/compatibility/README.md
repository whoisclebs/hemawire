# Compatibility: tested and planned

HemaWire is pre-1.0. This page lists what has a test today and what is only planned. Nothing here claims
conformance to JSON or TOON as a whole. The [guide](../guide/README.md) explains the behavior with examples.

## References

| Subject | Version |
| --- | --- |
| Compiler | Blood 0.0.30 |
| JSON | [RFC 8259](https://www.rfc-editor.org/rfc/rfc8259.html) |
| TOON | [4.4](https://github.com/toon-format/spec/blob/v4.4.0/SPEC.md), a working draft |

## Features

| Feature | JSON | TOON | Tested by |
| --- | --- | --- | --- |
| Typed `decode` and `encode` of objects and simple tables | Tested | Tested | `one model reads and writes both formats` |
| `bool`, `str`, `i64`, `u64`, finite `f64` | Tested | Tested through the shared models | [core tests](../../core/scalar_tests.blood) |
| `Vec<T>`, `std.Map<str, V>`, `Option<T>` | Tested | Writing tested. Reading depends on the TOON form | [core tests](../../core/collection_tests.blood) |
| Derived models for structs with named fields, with `rename` | Tested | Tested | [derive consumer](../../qa/derive_consumer/consumer/order_tests.blood) |
| Field path in errors | Tested | Tested | `a wrong field is reported and can be corrected` |
| One-line report of an error, `error.report()` | Tested | Tested | [error tests](../../core/error_tests.blood) |
| Line and column in errors from a model | Not planned for 0.1.0 | Tested | `a wrong field is reported and can be corrected` |
| Reading TOON lists, keyed tables and field groups | | **Planned** ([#31](https://github.com/whoisclebs/hemawire/issues/31)). Refused today | `a TOON list can be written but not yet read` |
| [Alias, default, skip and omitting `None`](../attributes.md) on derived fields | Tested | Tested through the shared models | [derive policy](../../qa/derive_policy/consumer/policy_tests.blood) |
| Unit enums in derived models | **Planned** ([#36](https://github.com/whoisclebs/hemawire/issues/36)) | **Planned** | |
| Converting between formats without a model | **Planned** as a demonstrated path ([#37](https://github.com/whoisclebs/hemawire/issues/37)) | **Planned** | |

## Conformance suites

The TOON counts are the ones recorded in [gate 02](../gates/02.md), and the JSON counts come from the
[JSONTestSuite report](../../qa/json/report.md). A pending case has not been run successfully. The
[TOON 4.4 checklist](../../qa/checklists/toon-4.4-conformance.md) maps each rule of the specification to its tests.

| Suite | Result | Still to do |
| --- | --- | --- |
| TOON encode | 160 pass, 0 fail, 0 pending | |
| TOON decode, values | 132 pass, 0 fail, 114 pending | [#31](https://github.com/whoisclebs/hemawire/issues/31) |
| TOON decode, errors | 83 pass, 0 fail, 75 pending | [#31](https://github.com/whoisclebs/hemawire/issues/31) |
| JSONTestSuite | 95 of 95 accept and 188 of 188 reject pass. Of 35 implementation-defined cases, 10 are accepted and 25 rejected | |

## Platforms

| Target | What is tested |
| --- | --- |
| Linux x86-64 | Tests and the order example, in CI |
| `wasm32-unknown` | Reading and writing one order ID through a manual model, with no host imports. Typed JSON and TOON calls are not tested |
| Linux arm64, macOS Apple silicon | Untested |
| Windows | Experimental in Blood, untested here |

## Limits

The readers stop at 16 MiB of input, 128 levels of nesting and 10,000 members in one object by default. Lists have no
length limit of their own. Going over a limit fails with `Limit`. The defaults are choices, not measurements, and may
change ([#39](https://github.com/whoisclebs/hemawire/issues/39)). The TOON reader has two more bounds, described in
the [module contracts](../architecture/contracts.md).
