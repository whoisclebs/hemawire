<p align="center">
  <a href="https://github.com/whoisclebs/hemawire"><img src="docs/assets/hemawire.svg" alt="HemaWire" width="236"></a>
</p>

<p align="center">
  <strong>Typed serialization for <a href="https://github.com/anomalyco/blood">Blood</a>.</strong><br>
  Keep every digit of a 64-bit ID and see exactly which field failed.
</p>

<p align="center">
  <a href="https://github.com/anomalyco/blood/releases/tag/v0.0.30"><img alt="Blood 0.0.30" src="https://img.shields.io/badge/Blood-0.0.30-d43121?labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/actions/workflows/ci.yml?query=branch%3Amain"><img alt="CI on main" src="https://img.shields.io/github/actions/workflow/status/whoisclebs/hemawire/ci.yml?branch=main&amp;label=CI&amp;labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/whoisclebs/hemawire?style=flat&amp;color=9c6200&amp;labelColor=24292f"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/github/license/whoisclebs/hemawire?color=38675b&amp;labelColor=24292f"></a>
</p>

<p align="center">
  <a href="#get-started">Get started</a> ·
  <a href="#use-hemawire-in-your-project">Install</a> ·
  <a href="examples/">Examples</a> ·
  <a href="docs/architecture.md">Architecture</a> ·
  <a href="CONTRIBUTING.md">Contribute</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center"><strong>English</strong> · <a href="README.pt-BR.md">Português</a> · <a href="README.es.md">Español</a></p>

## Why HemaWire?

- **Exact integers.** The order ID `9007199254740993` rounds to `9007199254740992` as an `f64`. HemaWire reads the original digits as a `u64`.
- **Errors with a path.** A `Range` error at `$[1].id` tells you the second order’s ID falls outside the range of a `u64`.
- **Read just the fields you need.** The [`Reference` model](examples/reference.blood) takes only `id` from each order. It checks that the field appears exactly once, even when you skip `customer` and `total_cents`.

