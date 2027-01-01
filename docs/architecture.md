# The first mapping contract

A model converts between a Blood value and an ordered tree. The wire formats own parsing and rendering. This division lets callers reuse domain logic while changing the wire format, and keeps the core free of host services.

## Package boundaries

| Package | Dependencies | Current responsibility |
| --- | --- | --- |
| [`hemawire`](../core) | Blood standard library | `Model`, exact `u64`, required fields, paths and errors |
| [`hemawire_json`](../json) | `hemawire` | Contract tests for the standard JSON DOM |
| [`hemawire_toon`](../toon) | `hemawire` | Contract tests for already identified cells with positions |
| [`orders`](../examples) | `hemawire` | Manual model, filesystem example, benchmark and Wasm smoke test |

All three library manifests declare `caps: []`. The example requests only filesystem and standard streams. `std.sys.SystemFs` supplies the default filesystem, and tests supply `std.sys.MemFs` through `provide`. No tasks, mutable global state or custom services are needed for the current mapping.

## Mapping

For a JSON-only application, Blood already provides `@derive(std.Json)` and a strict parser. HemaWire uses its dynamic `std.json.Value` as the common representation. It keeps ordered object members, including repetitions, and stores numbers as `std.json.Number.text`. A future TOON parser can build these nodes directly.

- `hemawire.from_value<T>(value, ctx)` calls the model's reader. `hemawire.to_value(x, ctx)` calls its writer. Both operations are pure and can fail with `hemawire.Error`.
- The typed JSON `decode` and `encode` skip the tree for derived models and the library's own. They read the text into the value, or write the value as text, and fall back to the tree for errors, for repeated keys that the options resolve and for manual models. The results and errors are the same. See [the contract](architecture/contracts.md).
- `hemawire.required<T>(object, name, ctx)` checks the requested property before reading it. `Value.get` alone would select the last match. The helper ignores unrelated fields. See [the ID projection](../examples/reference.blood).
- `Context` carries a format, separate field and index segments, and an optional one-based line and byte column. An index starts at zero. Navigation clears old coordinates. A reader should attach the new coordinates only when known.
- `error.context.path()` distinguishes a literal key `$["a.b"]` from nested keys `$.a.b`. Errors contain categories and type information. Avoid logging the original input.

| Input for a required `u64` field | Outcome |
| --- | --- |
| `9007199254740993` or `18446744073709551615` | Exact integer |
| `18446744073709551616`, `-1` or `-0` | `Range` under Blood's unsigned integer rules |
| `"001"`, `null`, `true`, `1.0` or `1e2` | `Type` |
| Missing key | `Missing` |
| Same requested key twice | `DuplicateKey` |
| Malformed manually constructed token or mismatched object buffers | `Syntax` |

The example handles bytes with `std.json.Value.parse_bytes`. Syntax errors from that parser remain `std.json.Bad`. The adapter can use `Bad.location` when the original bytes are available. A model receiving only a DOM cannot infer the source line.

## Next compatibility checks

A separate workspace experiment confirmed that Blood 0.0.30 can expand a user-defined `@deriver` across packages for a simple named struct. The shipped trait supports manual implementations. Attribute handling, unknown field policy and generated code need their own tests before becoming public.

The [order fixtures](../examples/fixtures) describe the next milestone. The valid TOON table must retain the comma inside `"Ana, Silva"`, the UTF-8 name `João`, the order of rows and every digit of the ID. In the invalid table, `abc` begins at line 3, byte column 12. The current test supplies that position to the model. A future reader must discover it and must reject a short row before model conversion.

| Reference | Pinned source | Purpose |
| --- | --- | --- |
| [Blood 0.0.30](https://github.com/anomalyco/blood/tree/c28f09053cb2fdabfd3bd6ee6aa8222ad3614309) | MIT | Compiler, standard DOM, tests |
| [JSON RFC 8259](https://www.rfc-editor.org/rfc/rfc8259) | RFC 8259 | JSON grammar |
| [JSONTestSuite](https://github.com/nst/JSONTestSuite/tree/1ef36fa01286573e846ac449e8683f8833c5b26a/test_parsing) | MIT | 95 accept, 188 reject, 35 implementation-defined |
| [TOON 4.4](https://github.com/toon-format/spec/tree/d09c3d33e37389345a74bd96981eb96dd9be6c5e/tests/fixtures) | MIT | 160 encode and 404 decode fixtures, including 158 expected errors |

These are inventory counts. The external suites have yet to run. Track TOON cases by fixture path and index, honor per-case options and keep model errors separate from grammar errors.

## Accepted design for 0.1.0

The sections above describe what runs today. [The module contracts](architecture/contracts.md),
[the ownership map](architecture/ownership.md) and [the decisions](decisions/accepted.md) describe what 0.1.0 builds.
