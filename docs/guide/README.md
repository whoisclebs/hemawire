# Data rules and diagnostics

[Resumo em português](resumo.pt-BR.md) · [What is tested and what is planned](../compatibility/README.md)

How HemaWire treats numbers, `null`, repeated keys and errors, with JSON and TOON side by side. Each section names
the test it comes from, in [guide_tests.blood](tests/guide_tests.blood). Run them all with `docs/guide/run.sh`.

The examples use this model.

```blood
@derive(hemawire.Model)
pub struct Order {
    pub id: u64
    pub customer: str
    pub total_cents: u64
}
```

## The same data in JSON and TOON

`hemawire_json.decode<Vec<Order>>` reads this document.

```json
[{"id":9007199254740993,"customer":"Ana, Silva","total_cents":1990},{"id":42,"customer":"João","total_cents":3500}]
```

`hemawire_toon.encode<Vec<Order>>` writes the same orders as a table. Field names appear once, and `Ana, Silva` is
quoted because the comma separates cells.

```toon
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
```

Reading the table and writing JSON gives the first document back, byte for byte.

Test: `one model reads and writes both formats`.

## Find the field, fix it

Here the second order has text where a number belongs.

```toon
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,abc
```

`decode` fails with a `hemawire.Error`:

| Part | Value |
| --- | --- |
| `kind` | `Type` |
| `context.path()` | `$[1].total_cents` |
| `expected`, `found` | `u64`, `str` |
| `context.position` | line 3, column 12 |

`error.report()` puts the same parts on one line, for logs.

```text
toon: Type at $[1].total_cents (line 3, column 12): expected u64, found str
```

The path counts orders from 0. Lines and columns count from 1, and columns count bytes, so `ã` takes two. Replace
`abc` with the number of cents and the document reads.

```toon
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
```

The JSON mistake below gives the same kind of error at `$[0].total_cents`. A number in quotes is a string, and
HemaWire does not convert it. Remove the quotes.

```json
[{"id":42,"customer":"João","total_cents":"3500"}]
```

In JSON it is at line 1, column 44. A syntax error from either reader can carry a position, and an error from the
model carries one in both formats. A value that is not in the document, such as a missing field, takes the position
of its nearest ancestor.

The error holds no field value and no copy of the document. Its path does contain member names, which come from the
input for maps and unknown fields. `report()` cuts each name after
64 bytes, and `context.path()` keeps it whole.

Tests: `a wrong field is reported and can be corrected`, and for the missing value in errors
[`a cell error keeps the path and the column, never the value`](../../toon/read_table_tests.blood).

## Which numbers fit

A number stays a token of text until the model converts it, so no integer passes through `f64`.

```json
{"id":18446744073709551615,"customer":"Caio","total_cents":0}
```

That is the largest `u64`, and it reads exactly. These three do not.

```json
{"id":18446744073709551616,"customer":"Caio","total_cents":0}
{"id":-1,"customer":"Caio","total_cents":0}
{"id":1.0,"customer":"Caio","total_cents":0}
```

| `id` | Error at `$.id` |
| --- | --- |
| `18446744073709551616` | `Range` |
| `-1` | `Range` |
| `1.0` | `Type`, because an integer field takes no fraction or exponent |

`i64` covers `-9223372036854775808` to `9223372036854775807`. `f64` fields round to the nearest value and accept only
finite results. [Numbers](../numbers.md) has the boundaries for each type.

Writing an `f64` that is NaN or infinite fails with `Range`. To write `null` instead, ask for it on that call, with
`hemawire_json.encode(value, .{ non_finite: .Null })` or the same option of `hemawire_toon.encode`. The original value
is lost, and the `null` does not read back into a plain `f64` field: declare it as `Option<f64>`, which reads `None`.
The option acts in the `f64` model, so a manual model that builds its own number with `std.json.Value.from_f64` already
writes `null` with or without it. Tests:
[`non-finite numbers are written as null when the call asks for it`](../../json/typed_tests.blood), and the one with
the same name [for TOON](../../toon/typed_tests.blood).

Tests: `the numeric domain of u64`, and for `i64` and `f64` the
[scalar](../../core/scalar_tests.blood) and [number](../../core/number_tests.blood) tests.

## Sending IDs to JavaScript

JavaScript reads JSON numbers as doubles. `JSON.parse("9007199254740993")` returns `9007199254740992`, which is
another ID. HemaWire cannot control how another program reads a number, so send IDs that may exceed `2^53 − 1` as
strings.

```json
{"id":"9007199254740993","total_cents":1990}
```

HemaWire never turns a number into a string by itself. Give the ID its own type and write the two functions of the
model by hand. The derive then uses it like any other field.

```blood
pub struct OrderId {
    pub value: u64
}

impl hemawire.Model for OrderId {
    fn to_value(x: Self, _ctx: hemawire.Context) -> std.json.Value fails { hemawire.Error } {
        .Str("${x.value}")
    }

    fn from_value(value: std.json.Value, ctx: hemawire.Context) -> OrderId fails { hemawire.Error } {
        let text = hemawire.from_value<str>(value, ctx)?
        // Reuse the integer rules: no fraction, exponent or leading zero, and no overflow.
        OrderId { value: hemawire.from_value<u64>(.Number(std.json.Number { text }), ctx)? }
    }
}

@derive(hemawire.Model)
pub struct PublicOrder {
    pub id: OrderId
    pub total_cents: u64
}
```

