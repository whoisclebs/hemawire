# E0: which TOON writer to use

Status: recommendation for [A1](https://github.com/whoisclebs/hemawire/issues/9). Issue: [#5](https://github.com/whoisclebs/hemawire/issues/5).

## Recommendation

Reuse the writer of [`davidbasilefilho/toon-blood`](https://github.com/davidbasilefilho/toon-blood/tree/eb945b8690ad6e22d0ce70709af8184fc415ddce) 0.1.0 behind a HemaWire adapter, and never go through its `f64` paths. The adapter turns each `std.json.Number.text` into canonical text and hands it over with `toon.raw_string`. `toon.encode` then writes it untouched and still chooses the layout, including tables.

This covers writing only. Reading is [R0](https://github.com/whoisclebs/hemawire/issues/6): the upstream decoder produces `f64` events and needs its own decision.

## What was compared

| Path | Description | Code |
| --- | --- | --- |
| A | `toon.Value.from_json`, then `toon.encode` | upstream, unchanged |
| B | ordered `std.json.Value`, our number text, `toon.encode` | [`adapter.blood`](../../experiments/toon_encode/adapter.blood) |
| C | ordered `std.json.Value`, our own narrow writer | [`own.blood`](../../experiments/toon_encode/own.blood) |

## Where A converts to `f64`

| Location in `toon-blood` | What happens |
| --- | --- |
| `src/value.blood:11` | `Value.Number` holds an `f64`, so a caller building a value from a `u64` has already converted it |
| `src/value.blood:35` | `Value.from_json` parses every number with `parse_f64_bytes` |
| `src/value.blood:83` and `src/encode.blood:282` | the writer formats that `f64` |
| `src/header.blood:112`, `src/events.blood:15` | the decoder does the same on the way in (out of scope here) |

## Precision by input

Each value was written as a one-item array. The table shows the item only. B and C gave the same text in every row.

| Input | A | B and C |
| --- | --- | --- |
| `9007199254740993` | `9007199254740992` | `9007199254740993` |
| `-9223372036854775808` | `-9223372036854776000` | `-9223372036854775808` |
| `18446744073709551615` | `18446744073709552000` | `18446744073709551615` |
| `18446744073709551616` | `18446744073709552000` | `18446744073709551616` |
| `0.1000000000000000000001` | `0.1` | `0.1000000000000000000001` |
| `123456789.123456789` | `123456789.12345679` | `123456789.123456789` |
| `1e400` | `null` | `1e+400` |
| `1e-400` | `0` | `1e-400` |
| `-0` | `0` | `0` |
| `1.50` | `1.5` | `1.5` |
| `1E3` | `1000` | `1000` |
| `1e-7` | `1e-7` | `1e-7` |
| `1e21` | `1e+21` | `1e+21` |

A loses data without reporting an error. TOON 4.4 section 2 lets an encoder lose precision outside its numeric domain, so this is allowed by the format and still unacceptable for HemaWire.

B and C keep every significant digit. Their numeric domain is any JSON number whose exponent is within one billion, and anything else is refused. They write exponent form below `1e-6` and from `1e21` up, as section 2 permits.

## Table selection

| Shape | A and B | C |
| --- | --- | --- |
| Flat objects with the same keys in any order | table, in the first row's key order | same |
| A column mixing number, string and null | table | same |
| A row missing a key | list | same |
| A nested object with the same keys in every row | table with a field group, `{id,c{n}}` | not covered |
| An array inside a row | list | not covered |
| `[{}]` | list | not covered |
| A table under an object key | `o[2]{id}:` | not covered |

Path B passes all 160 encode cases of TOON 4.4 (commit `d09c3d33`). The upstream suite for path A also passes on Blood 0.0.30. C was not run against that suite, since it only covers root arrays.

## Repeated keys

`toon.Value.Object` is a map, and `from_json` keeps only the last of two equal keys (`{"id":42,"id":43}` is written as `43`). The adapter walks the ordered DOM first and fails with `DuplicateKey`.

## Reuse and cost

| Need | Reuse | HemaWire implements | Estimate |
| --- | --- | --- | --- |
| Layout: tables, keyed tables, lists, nesting, delimiters, indent | `toon.encode` | nothing | none |
| Quoting and escaping of strings and keys | `toon.encode` | nothing | none |
| Canonical numbers from text | none | [`number.blood`](../../experiments/toon_encode/number.blood) | written (about 70 lines), C3 should move it to `core` |
| Ordered DOM to `toon.Value` | `toon.raw_string` | [`adapter.blood`](../../experiments/toon_encode/adapter.blood) | written (about 35 lines) |
| Public API and errors | none | `hemawire_toon.encode`, its options, and `hemawire.Error` for bad numbers and repeated keys, with paths | E1 to E3 |
| Own writer instead (path C) | nothing | everything in `encode.blood` and `text.blood` upstream | those are about 440 lines; the prototype covers a small part |

Keep `toon.Value` out of the public API, so that the writer can be replaced later.

Costs and risks of B:

- The tree is copied once into `toon.Value`. Time and memory were not measured ([E4](https://github.com/whoisclebs/hemawire/issues/38), [E5](https://github.com/whoisclebs/hemawire/issues/47)).
- The adapter has no paths in its errors yet.
- It relies on `Value.Raw` staying available. The dependency is pinned by commit in `package.lock`.
- `toon-blood` is Apache-2.0 and HemaWire is MIT. A dependency is fine; copying its files would require keeping the license and notices.
- Large numbers stay TOON numbers, not quoted strings. A consumer that reads numbers as `f64` will still round them.

## Compiler compatibility

These are separate from the output differences above.

- `toon-blood` 0.1.0 pins Blood 0.0.25 in `mise.toml`. Its library package and 12 tests pass on 0.0.30, and it works as a Git dependency from a `caps: []` package.
- Its workspace `blood check` passes on 0.0.25 and fails on 0.0.30 with `undeclared_dep` in `apps/toon-bench`. Consumers of the library are not affected.

## Reproduce

With Blood 0.0.30, Git and network access:

```sh
experiments/toon_encode/run.sh
```

It fetches the 160 cases, then runs `blood check`, `blood lint` and `blood test` (7 tests). The experiment is its own workspace, so the repository CI does not run it. Only Linux x86-64 with the native engine was run.
