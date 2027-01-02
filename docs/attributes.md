# Field attributes of derived models

`@derive(hemawire.Model)` reads these from each field of a struct with named fields, and `rename` and `alias` from each
variant of an [enum](#enums-without-data). [`rename_all`](#one-rule-for-every-name) goes on the type itself. They behave
the same in JSON and TOON.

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

## One rule for every name

`rename_all`, written on the struct itself, names every field at once.

```blood
@hemawire.Model(rename_all: "camelCase")
@derive(hemawire.Model)
pub struct Account {
    pub user_id: u64          // "userId"
    pub http_status: u64      // "httpStatus"
    @hemawire.Model(rename: "e_mail")
    pub email_address: str    // "e_mail": a written rename wins
}
```

| `rename_all` | `user_id` | `InReview` |
| --- | --- | --- |
| `"camelCase"` | `userId` | `inReview` |
| `"PascalCase"` | `UserId` | `InReview` |
| `"snake_case"` | `user_id` | `in_review` |
| `"SCREAMING_SNAKE_CASE"` | `USER_ID` | `IN_REVIEW` |
| `"kebab-case"` | `user-id` | `in-review` |

- The declared name is split into words at `_` and at capitals, so `HTTPCode` is `http` and `code`. Digits stay with
  the word before them: `sha256_sum` is `sha256` and `sum`. Only ASCII letters change case.
- Underscores at the start or end are dropped, so `type_` is `type`.
- On an enum, the rule names the variants.
- `rename` on a field or variant is used as written. So is `alias`: the rule never changes it, and it does not keep the
  declared name readable.
- The rule covers the fields of this type only. A nested model follows its own rule.
- Without `rename_all`, every name is the declared one.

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

- An unknown `rename_all` value, `rename_all` on a field or variant, and any other argument on the struct or enum
  itself.
- Two names that are equal after `rename_all`, such as `user_id` and `userId` under `camelCase`, and a name the rule
  leaves empty.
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
- flattening a nested model into its parent.

## How large a struct can be

The compiler gives a deriver a fixed step budget. With Blood 0.0.30, a derived struct of required `u64` fields compiles
up to about 175 fields: 175 with names such as `a1`, and a few more with longer names. Other field types and attributes
move the number. Past it, `blood check` fails with `step_budget_exceeded`. Split the struct into nested ones, or write
`to_value` and `from_value` by hand. Wide derived structs also take longer to compile.
