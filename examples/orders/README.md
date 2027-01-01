# Orders example

One `Order` model ([order.blood](order.blood)), converted in both directions ([main.blood](main.blood)):
JSON → orders → TOON and TOON → orders → JSON. The output it should print is in
[expected-output.txt](expected-output.txt). Tests of the packages live elsewhere.

## Status: does not run yet

The example is written against the [accepted contracts](../../docs/architecture/contracts.md). Parts of them are still
being built:

| Used here | Issue |
| --- | --- |
| `@derive(hemawire.Model)` | #19 |
| `hemawire_json.decode` and `encode` | #20 |
| `hemawire_toon.decode` and `encode` | #26, on top of #22 and #23 |

For that reason `examples/orders` is not a workspace member yet. Issue #26 adds it.

## Run it in the workspace

Once it is a member (`"examples/orders"` in `members` of [workspace.blood](../../workspace.blood)), run from the
repository root, with Blood 0.0.30:

```sh
blood run orders_demo.main --frozen
```

Compare the result with the expected output:

```sh
blood run orders_demo.main --frozen | diff - examples/orders/expected-output.txt
```
