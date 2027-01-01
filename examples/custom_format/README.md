# A format of your own

A test format with one token per line, built on the core alone. A `hemawire.Model` reads and writes it
with no JSON text and no TOON, and none of the library packages changes for it.

An adapter does what [`lines.blood`](lines.blood) does:

1. Check the input size with `hemawire.check_input`.
2. Parse into `std.json.Value`, keeping number tokens as written and members in order. Bound the depth
   while parsing.
3. Check the tree with `hemawire.check_tree` before a model reads it or a writer writes it.
4. Call `hemawire.from_value` and `hemawire.to_value`.

Every context it passes to the core is `hemawire.Context { format: .Named("lines") }`, so its errors
name the format:

```text
lines: Type at $.items[0].quantity: expected u64, found str
```

It is a demonstration, not a format to use.

```sh
blood test examples/custom_format
examples/custom_format/boundary.sh   # builds with only the core, and checks the adapters are out of reach
```
