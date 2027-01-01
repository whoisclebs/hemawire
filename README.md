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

> HemaWire is pre-1.0. Today you can use `@derive(hemawire.Model)` on structs with named fields, with [`rename`, `rename_all`, `alias`, defaults, `omit_none` and `skip`](docs/attributes.md), or implement `hemawire.Model` by hand. Derived models reject undeclared fields by default. The [JSON](json/contract_tests.blood) and [TOON](toon/contract_tests.blood) packages contain contract tests. Typed `decode` and `encode` work for JSON and TOON ([orders example](examples/orders)). The TOON codec targets `toon-spec: 4.4`, with one exception: NaN and infinity fail instead of becoming `null`, unless the call sets `non_finite: .Null` ([what is tested](docs/compatibility/README.md)).

<details>
<summary>Compatibility with Blood 0.0.30</summary>

| Target | What we’ve tested |
| --- | --- |
| Linux x86-64 | Native tests, order example and benchmark |
| WebAssembly (`wasm32-unknown`) | [Read and write an order ID](examples/smoke.blood) with no host imports |
| Linux arm64 and macOS Apple silicon | Untested |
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

In an empty directory, save this as `package.blood`. Only the tests need filesystem access.

<!-- manifest -->
```blood
Package {
    name: "demo"
    toolchain: "0.0.30"
    caps: []
    test_caps: [.Fs]
    deps: [
        Dep {
            name: "hemawire"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                branch: "main"
                path: "core"
            }
        }
    ]
}
```

Save the two tests below as `main.blood`. The first uses Blood’s in-memory filesystem. The second checks the error you get from the order with two IDs.

<!-- demo -->
```blood
namespace demo

test "keep every digit of the order ID" {
    provide { std.sys.MemFs } {
        let input = r#"{"id":9007199254740993,"customer":"Ana, Silva"}"#
        std.sys.Fs.write("/order.json", std.bytes.of_str(input))?
        let bytes = std.sys.Fs.read("/order.json")?
        let order = std.json.Value.parse_bytes(bytes)?
        let root = hemawire.Context { format: .Json }
        let id = hemawire.required<u64>(order, "id", root)?
        assert id == 9007199254740993
        let encoded = hemawire.to_value(id, root.field("id"))?
        assert encoded.encode() == "9007199254740993"
    }
}

test "reject a repeated order ID" {
    let order = std.json.Value.parse(r#"{"id":42,"id":43}"#)?
    let root = hemawire.Context { format: .Json }
    assert order.get("id")?.as_u64() == .Some(43)
    let result = try hemawire.required<u64>(order, "id", root)
    assert result is .Err(err) && err.kind == .DuplicateKey && err.context.path() == r#"$.id"#
}
```

Fetch the dependency and run the tests.

```sh
blood pkg lock
blood test
```

Both tests should pass. Commit `package.lock` to keep using the same revision of `main` until the first release.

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
