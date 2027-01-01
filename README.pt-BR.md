<p align="center">
  <a href="https://github.com/whoisclebs/hemawire"><img src="docs/assets/hemawire.svg" alt="HemaWire" width="236"></a>
</p>

<p align="center">
  <strong>Serialização tipada para <a href="https://github.com/anomalyco/blood">Blood</a>.</strong><br>
  Preserve todos os dígitos de um ID de 64 bits e saiba qual campo deu erro.
</p>

<p align="center">
  <a href="https://github.com/anomalyco/blood/releases/tag/v0.0.30"><img alt="Blood 0.0.30" src="https://img.shields.io/badge/Blood-0.0.30-d43121?labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/actions/workflows/ci.yml?query=branch%3Amain"><img alt="CI da branch main" src="https://img.shields.io/github/actions/workflow/status/whoisclebs/hemawire/ci.yml?branch=main&amp;label=CI&amp;labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/stargazers"><img alt="Estrelas no GitHub" src="https://img.shields.io/github/stars/whoisclebs/hemawire?style=flat&amp;color=9c6200&amp;labelColor=24292f"></a>
  <a href="LICENSE"><img alt="Licença" src="https://img.shields.io/github/license/whoisclebs/hemawire?color=38675b&amp;labelColor=24292f"></a>
</p>

<p align="center">
  <a href="#primeiros-passos">Primeiros passos</a> ·
  <a href="#use-a-hemawire-no-seu-projeto">Instalação</a> ·
  <a href="examples/">Exemplos</a> ·
  <a href="docs/architecture.md">Arquitetura</a> ·
  <a href="CONTRIBUTING.md">Contribuir</a> ·
  <a href="CHANGELOG.md">Novidades</a>
</p>

<p align="center"><a href="README.md">English</a> · <strong>Português</strong> · <a href="README.es.md">Español</a></p>

## Por que usar a HemaWire?

- **Inteiros exatos.** Em `f64`, o ID `9007199254740993` vira `9007199254740992`. A HemaWire lê os dígitos originais como `u64`.
- **Identifique o pedido com erro.** Um erro `Range` em `$[1].id` indica que o ID do segundo pedido não cabe em um `u64`.
- **Leia só os campos que interessam.** O [modelo `Reference`](examples/reference.blood) lê apenas o `id` de cada pedido. Mesmo ignorando `customer` e `total_cents`, ele verifica se o campo `id` aparece exatamente uma vez.

