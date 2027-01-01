# Field attributes of derived models

`@derive(hemawire.Model)` reads these from each field of a struct with named fields. They behave the same in JSON and TOON.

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
- An error inside a value read through an alias names the alias, which is what the input contains.
- Unknown keys are refused. `UnknownFields.Ignore`, an option of each decode call, ignores them.
- A value that is not an object is refused under both options.
- Fields are read in declaration order, and the first one that fails is reported.

## Refused when compiling

- Two fields sharing a name or alias, or an alias that repeats its own field's name.
- An empty `rename` or `alias`.
- `skip` without a default, or together with `rename`, `alias` or `omit_none`.
- `omit_none` on a field that is not `Option<T>`, or on one with a default: the missing key would read back as the default.
- `Option<Option<T>>`, and field types without a `hemawire.Model` impl (skipped fields need none).

A manual `impl hemawire.Model` can still call `required`, `optional` and `or_default` for the fields it wants.
[`qa/derive_policy/`](../qa/derive_policy/) checks this page from another package.
