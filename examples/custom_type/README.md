# A type with its own rule

`AccountId` is written as `AC-<number>-<check>`, where `check` is the number modulo 97 in two digits.
It implements [`hemawire.Model`](../../core/model.blood) by hand, and that one implementation works
through `hemawire_json` and `hemawire_toon`, alone or inside a derived struct.

- [`account_id.blood`](account_id.blood): the type and its two functions.
- [`account_id_tests.blood`](account_id_tests.blood): round trips in both formats, and each broken rule
  refused at the path of the field. TOON errors also carry the line and column.

```sh
blood test examples/custom_type
```