> A HemaWire está em pré-1.0 e ainda não tem release. `@derive(hemawire.Model)` funciona em structs com campos nomeados, com [`rename`, `rename_all`, `alias`, valores padrão, `omit_none` e `skip`](docs/attributes.md), e em [enums sem dados](docs/attributes.md#enums-without-data). Você também pode implementar `hemawire.Model` manualmente. `decode` e `encode` tipados funcionam para JSON e TOON. O codec TOON segue `toon-spec: 4.4`, com uma exceção: NaN e infinito falham em vez de virar `null`, a menos que a chamada use `non_finite: .Null`, por isso a HemaWire não declara conformidade total com o TOON ([o que foi testado](docs/compatibility/README.md)).

<details>
<summary>Compatibilidade com o Blood 0.0.30</summary>

| Plataforma | O que testamos |
| --- | --- |
| Linux x86-64 | Testes, exemplo de pedidos e benchmark, no CI |
| WebAssembly (`wasm32-unknown`) | [JSON e TOON tipados de um pedido](qa/gates/rc/wasm/main.blood) e [o ID de um pedido](examples/smoke.blood), sem importar funções do ambiente de execução |
| Linux arm64 e macOS Apple silicon | [Testes dos pacotes e exemplos de pedidos](.github/workflows/candidate.yml), no CI |
| Windows | Suporte experimental no Blood. Ainda não testamos a HemaWire nessa plataforma |

O Blood está em fase pré-alfa. O verificador de regras de posse tem limitações conhecidas. As implementações nativas de criptografia e TLS ainda não passaram por auditoria.

</details>

## Primeiros passos

No Linux x86-64, instale o [Blood 0.0.30](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started) e o Clang 16 ou superior. Na raiz do repositório, rode o exemplo de pedidos.

```sh
git clone https://github.com/whoisclebs/hemawire.git
cd hemawire
blood run orders.main
```

Você verá `First order ID: 9007199254740993`. Confira o último dígito do ID no pedido da Ana em [orders.json](examples/fixtures/orders.json).

O tipo `std.json.Value` do Blood preserva o texto original de cada número. A HemaWire verifica se `id` aparece uma única vez e se o valor cabe em um `u64`. Se o sistema que recebe os dados lê todos os números como `double`, defina no contrato da API que IDs acima de `2^53 − 1` serão enviados como texto.

## E se um pedido tiver dois IDs?

```json
{"id":42,"id":43}
```

No Blood, `order.get("id")` retorna `43`. Na HemaWire, `required<u64>` aponta o erro `DuplicateKey` em `$.id`.

| Pedido | Resultado da leitura de `id` como `u64` |
| --- | --- |
| `{"id":42}` | `42` |
| `{}` | `Missing` em `$.id` |
| `{"id":"042"}` | `Type` em `$.id` |
| `{"id":18446744073709551616}` | `Range` em `$.id` |

## Use a HemaWire no seu projeto

Em uma pasta vazia, salve o conteúdo abaixo em `package.blood`. Os três pacotes vêm do mesmo commit. Se você usa só um formato, declare apenas o adaptador dele.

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
                rev: "1a08fbdc49e9466cb6ade676f50cd434246e9b4dd09b1b600cd31049c2d0e925"
                path: "core"
            }
        },
        Dep {
            name: "hemawire_json"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "1a08fbdc49e9466cb6ade676f50cd434246e9b4dd09b1b600cd31049c2d0e925"
                path: "json"
            }
        },
        Dep {
            name: "hemawire_toon"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "1a08fbdc49e9466cb6ade676f50cd434246e9b4dd09b1b600cd31049c2d0e925"
                path: "toon"
            }
        },
    ]
}
```

Salve o código abaixo em `main.blood`. Ele converte dois pedidos, aponta um campo errado nos dois formatos e mostra as opções de nomes, leitura e escrita.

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

Baixe as dependências e rode os testes.

```sh
blood pkg lock
blood test
```

Todos os testes devem passar. O [guia rápido](docs/quickstart/README.pt-BR.md) monta o mesmo fluxo como um programa, e a [demonstração de 60 segundos](docs/demo/README.md) (em inglês) mostra o resultado na tela.

## Escolha o que fazer com entradas inesperadas

Cada chamada de leitura recebe suas próprias opções, em JSON e TOON.

| Opção | Padrão | Alternativas |
| --- | --- | --- |
| `unknown`, campo que o modelo não declara | `.Reject` | `.Ignore` |
| `duplicates`, campo que aparece duas vezes | `.Reject` | `.KeepFirst`, `.KeepLast` |

O TOON também aceita `strict` e `indent`. Com `strict: false`, o TOON fica com o último valor de uma chave repetida mesmo com `.Reject`. Os detalhes estão no [guia](docs/guide/README.md#repeated-and-unknown-keys) (em inglês).

## Escolha os nomes e a saída

`@hemawire.Model(rename_all: "camelCase")`, escrito em uma struct ou enum, nomeia todos os campos ou variantes de uma vez. As regras estão na [página de atributos](docs/attributes.md#one-rule-for-every-name) (em inglês).

| Opção de escrita | Padrão | Alternativa |
| --- | --- | --- |
| `indent`, só em JSON | `0`, uma linha | espaços por nível, como `2` |
| `non_finite`, NaN e infinito em JSON e TOON | `.Reject` | `.Null` |

Um `null` escrito assim só é lido de volta em um `Option<f64>`.

## Documentação

- [Regras de dados e diagnósticos](docs/guide/README.md), com um [resumo em português](docs/guide/resumo.pt-BR.md).
- [Compatibilidade](docs/compatibility/README.md): o que foi testado, com links para os testes.
- [Atributos de campos e enums](docs/attributes.md).
- Exemplos: [conversão sem modelo](examples/convert/README.md), [um tipo com regra própria](examples/custom_type/README.md), [um formato seu](examples/custom_format/README.md), que aparece com o próprio nome nos erros.

## Comunidade

- [Relate um bug](https://github.com/whoisclebs/hemawire/issues/new?template=bug.yml) com o menor exemplo que reproduza o problema. Use dados fictícios e conte o que você esperava e o que aconteceu.
- [Proponha uma mudança](https://github.com/whoisclebs/hemawire/issues/new?template=proposal.yml) ou [escolha sua primeira contribuição](CONTRIBUTING.md#first-contributions). Você pode participar em português ou inglês.

<details>
<summary>Como contribuir com a HemaWire</summary>

O [exemplo de pedidos](examples/orders) converte [dois pedidos em JSON](examples/fixtures/orders.json) [nesta tabela TOON](examples/fixtures/orders.toon) e de volta, preservando os dois IDs, a vírgula no nome de Ana e o til no nome de João. O [gate 02](docs/gates/02.md) registra o que ainda falta.

Leia as [regras de mapeamento](docs/architecture.md) e o [guia de contribuição](CONTRIBUTING.md). Na raiz do repositório, rode `blood check`, `blood lint` e `blood test`. O [AGENTS.md](AGENTS.md) orienta os agentes de código.

</details>

[Conheça quem contribui](https://github.com/whoisclebs/hemawire/graphs/contributors) · [Issues abertas](https://github.com/whoisclebs/hemawire/issues) · [Histórico de estrelas](https://www.star-history.com/?repos=whoisclebs%2Fhemawire&type=date&legend=top-left)

## Licença

A HemaWire é distribuída sob a [licença MIT](LICENSE).
