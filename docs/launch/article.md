# Draft: Keeping every digit, and naming the wrong field

`9007199254740993` is 2^53 + 1, the first positive integer that a 64-bit float cannot hold. A reader that takes
every number through `f64` turns it into `9007199254740992`. If that number is an order ID, you now have a
different order.

HemaWire is a typed serialization library for [Blood](https://github.com/anomalyco/blood). It reads numbers from
their original digits, and when a value does not fit the model it tells you which field, in which item.

## One model, two formats

You declare a struct once and add `@derive(hemawire.Model)`. The same model reads and writes JSON and
[TOON](https://github.com/toon-format/spec/blob/v4.4.0/SPEC.md), a text format in which a list of similar objects
becomes a table with the field names written once. The complete, tested program is in the
[README](../../README.md#use-hemawire-in-your-project).

## Errors you can act on

Errors from a model carry a line and a column in JSON and in TOON. A TOON table with text where a number
belongs produces this report:

```text
toon: Type at $[1].total_cents (line 3, column 12): expected u64, found str
```

It names the second order, the field, the position and both types. It does not copy the value, so it can go to a
log. The [guide tests](../guide/tests/guide_tests.blood) pin this line.

## What is strict, and what you can change

A field the model does not declare, or a field that appears twice, is an error by default. Each decode call can
ignore unknown fields, or keep the first or the last of a repeated one. On the way out, one rule can name every
field, JSON can be indented, and NaN and infinity can be written as `null`.

## What it is not, yet

HemaWire is pre-1.0. Enums with data, `flatten`, generic derived types and incremental reading are not supported.
It does not claim full TOON conformance, because by default NaN and infinity fail instead of becoming `null`. Windows is
untested. The [compatibility page](../compatibility/README.md) links each claim to its test.