> HemaWire is pre-1.0 and has no release yet. `@derive(hemawire.Model)` works on structs with named fields, with [`rename`, `rename_all`, `alias`, defaults, `omit_none` and `skip`](docs/attributes.md), and on [enums without data](docs/attributes.md#enums-without-data). You can also implement `hemawire.Model` by hand. Typed `decode` and `encode` work for JSON and TOON. The TOON codec targets `toon-spec: 4.4`, with one exception: NaN and infinity fail instead of becoming `null`, unless the call sets `non_finite: .Null`, so HemaWire does not claim full TOON conformance ([what is tested](docs/compatibility/README.md)).

<details>
<summary>Compatibility with Blood 0.0.30</summary>

| Target | What we’ve tested |
| --- | --- |
| Linux x86-64 | Tests, order example and benchmark, in CI |
| WebAssembly (`wasm32-unknown`) | [Typed JSON and TOON of one order](qa/gates/rc/wasm/main.blood) and [one order ID](examples/smoke.blood), with no host imports |
| Linux arm64 and macOS Apple silicon | [Package tests and order samples](.github/workflows/candidate.yml), in CI |
| Windows | Experimental in Blood, untested here |

Blood is pre-alpha. Its ownership checker has known limitations and its native cryptography and TLS are unaudited.

</details>

## Get started

Install [Blood 0.0.30](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started) and Clang 16 or later on Linux x86-64. Run the order example from the repository root.

```sh
git clone https://github.com/whoisclebs/hemawire.git
cd hemawire
blood run orders.main
```

You should see `First order ID: 9007199254740993`. Compare the last digit with Ana’s ID in [orders.json](examples/fixtures/orders.json).

Blood’s `std.json.Value` keeps the original number text. HemaWire checks that `id` appears exactly once and that its value fits a `u64`. If another system reads every number as a double, agree on a string format for IDs above `2^53 − 1`.

## What if an order has two IDs?

```json
{"id":42,"id":43}
```

Blood’s `order.get("id")` returns `43`. HemaWire’s `required<u64>` reports `DuplicateKey` at `$.id`.

| Order | Result of reading `id` as a `u64` |
| --- | --- |
| `{"id":42}` | `42` |
| `{}` | `Missing` at `$.id` |
| `{"id":"042"}` | `Type` at `$.id` |
| `{"id":18446744073709551616}` | `Range` at `$.id` |

## Use HemaWire in your project

In an empty directory, save this as `package.blood`. All three packages come from the same commit. If you use only one format, declare only its adapter.

<!-- manifest -->
```blood
Package {
    name: "demo"
    toolchain: "0.0.30"
    caps: []
    deps: [
        Dep {
            name: "hemawire"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "7b8911e2ba16f29f2b1fd7f21d960958055d07e7e535cec7d420e346ad9daf76"
                path: "core"
            }
        },
        Dep {
            name: "hemawire_json"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "7b8911e2ba16f29f2b1fd7f21d960958055d07e7e535cec7d420e346ad9daf76"
                path: "json"
            }
        },
        Dep {
            name: "hemawire_toon"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "7b8911e2ba16f29f2b1fd7f21d960958055d07e7e535cec7d420e346ad9daf76"
                path: "toon"
            }
        },
    ]
}
```

Save this as `main.blood`. It converts two orders, reports a wrong field in both formats and shows the options for names, input and output.

<!-- demo -->
```blood
namespace demo

@derive(hemawire.Model)
pub struct Order {
    pub id: u64
    pub customer: str
    pub total_cents: u64
}

@hemawire.Model(rename_all: "camelCase")
@derive(hemawire.Model)
pub struct Reading {
    pub sensor_id: u64
    pub last_value: f64
}

test "convert orders from JSON to a TOON table and back" {
    let json = r#"[{"id":9007199254740993,"customer":"Ana, Silva","total_cents":1990},{"id":42,"customer":"João","total_cents":3500}]"#
    let table = "[2]{id,customer,total_cents}:\n  9007199254740993,\"Ana, Silva\",1990\n  42,João,3500"

    let orders = hemawire_json.decode<Vec<Order>>(json)?
    assert hemawire_toon.encode<Vec<Order>>(orders)? == table

    let back = hemawire_toon.decode<Vec<Order>>(table)?
    assert hemawire_json.encode<Vec<Order>>(back)? == json
}

test "find the wrong field" {
    let wrong = "[2]{id,customer,total_cents}:\n  9007199254740993,\"Ana, Silva\",1990\n  42,João,abc"
    let result: std.Result<Vec<Order>, hemawire.Error> = try hemawire_toon.decode<Vec<Order>>(wrong)
    assert result is .Err(err) && err.report() == "toon: Type at $$[1].total_cents (line 3, column 12): expected u64, found str"

    let quoted = r#"[{"id":42,"customer":"João","total_cents":"3500"}]"#
    let read: std.Result<Vec<Order>, hemawire.Error> = try hemawire_json.decode<Vec<Order>>(quoted)
    assert read is .Err(json) && json.report() == "json: Type at $$[0].total_cents (line 1, column 44): expected u64, found str"
}

test "choose what to do with unknown and repeated fields" {
    let input = r#"{"id":42,"id":43,"customer":"João","total_cents":3500,"note":"gift"}"#
    let refused: std.Result<Order, hemawire.Error> = try hemawire_json.decode<Order>(input)
    assert refused is .Err(_)

    let options = hemawire_json.DecodeOptions { unknown: .Ignore, duplicates: .KeepLast }
    let order = hemawire_json.decode<Order>(input, options)?
    assert order.id == 43
}

test "choose the names and the shape of the output" {
    let reading = Reading { sensor_id: 9007199254740993, last_value: std.f64.NAN }
    let text = hemawire_json.encode<Reading>(reading, .{ indent: 2, non_finite: .Null })?
    assert text == "{\n  \"sensorId\": 9007199254740993,\n  \"lastValue\": null\n}"
}

test "a repeated ID is an error by default" {
    let order = std.json.Value.parse(r#"{"id":42,"id":43}"#)?
    let root = hemawire.Context { format: .Json }
    assert order.get("id")?.as_u64() == .Some(43)
    let result = try hemawire.required<u64>(order, "id", root)
    assert result is .Err(err) && err.kind == .DuplicateKey && err.context.path() == r#"$.id"#
}

test "a missing, quoted or too large ID" {
    let root = hemawire.Context { format: .Json }

    let missing = std.json.Value.parse(r#"{}"#)?
    let none = try hemawire.required<u64>(missing, "id", root)
    assert none is .Err(err) && err.kind == .Missing

    let quoted = std.json.Value.parse(r#"{"id":"042"}"#)?
    let text = try hemawire.required<u64>(quoted, "id", root)
    assert text is .Err(err) && err.kind == .Type

    let large = std.json.Value.parse(r#"{"id":18446744073709551616}"#)?
    let range = try hemawire.required<u64>(large, "id", root)
    assert range is .Err(err) && err.kind == .Range
}
```

Fetch the dependencies and run the tests.

```sh
blood pkg lock
blood test
```

All tests should pass. The [quickstart](docs/quickstart/README.md) builds the same flow as a program, and the [60-second demo](docs/demo/README.md) shows it on screen.

## Choose what happens to unexpected input

Each decode call takes its own options, in JSON and TOON.

| Option | Default | Alternatives |
| --- | --- | --- |
| `unknown`, a field the model does not declare | `.Reject` | `.Ignore` |
| `duplicates`, a field that appears twice | `.Reject` | `.KeepFirst`, `.KeepLast` |

TOON also takes `strict` and `indent`. With `strict: false`, TOON keeps the last value of a repeated key even under `.Reject`. The [guide](docs/guide/README.md#repeated-and-unknown-keys) has the details.

## Choose names and output

`@hemawire.Model(rename_all: "camelCase")`, written on a struct or enum, names all its fields or variants at once. The [attributes page](docs/attributes.md#one-rule-for-every-name) lists the rules.

| Encode option | Default | Alternative |
| --- | --- | --- |
| `indent`, JSON only | `0`, one line | spaces per nesting level, such as `2` |
| `non_finite`, NaN and infinity in JSON and TOON | `.Reject` | `.Null` |

A `null` written this way reads back only into an `Option<f64>`.

## Documentation

- [Data rules and diagnostics](docs/guide/README.md): numbers, `null`, repeated keys and errors.
- [Compatibility](docs/compatibility/README.md): what is tested, with links to the tests.
- [Field attributes and enums](docs/attributes.md).
- Examples: [convert without a model](examples/convert/README.md), [a type with its own rule](examples/custom_type/README.md), [a format of your own](examples/custom_format/README.md), which names itself in error reports.

## Community

- [Report a bug](https://github.com/whoisclebs/hemawire/issues/new?template=bug.yml) with the smallest synthetic input that reproduces it, what you expected and what you got.
- [Propose a change](https://github.com/whoisclebs/hemawire/issues/new?template=proposal.yml) or [pick a first contribution](CONTRIBUTING.md#first-contributions). English and Portuguese are welcome.

<details>
<summary>Working on HemaWire</summary>

The [orders example](examples/orders) turns [two JSON orders](examples/fixtures/orders.json) into [this TOON table](examples/fixtures/orders.toon) and back, preserving both IDs, the comma in Ana’s name and the tilde in João’s name. [Gate 02](docs/gates/02.md) records what is still pending.

Read the [mapping rules](docs/architecture.md) and [contribution guide](CONTRIBUTING.md). Run `blood check`, `blood lint` and `blood test` from the repository root. [AGENTS.md](AGENTS.md) covers the same workflow for coding agents.

</details>

[Meet the contributors](https://github.com/whoisclebs/hemawire/graphs/contributors) · [Open issues](https://github.com/whoisclebs/hemawire/issues) · [Star history](https://www.star-history.com/?repos=whoisclebs%2Fhemawire&type=date&legend=top-left)

## License

HemaWire is available under the [MIT License](LICENSE).
