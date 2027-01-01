# Generative tests of the TOON writer

`qa/encode_properties/run.sh`, with Blood and Clang on `PATH`. `ci/check.sh` runs it.

The tests draw records from a random shape and compare the whole output of `hemawire_toon.encode_value` with a text
built by [model.blood](model.blood). The model does not call the writer. It knows which form to expect because it
made the change itself, and every string and key it uses has its TOON spelling written by hand.

| Test | What it holds |
| --- | --- |
| Records of one shape | One table, with the header in the first row's order, at any depth of column groups |
| One row of another shape | The same records are a table, and become a list when one row changes: a key missing, added or renamed, a scalar turned into a group, a group into a scalar, a list or an empty object in a cell, or a row that is not an object. The change goes in the last, the first and any row |
| The model itself | Both forms of one record, written out by hand |

Delimiter, indentation from 1 to 4, and the list at the root or under a key vary too. Keyed tables, lists of lists
and lists of objects inside a row are not generated. [`emit_form_tests.blood`](../../toon/emit_form_tests.blood) and the
conformance suites hold fixed cases of them.

`SEEDS=0:2000 qa/encode_properties/run.sh` widens the sweep. A failure prints a `blood test --replay` token with a
reduced case.
