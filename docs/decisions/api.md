# Proposed public API for the order demo

Status: **proposal**, input for the A1 decision. Only the parts listed under "What exists" run today.

## Experience we want

A caller declares `Order` once and gets two functions per format. The call site is in [examples/contracts](../../examples/contracts/README.md).

## Proposed signatures

None of these exist yet.

```blood
// hemawire_json
pub fn decode<T: hemawire.Model>(input: str) -> T fails { hemawire.Error }
pub fn encode<T: hemawire.Model>(value: T) -> str fails { hemawire.Error }

// hemawire_toon
pub fn decode<T: hemawire.Model>(input: str) -> T fails { hemawire.Error }
pub fn encode<T: hemawire.Model>(value: T) -> str fails { hemawire.Error }
```

- `decode` starts the path at `$` and sets the format, so callers never build a `Context`.
- One error type covers syntax, type and range failures. Line and column are 1-based, list indexes start at 0.
- A TOON error from the model carries the line and byte column of its cell. A JSON position is optional.
- `encode` can fail, as `hemawire.to_value` does today.
- Functions with options can come later. No global state.

## What exists

| Piece | Today |
| --- | --- |
| `hemawire.Model`, `from_value`, `to_value` | Implemented |
| `hemawire.required<T>`, `u64` model, `Context`, `Error` | Implemented |
| `str` and `Vec<T>` models | Proposed |
| `@derive(hemawire.Model)` | Proposed |
| `hemawire_json.decode` and `encode` | Proposed |
| `hemawire_toon.decode` and `encode` | Proposed |

## By hand, `std.Json` and Sera

| | HemaWire by hand (today) | `@derive(std.Json)` | Sera 0.3.0 | HemaWire (proposed) |
| --- | --- | --- | --- | --- |
| Code for `Order` | Reader, writer and a `str` helper | One derive | One derive | One derive |
| Formats | JSON tree | JSON | JSON, TOML, YAML, MessagePack, CBOR | JSON, TOON |
| `9007199254740993` | Exact | Exact | Documented: exact or refused | Exact |
| Wrong type in row 2 | `$[1].total_cents`, caller supplies the index | Field `total_cents` and byte offset, no row index | Documented: path with index | Path, plus line and column in TOON |
| Repeated field | `DuplicateKey` | Error | Documented: error | Error |
| Unknown field | Ignored | Ignored | Documented: ignored unless `deny_unknown_fields` | Rejected unless allowed |

The first two columns come from [order_tests.blood](../../examples/contracts/order_tests.blood) on Blood 0.0.30. The byte offset is a field of `std.json.Bad`, seen in a separate local run. The Sera column comes from its [README at d119c97](https://github.com/m-srk/sera/tree/d119c978bf722bf4be2978e61433478303295a83). **We did not run Sera**, and that revision targets Blood 0.0.27.

For JSON alone, `std.Json` already keeps 64-bit integers and rejects the cases above that are errors. What HemaWire adds has to be the shared model across JSON and TOON, the full path with row indexes, and source positions.

## Open points for A1

1. **Unknown fields.** The plan proposes rejecting them by default. That differs from `std.Json` and needs a new `ErrorKind`. Manual projections such as `Reference` must keep ignoring the rest.
2. **Syntax errors.** `std.json` raises `std.json.Bad`. The proposal has the JSON adapter translate it to `hemawire.Error`.
3. **`Vec<Order>`.** `decode<Vec<Order>>` needs a `Vec<T>` model that adds each index to the path.
4. **Derive.** Whether `@derive(hemawire.Model)` works from another package is task D0's question.
