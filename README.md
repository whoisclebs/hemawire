# HemaWire

**Typed serialization for [Blood](https://github.com/anomalyco/blood), starting with exact 64-bit IDs and field-level errors.**

[![CI](https://github.com/whoisclebs/hemawire/actions/workflows/ci.yml/badge.svg)](https://github.com/whoisclebs/hemawire/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-red)](LICENSE)
[Quick start](#quick-start) · [Design](docs/architecture.md) · [Contribute](CONTRIBUTING.md) · [Português](#em-português)

| Maturity | Blood | Tested here | Still unverified |
| --- | --- | --- | --- |
| Pre-1.0 · unreleased | [0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30) | Linux x86-64, Wasm `wasm32-unknown` (pure example) | Linux arm64, macOS Apple Silicon, experimental Windows |

An order arrives with ID `9007199254740993`. Converting it to a double can change its last digit. HemaWire reads the original digits from Blood’s ordered `std.json.Value` and maps them to a checked `u64`. If a field is missing, repeated or the wrong type, the error points to the field, such as `$[0].id`.

The goal is one model for JSON and TOON. **Today the core supports manual models, unsigned IDs and required fields.** The JSON and TOON packages hold contract tests. Full codecs and `@derive(hemawire.Model)` are planned.

## Quick start

Install [Blood](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started) and Clang 16+ on Linux x86-64. The workspace pins the compiler. Clone the repository and run the checks from its root.

```sh
git clone https://github.com/whoisclebs/hemawire.git
cd hemawire
blood check
blood test
blood run orders.main
```

Expected output is `First order ID: 9007199254740993`. The [example](examples/main.blood) uses the host filesystem. Its [test](examples/main_tests.blood) supplies `std.sys.MemFs` to the same function.

## Try the core in another project

In a new directory, save this as `package.blood`. Until the first release, use the development branch and commit the generated `package.lock` to pin your checkout.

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
            source: .Git { url: "https://github.com/whoisclebs/hemawire.git", branch: "main", path: "core" }
        }
    ]
}
```

Save this as `main.blood`, then run `blood pkg lock` and `blood test`.

<!-- demo -->
```blood
namespace demo

test "read an exact order ID without touching disk" {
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
```

For a complete manual implementation of `hemawire.Model`, see [Reference](examples/reference.blood). It selects just the ID and writes only that field. If a receiving system stores all numbers as IEEE 754 doubles, agree on textual IDs for values beyond `2^53 − 1`.

## Help shape the first release

Start with a [small contribution](CONTRIBUTING.md#first-contributions) or [open an issue](https://github.com/whoisclebs/hemawire/issues/new/choose) with a synthetic input and its expected output. We welcome reports and pull requests in English or Portuguese.

- **Now** · Review the [mapping contract](docs/architecture.md) and test edge cases.
- **Next** · Generate mappings for named structs and build independent JSON and TOON adapters.
- **First demonstration** · Turn [these orders](examples/fixtures/orders.json) into [this table](examples/fixtures/orders.toon) and back, preserving every digit. Report a bad cell as `$[1].total_cents`, line 3.

Blood is pre-alpha. Its ownership checker has known limitations and its native cryptography and TLS are unaudited. HemaWire makes no cryptographic guarantees.

## Em português

A HemaWire está na fase de fundação. O núcleo preserva IDs de 64 bits, identifica campos ausentes ou repetidos e informa o caminho do erro. Os adaptadores completos de JSON e TOON vêm depois. Para experimentar, rode `blood test` e `blood run orders.main` na raiz do projeto. Contribuições em português são bem-vindas.

[MIT](LICENSE) · [Changelog](CHANGELOG.md)
