# TOON 4.4 read cases (R3)

All 404 read cases of the pinned suite pass (`toon-format/spec` at `d09c3d33e37389345a74bd96981eb96dd9be6c5e`), with
Blood 0.0.30 on Linux x86_64. Repeat with `qa/gates/contracts/run.sh`, which writes `build/gate-01-toon.json`.

| Fixture file | Values | Expected errors | Passed | Failed or pending |
| --- | ---: | ---: | ---: | ---: |
| `decode/arrays-nested.json` | 25 | 1 | 26 | 0 |
| `decode/arrays-primitive.json` | 17 | 0 | 17 | 0 |
| `decode/arrays-tabular.json` | 22 | 2 | 24 | 0 |
| `decode/blank-lines.json` | 13 | 11 | 24 | 0 |
| `decode/comments.json` | 13 | 2 | 15 | 0 |
| `decode/delimiters.json` | 25 | 0 | 25 | 0 |
| `decode/indentation-errors.json` | 7 | 28 | 35 | 0 |
| `decode/numbers.json` | 15 | 0 | 15 | 0 |
| `decode/objects-keyed.json` | 16 | 2 | 18 | 0 |
| `decode/objects.json` | 50 | 0 | 50 | 0 |
| `decode/primitives.json` | 21 | 0 | 21 | 0 |
| `decode/root-form.json` | 5 | 8 | 13 | 0 |
| `decode/validation-errors.json` | 0 | 103 | 103 | 0 |
| `decode/whitespace.json` | 17 | 1 | 18 | 0 |
| **Total** | 246 | 158 | 404 | 0 |

An expected error counts as passed when the reader refuses the document. The suite does not fix error categories, paths
or positions; those are pinned by the `toon/read_*_tests.blood` files. `strict: false` applies only the recoveries of
TOON 4.4 section 14.4. Resource limits under hostile input are the subject of
[#39](https://github.com/whoisclebs/hemawire/issues/39).
