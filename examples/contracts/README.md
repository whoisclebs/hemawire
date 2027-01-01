# The order demo

One `Order`, two formats. This is the example the first milestone is measured against.

## Proposed API (does not compile yet)

```blood
@derive(hemawire.Model)
pub struct Order {
    pub id: u64
    pub customer: str
    pub total_cents: u64
}

let orders = hemawire_json.decode<Vec<Order>>(input)?
let table = hemawire_toon.encode(orders)?
let restored = hemawire_toon.decode<Vec<Order>>(table)?
let output = hemawire_json.encode(restored)?
```

## Files

| Input | Expected result |
| --- | --- |
| [orders.json](orders.json) | Writes exactly [orders.toon](orders.toon) |
| [orders.toon](orders.toon) | Reads back to the data in `orders.json` |
| [bad-type.toon](bad-type.toon) | `Type` at `$[1].total_cents`, line 3, byte column 12, expected `u64`, found `str` |
| [bad-type.json](bad-type.json) | `Type` at `$[1].total_cents`, expected `u64`, found `str` |

[expected.json](expected.json) states the same results in a form a test runner can load. The four input files are byte copies of the ones in [fixtures](../fixtures). The expected results were written by hand, not produced by HemaWire.

The data covers a comma inside a name (`Ana, Silva`), a non-ASCII name (`João`) and an ID that an `f64` would round (`9007199254740993`).

## What runs today

[order_tests.blood](order_tests.blood) maps the full `Order` by hand over `std.json.Value` and runs the same data through `@derive(std.Json)`.

```sh
blood test examples
```

It covers JSON only. Nothing here reads or writes TOON, and no test loads the files above: the inputs are repeated inline.

[Reference](../reference.blood) is a smaller thing than this `Order`: it reads and writes the `id` alone.

The API decision and the comparison with `std.Json` and Sera are in [docs/decisions/api.md](../../docs/decisions/api.md).
