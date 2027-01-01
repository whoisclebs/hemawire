# Converting between JSON and TOON without a model

No struct is declared. Both adapters read into and write from `std.json.Value`, so converting is one read and one
write ([convert.blood](convert.blood)).

From the repository root, with Blood 0.0.30:

```sh
blood run convert_demo.main --frozen
```

It converts this document, whose second row lists its keys in another order:

```json
{"store":"Recife","orders":[{"id":9007199254740993,"total":1.50},{"total":2,"id":42}]}
```

to TOON:

```toon
store: Recife
orders[2]{id,total}:
  9007199254740993,1.5
  42,2
```

and back to JSON:

```json
{"store":"Recife","orders":[{"id":9007199254740993,"total":1.5},{"id":42,"total":2}]}
```

## Same value, different bytes

The result is not the input, byte for byte:

- `1.50` became `1.5`. TOON 4.4 writes numbers in one canonical form. The digits that carry value are all kept:
  `9007199254740993` is 2^53 + 1, which a reader that goes through `f64` would change. `hemawire.canonical_number`
  compares two tokens by value.
- The second row was `{"total":2,"id":42}` and came back as `{"id":42,"total":2}`. A TOON table has one header, taken
  from the first row, and every row is read in that order.

`equivalent` in [convert.blood](convert.blood) checks what does survive: numbers by value, object members by key in
any order, and list items in order.

```text
same bytes: false
same value: true
```

A dynamic JSON read keeps number tokens as written, so JSON to JSON keeps `1.50`.

## Repeated keys

JSON allows a repeated key, and `hemawire_json.decode_value` keeps every occurrence. `json_to_toon` calls
`hemawire.check_tree` before converting, so the document is refused and no value is dropped:

```text
repeated key: json: DuplicateKey at $.total: expected one field, found duplicate
```

In the other direction the default strict TOON read refuses repeated keys. `strict: false` keeps the last value
instead, which loses data, so `toon_to_json` does not offer it.

## Checking it

[convert_tests.blood](convert_tests.blood) runs with `blood test --frozen`. [qa/transcode/run.sh](../../qa/transcode/run.sh)
compares the program and this page with [expected-output.txt](expected-output.txt), then converts the JSONTestSuite
and TOON suite documents, and generated trees, there and back.
