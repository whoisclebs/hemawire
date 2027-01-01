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

> HemaWire está en pre-1.0 y todavía no tiene ninguna versión publicada. `@derive(hemawire.Model)` funciona en structs con campos con nombre, con [`rename`, `rename_all`, `alias`, valores por defecto, `omit_none` y `skip`](docs/attributes.md), y en [enums sin datos](docs/attributes.md#enums-without-data). También puedes implementar `hemawire.Model` a mano. `decode` y `encode` tipados funcionan para JSON y TOON. El códec TOON sigue `toon-spec: 4.4`, con una excepción: NaN e infinito fallan en lugar de convertirse en `null`, salvo que la llamada use `non_finite: .Null`, por lo que HemaWire no declara conformidad total con TOON ([lo que se ha probado](docs/compatibility/README.md)).

<details>
<summary>Compatibilidad con Blood 0.0.30</summary>

| Plataforma | Qué hemos probado |
| --- | --- |
| Linux x86-64 | Pruebas, ejemplo de pedidos y benchmark, en CI |
| WebAssembly (`wasm32-unknown`) | [JSON y TOON tipados de un pedido](qa/gates/rc/wasm/main.blood) y [el ID de un pedido](examples/smoke.blood), sin importar funciones del entorno de ejecución |
| Linux arm64 y macOS Apple silicon | [Pruebas de los paquetes y ejemplos de pedidos](.github/workflows/candidate.yml), en CI |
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

En un directorio vacío, guarda esto como `package.blood`. Los tres paquetes vienen del mismo commit. Si usas un solo formato, declara solo su adaptador.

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

Guarda el código siguiente como `main.blood`. Convierte dos pedidos, señala un campo erróneo en los dos formatos y muestra las opciones de nombres, lectura y escritura.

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

Descarga las dependencias y ejecuta las pruebas.

```sh
blood pkg lock
blood test
```

Todas las pruebas deben pasar. La [guía rápida](docs/quickstart/README.md) (en inglés) arma el mismo flujo como un programa, y la [demostración de 60 segundos](docs/demo/README.md) (en inglés) muestra el resultado en pantalla.

## Elige qué hacer con entradas inesperadas

Cada llamada de lectura recibe sus propias opciones, en JSON y TOON.

| Opción | Por defecto | Alternativas |
| --- | --- | --- |
| `unknown`, un campo que el modelo no declara | `.Reject` | `.Ignore` |
| `duplicates`, un campo que aparece dos veces | `.Reject` | `.KeepFirst`, `.KeepLast` |

TOON también acepta `strict` e `indent`. Con `strict: false`, TOON conserva el último valor de una clave repetida incluso con `.Reject`. La [guía](docs/guide/README.md#repeated-and-unknown-keys) (en inglés) tiene los detalles.

## Elige los nombres y la salida

`@hemawire.Model(rename_all: "camelCase")`, escrito en un struct o enum, nombra todos sus campos o variantes a la vez. Las reglas están en la [página de atributos](docs/attributes.md#one-rule-for-every-name) (en inglés).

| Opción de escritura | Por defecto | Alternativa |
| --- | --- | --- |
| `indent`, solo en JSON | `0`, una línea | espacios por nivel, como `2` |
| `non_finite`, NaN e infinito en JSON y TOON | `.Reject` | `.Null` |

Un `null` escrito así solo se vuelve a leer en un `Option<f64>`.

## Documentación

- [Reglas de datos y diagnósticos](docs/guide/README.md) (en inglés).
- [Compatibilidad](docs/compatibility/README.md): lo que se ha probado, con enlaces a las pruebas.
- [Atributos de campos y enums](docs/attributes.md).
- Ejemplos: [conversión sin modelo](examples/convert/README.md), [un tipo con su propia regla](examples/custom_type/README.md), [un formato propio](examples/custom_format/README.md), que aparece con su nombre en los errores.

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
