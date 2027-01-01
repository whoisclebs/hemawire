<p align="center">
  <a href="https://github.com/whoisclebs/hemawire"><img src="docs/assets/hemawire.svg" alt="HemaWire" width="236"></a>
</p>

<p align="center">
  <strong>Serialización tipada para <a href="https://github.com/anomalyco/blood">Blood</a>.</strong><br>
  Conserva todos los dígitos de un ID de 64 bits e identifica el campo que falló.
</p>

<p align="center">
  <a href="https://github.com/anomalyco/blood/releases/tag/v0.0.30"><img alt="Blood 0.0.30" src="https://img.shields.io/badge/Blood-0.0.30-d43121?labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/actions/workflows/ci.yml?query=branch%3Amain"><img alt="CI de la rama main" src="https://img.shields.io/github/actions/workflow/status/whoisclebs/hemawire/ci.yml?branch=main&amp;label=CI&amp;labelColor=24292f"></a>
  <a href="https://github.com/whoisclebs/hemawire/stargazers"><img alt="Estrellas en GitHub" src="https://img.shields.io/github/stars/whoisclebs/hemawire?style=flat&amp;color=9c6200&amp;labelColor=24292f"></a>
  <a href="LICENSE"><img alt="Licencia" src="https://img.shields.io/github/license/whoisclebs/hemawire?color=38675b&amp;labelColor=24292f"></a>
</p>

<p align="center">
  <a href="#primeros-pasos">Primeros pasos</a> ·
  <a href="#usa-hemawire-en-tu-proyecto">Instalación</a> ·
  <a href="examples/">Ejemplos</a> ·
  <a href="docs/architecture.md">Arquitectura</a> ·
  <a href="CONTRIBUTING.md">Contribuir</a> ·
  <a href="CHANGELOG.md">Novedades</a>
</p>

<p align="center"><a href="README.md">English</a> · <a href="README.pt-BR.md">Português</a> · <strong>Español</strong></p>

## ¿Por qué HemaWire?

- **Enteros exactos.** El ID de pedido `9007199254740993` se redondea a `9007199254740992` al convertirlo a `f64`. HemaWire lee los dígitos originales como un `u64`.
- **Localiza el error.** Un error `Range` en `$[1].id` indica que el ID del segundo pedido está fuera del rango de un `u64`.
- **Lee solo los campos que necesitas.** El [modelo `Reference`](examples/reference.blood) extrae solo el campo `id` de cada pedido. Comprueba que aparezca exactamente una vez aunque omitas `customer` y `total_cents`.

> HemaWire aún no ha llegado a la versión 1.0. Hoy puedes usar `@derive(hemawire.Model)` en structs con campos con nombre, con [`rename`, `alias`, valores por defecto, `omit_none` y `skip`](docs/attributes.md), o implementar `hemawire.Model` a mano. Los modelos derivados rechazan por defecto los campos no declarados. Los paquetes [JSON](json/contract_tests.blood) y [TOON](toon/contract_tests.blood) contienen pruebas de contrato. `decode` y `encode` tipados ya funcionan con JSON y TOON ([ejemplo de pedidos](examples/orders)). El códec TOON sigue `toon-spec: 4.4`, con una excepción: NaN e infinito fallan en lugar de convertirse en `null`, salvo que la llamada use `non_finite: .Null` ([lo que está probado](docs/compatibility/README.md)).

<details>
<summary>Compatibilidad con Blood 0.0.30</summary>

| Plataforma | Qué hemos probado |
| --- | --- |
| Linux x86-64 | Pruebas nativas, ejemplo de pedidos y prueba de rendimiento |
| WebAssembly (`wasm32-unknown`) | [Lectura y escritura de un ID de pedido](examples/smoke.blood) sin importaciones del entorno anfitrión |
| Linux arm64 y macOS con Apple silicon | Sin probar |
| Windows | Experimental en Blood, sin probar en HemaWire |

Blood está en fase prealfa. Su verificador de propiedad tiene limitaciones conocidas y sus implementaciones nativas de criptografía y TLS aún no se han auditado.

</details>

## Primeros pasos

En Linux x86-64, instala [Blood 0.0.30](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started) y Clang 16 o posterior. Ejecuta el ejemplo de pedidos desde la raíz del repositorio.

```sh
git clone https://github.com/whoisclebs/hemawire.git
cd hemawire
blood run orders.main
```

Deberías ver `First order ID: 9007199254740993`. Compara el último dígito con el del ID del pedido de Ana en [orders.json](examples/fixtures/orders.json).

El tipo `std.json.Value` de Blood conserva el texto original del número. HemaWire comprueba que `id` aparezca una sola vez y que su valor quepa en un `u64`. Si otro sistema lee todos los números en doble precisión, acuerda con su equipo cómo representar los ID mayores que `2^53 − 1` como cadenas de texto.

## ¿Qué pasa si un pedido tiene dos ID?

```json
{"id":42,"id":43}
```

En Blood, `order.get("id")` devuelve `43`. En HemaWire, `required<u64>` devuelve el error `DuplicateKey` en `$.id`.

| Pedido | Resultado al leer `id` como `u64` |
| --- | --- |
| `{"id":42}` | `42` |
| `{}` | `Missing` en `$.id` |
| `{"id":"042"}` | `Type` en `$.id` |
| `{"id":18446744073709551616}` | `Range` en `$.id` |

## Usa HemaWire en tu proyecto

En un directorio vacío, guarda este contenido en `package.blood`. Solo las pruebas necesitan acceso al sistema de archivos.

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

Guarda las dos pruebas siguientes en `main.blood`. La primera usa el sistema de archivos en memoria de Blood. La segunda comprueba qué error devuelve HemaWire al leer el pedido con dos ID.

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

Descarga la dependencia y ejecuta las pruebas.

```sh
blood pkg lock
blood test
```

Ambas pruebas deberían pasar. Incluye `package.lock` en tu repositorio para seguir usando la misma revisión de `main` hasta que se publique la primera versión.

## Comunidad

- [Informa de un error](https://github.com/whoisclebs/hemawire/issues/new?template=bug.yml). Incluye el ejemplo más pequeño que lo reproduzca con datos ficticios, el resultado que esperabas y el que obtuviste.
- [Propón un cambio](https://github.com/whoisclebs/hemawire/issues/new?template=proposal.yml) o [elige tu primera contribución](CONTRIBUTING.md#first-contributions). Puedes participar en inglés o en portugués.

<details>
<summary>Cómo contribuir a HemaWire</summary>

El [ejemplo de pedidos](examples/orders) convierte [dos pedidos en JSON](examples/fixtures/orders.json) en [esta tabla TOON](examples/fixtures/orders.toon) y de vuelta, conservando ambos ID, la coma en el nombre de Ana y la tilde en el de João. El [gate 02](docs/gates/02.md) recoge lo que sigue pendiente.

Lee las [reglas de conversión](docs/architecture.md) y la [guía de contribución](CONTRIBUTING.md). Ejecuta `blood check`, `blood lint` y `blood test` desde la raíz del repositorio. [AGENTS.md](AGENTS.md) explica el mismo proceso para los agentes de programación.

</details>

[Conoce a quienes contribuyen](https://github.com/whoisclebs/hemawire/graphs/contributors) · [Incidencias abiertas](https://github.com/whoisclebs/hemawire/issues) · [Historial de estrellas](https://www.star-history.com/?repos=whoisclebs%2Fhemawire&type=date&legend=top-left)

## Licencia

HemaWire se distribuye bajo la [licencia MIT](LICENSE).
