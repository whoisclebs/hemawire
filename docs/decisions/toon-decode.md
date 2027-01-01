# TOON decoding: capture the number text in our own reader

Status: proposal from R0 ([#6](https://github.com/whoisclebs/hemawire/issues/6)), to be settled in A1. Checked with Blood 0.0.30 against TOON 4.4.

## Question

Can an existing Blood package hand us a table cell before its number becomes an `f64`, together with its line, column and row index?

## What the existing packages do

| Package | Number in Value and events | Position on failure | Can we intercept the token? |
| --- | --- | --- | --- |
| [davidbasilefilho/toon-blood](https://github.com/davidbasilefilho/toon-blood) 0.1.0 (`eb945b8`), TOON 4.4, Apache-2.0 | `f64` in both `toon.Value` and `toon.Event` | line and source line | **No.** `read_scalar` is private and converts before an event exists. Events carry no position. |
| [jimmystridh/toon-blood](https://github.com/jimmystridh/toon-blood) 0.1.0 (`3f65f17`), TOON 3.0, MIT | `std.json.Number` text. Exact inside `i64`/`u64`; other numbers go through `f64` | line | **No.** The token is rewritten inside a private parser. Value API only, with no event API. |

So in the 4.4 package `9007199254740993` reaches the caller as `9007199254740992`, and no adapter can undo that. The 3.0 package keeps that ID, but turns `18446744073709551616` into exponent notation (HemaWire would then report a type error instead of a range error), reports no column, path or row index, and implements an older version of the format. It also ships a command line `main` in the library, so a consumer has to grant `.Env`, `.Stdio` and `.Fs`, which conflicts with `caps: []`.

## Decision

1. Write HemaWire's own reader. Use neither package on the main path. The 4.4 package can still serve as a comparison for inputs whose numbers fit `f64` exactly.
2. **Capture the lexeme where a trimmed token is classified**, in the tokenizer, before any numeric conversion. An unquoted token that matches the JSON number grammar becomes `std.json.Value.Number(std.json.Number { text: token })`. The reader never calls `parse_f64`. Range and integer checks stay in the model.
3. **Take the position when the line is split**, from byte offsets in the original line, before trimming and unescaping. Lines count the original file, so comments, blank lines and CR do not shift them.
4. **Keep positions beside the value**, one `hemawire.Context` (format, `[row].field`, line, byte column) per cell. A missing cell points just past the last byte of its row.

## Evidence

[`experiments/toon_decode/row`](../../experiments/toon_decode/row) is a prototype of one root table with the comma delimiter.

Example 1, a large ID:

```text
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,abc
```

`$[0].id` reads as the `u64` `9007199254740993`. `abc` is rejected by the model at `$[1].total_cents`, line 3, byte column 12.

Example 2, a missing cell: with `  42,João` as the third line, the reader fails with `MissingCell` at `$[1].total_cents`, line 3, byte column 11 (`ã` takes two bytes).

The two `probe_*` packages pin the behaviour in the table above, so a newer revision that changes it shows up as a failing test.

```sh
for p in row probe_v44 probe_v30; do
  (cd experiments/toon_decode/$p && blood check && blood lint && blood test)
done
```

Results on Linux x86-64: `row` 7 of 7 tests passed, `probe_v44` 3 of 3, `probe_v30` 3 of 3. These packages are outside the workspace, so CI does not run them. Only `probe_*` fetch third-party code, and no third-party code was copied.

## Open points for A1

- **`required` loses the position.** `Context.field` drops coordinates, so `hemawire.required<T>` reports the right path with no line. The mapper needs to look positions up by path or node while it walks the value. A test in the prototype pins this.
- **`-0`.** TOON decodes it as zero. The core rejects `-0` for `u64` as out of range. The reader keeps the text, so A1 decides which rule applies to TOON input.
- **Columns are bytes**, as `hemawire.Position` already defines them. Editors that count characters will differ on lines with accents.

## Not covered by the prototype

Nested objects and lists, keyed tables, field groups, quoted field names, `\uXXXX`, tab and pipe delimiters, strict and permissive modes, blank lines inside a table (an error in TOON, skipped here), the rule that tells a row from a following field, and resource limits. These belong to R1 to R4. No TOON conformance case was run.
