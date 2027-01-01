# JSON against RFC 8259 (J3)

```sh
qa/json/run.sh            # compare with report.md
qa/json/run.sh --update   # rewrite report.md
```

[`report.md`](report.md) lists all 318 files of JSONTestSuite `test_parsing` once, with three answers per file:

| Column | What runs | Question |
| --- | --- | --- |
| `std.json` | `std.json.Value.parse_bytes` alone | What does the upstream parser do? |
| Adapter, Cause | `hemawire_json.decode_value_bytes` with default options | Is the text one document within the limits? |
| Tree policy | `hemawire.check_tree` on an accepted document | May it reach a model? |

Typed `decode` runs all of the adapter read and the tree policy before the model.

## Policy for the `i_` files

RFC 8259 leaves these to the implementation.

| Input | Answer | Who decides |
| --- | --- | --- |
| Huge, tiny or very long numbers | Accepted, text unchanged. An integer field out of range fails with `Range`. An `f64` field rounds, and fails with `Range` if the result is not finite | Adapter keeps, model converts |
| Escaped surrogate without its pair | Rejected | Adapter ([decision 8](../../docs/decisions/accepted.md)). `std.json.Value` alone accepts and writes U+FFFD in its place |
| Invalid UTF-8, UTF-16, byte order mark | Rejected | `std.json` |
| Nesting above 128 | Rejected with `Limit` | Adapter limit, equal to the `std.json` default |

## Findings about `std.json`

- No `y_` file is rejected and no `n_` file is accepted, with or without the adapter.
- `std.json.Value` changes a lone surrogate to U+FFFD without an error. RFC 8259 allows an implementation to accept
  such a string, so the report keeps `std.json` as `accept` and attributes the rejection to the adapter.

## Limits of this report

The other limits, `max_bytes` (16 MiB) and `max_members` (10,000), are not reached by the corpus. Their tests are in
`json/`. A `Limit` answer says nothing about the syntax past the point where the limit stopped the read.
The corpus ran through a native build on Linux x86_64. Wasm was not run.
