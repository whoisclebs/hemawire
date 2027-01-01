# Orders example

One `Order` model ([order.blood](order.blood)), converted in both directions ([main.blood](main.blood)):
JSON → orders → TOON and TOON → orders → JSON. The output it should print is in
[expected-output.txt](expected-output.txt). Tests of the packages live elsewhere.

## Run it in the workspace

From the repository root, with Blood 0.0.30:

```sh
blood run orders_demo.main --frozen
```

Compare the result with the expected output:

```sh
blood run orders_demo.main --frozen | diff - examples/orders/expected-output.txt
```
