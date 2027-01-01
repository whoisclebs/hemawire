# Field attributes of derived models

`@derive(hemawire.Model)` reads these from each field of a struct with named fields, and `rename` and `alias` from each
variant of an [enum](#enums-without-data). They behave the same in JSON and TOON.

```blood
@derive(hemawire.Model)
pub struct Job {
    pub id: u64
    @hemawire.Model(rename: "jobName", alias: "title")
    pub name: str
    @hemawire.Model(omit_none: true)
    pub tag: Option<str>
    pub retries: u64 = 3
    @hemawire.Model(skip: true)
    pub secret: str = "local"
}
```

| Written on the field | Effect on reading | Effect on writing |
| --- | --- | --- |
| nothing, type `T` | the key is required | the key is written |
| nothing, type `Option<T>` | a missing key and `null` are `None` | `None` is written as `null` |
| a default, `= d` | a missing key gives `d` | the key is written |
| `rename: "x"` | the key is `x` | the key is `x` |
| `alias: "y"` | `y` is accepted too | never written |
| `omit_none: true` | as for `Option<T>` | `None` leaves the key out |
| `skip: true`, with a default | takes the default; the key is unknown | never written |

## What each input gives

| Field | Missing | `null` | `0` or `""` | Two assignments |
| --- | --- | --- | --- | --- |
| `T` | `Missing` | `Type` | the value | `DuplicateKey` |
| `Option<T>` | `None` | `None` | `Some(value)` | `DuplicateKey` |
| `T = d` | `d` | `Type` | the value | `DuplicateKey` |
| `Option<T> = d` | `d` | `None` | `Some(value)` | `DuplicateKey` |

- A default replaces only a missing key. It is the field's own declared default, so no attribute asks for it.
- Each field has one alias at most. The name and the alias together count as two assignments, reported on the name.
- `duplicates`, an option of each decode call, can keep the first or the last of two assignments instead of failing
  with `DuplicateKey`. See the [guide](guide/README.md#repeated-and-unknown-keys).
- An error inside a value read through an alias names the alias, which is what the input contains.
- Unknown keys are refused. `UnknownFields.Ignore`, an option of each decode call, ignores them.
- A value that is not an object is refused under both options.
- Fields are read in declaration order, and the first one that fails is reported.

## Enums without data

An enum whose variants carry no data is written as the variant name, in a string.

```blood
@derive(hemawire.Model)
pub enum Status {
    Open,
    @hemawire.Model(rename: "paid-in-full", alias: "paid")
    Paid,
}
```

- `Status.Open` is `"Open"`. `rename` changes the name in both directions, and `alias` adds one that is only read.
- Names are compared exactly, so `"open"` is not `"Open"`.
- Any other string fails with `Type`, found `unknown variant`. Another JSON type, `null` included, also fails with
  `Type`. The error lists the accepted names and never repeats the input.
- An `Option` of an enum reads `null` as `None`.

## Refused when compiling

- An enum with a variant that carries data, and `skip` or `omit_none` on a variant. Enum names and aliases follow
  the same rules as field names.

- Two fields sharing a name or alias, or an alias that repeats its own field's name.
- An empty `rename` or `alias`.
- `skip` without a default, or together with `rename`, `alias` or `omit_none`.
- `omit_none` on a field that is not `Option<T>`, or on one with a default: the missing key would read back as the default.
- `Option<Option<T>>`, and field types without a `hemawire.Model` impl (skipped fields need none).

A manual `impl hemawire.Model` can still call `required`, `optional` and `or_default` for the fields it wants.
[`qa/derive_policy/`](../qa/derive_policy/) and [`qa/derive_diagnostics/`](../qa/derive_diagnostics/) check this page
from another package.

## Not derived in 0.1.0

These need a hand-written `impl hemawire.Model`, or are not supported:

- enums with data, such as `Paid { at: u64 }`, and any tagged union form;
- generic structs and enums;
- maps with keys other than `str` (`std.Map<str, V>` keeps the order of its input);
- flattening a nested model into its parent, and renaming every field by one rule.
