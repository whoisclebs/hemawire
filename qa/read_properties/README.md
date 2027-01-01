# Generated reader cases (R4)

```sh
qa/read_properties/run.sh   # Blood 0.0.30 and Clang on PATH
```

Every generator takes a seed, so a failure names the case that repeats it. The tests use the public API only.

| File | What it checks |
| --- | --- |
| `positions_tests.blood` | 300 documents for each of six defects (empty cell, short row, extra cell, wrong type, wrong count, wrong inline element) under 0 to 3 objects, with LF, CRLF, a byte order mark, comments and non-ASCII keys. Kind, path, line and byte column have to match |
| `limits_tests.blood` | `max_depth` for objects, lists and field groups, `max_members` for fields, entries and columns, declared lengths up to 10^26, and the exact item where the 64 MiB of position paths run out |
| `hostile_tests.blood` | 16,000 damaged documents, each read strict, permissive and with small limits. Each ends in a value or a `hemawire.Error`, and a reported position is inside the input |

One behaviour worth knowing: with a tab as delimiter, a row that starts with an empty cell starts with a tab, which
strict mode refuses as indentation. Writing the cell as `""` avoids it.

Resource measurements are in [bench/decode](../../bench/decode/README.md).