In TOON the quotes keep it a string.

```toon
id: "9007199254740993"
total_cents: 1990
```

With this model, both of these fail at `$.id`: a leading zero, and a bare number where a string is expected.

```json
{"id":"042","total_cents":0}
{"id":42,"total_cents":0}
```

Test: `an ID above 2^53 - 1 travels as a string`.

## `null` and missing fields

```blood
@derive(hemawire.Model)
pub struct Profile {
    pub name: str
    pub nickname: Option<str>
}
```

An `Option` field is `None` whether its key is missing or holds `null`.

```json
{"name":"Ana"}
{"name":"Ana","nickname":null}
```

Writing `None` produces `null`, so the first document is written back as the second. With
`@hemawire.Model(omit_none: true)` on the field, `None` leaves the key out, and the second document is written back as
the first.

A field can also declare a default, which replaces only a missing key. [Field attributes](../attributes.md) lists
defaults, `rename`, `rename_all` (one rule such as `camelCase` for the whole model), `alias` and `skip`.

A field that is not an `Option` and has no default needs a value.

```json
{"name":null}
{}
```

The first fails with `Type` at `$.name`, expecting `str` and finding `null`. The second fails with `Missing` at the
same path.

Test: `null and missing in derived models`.

## Repeated and unknown keys

By default the typed `decode` refuses a repeated key in either format, with `DuplicateKey` at its path.

```json
{"name":"Ana","name":"Bia"}
```

```toon
name: Ana
name: Bia
```

The `duplicates` option of each decode call chooses what happens instead:

| `duplicates` | The two documents above read as |
| --- | --- |
| `.Reject` (default) | `DuplicateKey` |
| `.KeepFirst` | `Ana` |
| `.KeepLast` | `Bia` |

Dropping a value loses data without a word, so keep the default for data you did not write.

- The kept value takes the place of the first occurrence, which matters for the order of a `std.Map`.
- A field given by both its name and its alias follows the same option. "First" and "last" are decided by where each of
  the two keys first appears, so in `name`, `alias`, `name` the alias is the last.
- A discarded value must still be well formed, but no model reads it.
- In TOON the option also covers keyed table entries and repeated column names. `.KeepFirst` and `.KeepLast` then
  accept, even with `strict: true`, documents that TOON 4.4 refuses.
- TOON has one more case: with `strict: false`, `.Reject` does not reject a repeated key or column. The reader keeps
  the last value, as section 14.4 of the specification requires.

The dynamic `hemawire_json.decode_value` keeps repeated keys whatever the option says, as JSON allows them, and
`encode_value` refuses to write them. The dynamic `hemawire_toon.decode_value` follows the option.

Derived models also refuse a key they do not declare, with `Unknown` at `$.age` here. A misspelled optional field
would otherwise disappear without a word. Pass `.{ unknown: .Ignore }` to `decode` to accept it.

```json
{"name":"Ana","age":30}
```

A model written by hand refuses unknown keys only if it calls `hemawire.deny_unknown`.

Tests: `repeated and unknown keys`, plus
[`repeated keys, entries and columns follow the option in both modes`](../../toon/typed_tests.blood) for TOON,
[`repeated keys survive a read and are refused by a write`](../../json/value_tests.blood) for the dynamic calls and
[`an unknown field follows the option of each call`](../../json/typed_tests.blood) for manual models.

## Indented JSON

JSON is written compact. Set `indent` on the encode options for one member or element per line.

```blood
let text = hemawire_json.encode<Order>(order, .{ indent: 2 })?
```

```json
{
  "id": 9007199254740993,
  "customer": "Ana, Silva",
  "total_cents": 1990
}
```

`encode_value` takes the same option. Numbers and strings are written as in compact output, and there is no final
newline. `0`, the default, writes compact JSON, and values above 256 write 256 spaces.

Test: `indented JSON keeps every digit`.

## When two documents are equal

Compare what the model holds, not the text. `1.500` and `15e-1` are the same number, and
`hemawire.canonical_number` returns the same text for both. `9007199254740992` and `9007199254740993` differ.

```json
{"amount":1.500}
```

Read into an `f64` field and written as TOON, it becomes canonical.

```toon
amount: 1.5
```

The dynamic JSON reader and writer keep `1.500` as written.

The order of members does not matter to a derived model, and its output follows the order of the declaration. Both
documents below read as the same order, and writing it gives the second.

```json
{"total_cents":1990,"customer":"Ana, Silva","id":9007199254740993}
{"id":9007199254740993,"customer":"Ana, Silva","total_cents":1990}
```

A `std.Map<str, V>` keeps the order of its input.

Tests: `equivalence is by value, not by spelling`, and
[`maps keep source order`](../../core/collection_tests.blood).
