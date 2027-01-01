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

> A HemaWire está em pré-1.0. Hoje você pode usar `@derive(hemawire.Model)` em structs com campos nomeados, com [`rename`, `alias`, valores padrão, `omit_none` e `skip`](docs/attributes.md), ou implementar `hemawire.Model` manualmente. Modelos derivados rejeitam, por padrão, campos não declarados. Os pacotes [JSON](json/contract_tests.blood) e [TOON](toon/contract_tests.blood) contêm testes de contrato. `decode` e `encode` tipados já funcionam para JSON e TOON ([exemplo de pedidos](examples/orders)). O codec TOON segue `toon-spec: 4.4`, com uma exceção: NaN e infinito falham em vez de virar `null`, a menos que a chamada use `non_finite: .Null` ([o que foi testado](docs/compatibility/README.md)).

<details>
<summary>Compatibilidade com o Blood 0.0.30</summary>

| Plataforma | O que testamos |
| --- | --- |
| Linux x86-64 | Testes nativos, exemplo de pedidos e benchmark |
| WebAssembly (`wasm32-unknown`) | [Leitura e escrita do ID de um pedido](examples/smoke.blood) sem importar funções do ambiente de execução |
| Linux arm64 e macOS Apple silicon | Ainda não testamos |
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

Em uma pasta vazia, salve o conteúdo abaixo em `package.blood`. Só os testes precisam de acesso ao sistema de arquivos.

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

Salve os dois testes abaixo em `main.blood`. O primeiro usa o sistema de arquivos em memória do Blood. O segundo confere o erro que a HemaWire retorna quando o pedido tem dois IDs.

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

Baixe a dependência e rode os testes.

```sh
blood pkg lock
blood test
```

Os dois testes devem passar. Inclua o arquivo `package.lock` no commit para continuar usando a mesma revisão da branch `main` até o primeiro lançamento.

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
