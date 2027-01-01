# D0: deriving `Model` from another package

Status: confirmed with Blood 0.0.30 on Linux x86-64. Input for D1, D2 and A1.

## Decision

1. Keep `Model` as two static functions with an explicit context. Neither method takes a type parameter. Generic entry points stay free functions bounded by `<T: Model>`, as `hemawire.to_value` and `hemawire.from_value` already are.
2. Declare the deriver on the trait, in the package that declares the trait (`core`). A consumer only writes `@derive(...)` and depends on that package.
3. Keep manual implementations public. They cover the shapes the deriver refuses.

```blood
@deriver(derive, attrs: Attrs, uses: [required, optional, object, Context.field])
pub trait Model {
    fn to_value(x: Self, ctx: Context) -> std.json.Value from {} fails { Error }
    fn from_value(value: std.json.Value, ctx: Context) -> Self from {} fails { Error }
}
```

This is the signature `hemawire.Model` has today, so adding `@deriver` does not change a manual implementation.

## Experiment

`experiments/derive/` is its own workspace. `model` declares the trait, the deriver and three helpers. `consumer` depends on it through `.Path` and derives a public struct with a `u64`, a renamed `str` and an `Option<str>`. Run both cases with:

```sh
experiments/derive/run.sh
```

Blood resolves a path dependency only between members of one workspace, and D0 does not edit the root manifest. For that reason `model` carries a reduced copy of `Context` and `Error` instead of depending on `core`. The trait has the same shape. The production error type was not exercised here.

## What the compiler provides

| Piece | Observation |
| --- | --- |
| `std.meta.Schema` | `std.meta.def_info(s, s.target).shape` yields `.Struct { fields }`. Each field has its name, type handle and the attribute arguments for this trait. |
| `attrs:` | The compiler checks keys and value types against the `Attrs` struct before the deriver runs. The consumer writes `@derive_model.Model(rename: "..")`. |
| `uses:` and `std.meta.declared_use` | Generated code reaches a helper only when `uses` lists it. Removing `object` from the list fails with `missing declared helper: derive_model.object`. `std.meta.is_instance(s, ty, "std.Option", 1)` needs no entry. |
| Syntax tree | The deriver returns `DerivePlan.Emit` with one `ImplFn { name, body }` per trait function. Signatures come from the trait. Parameters are read by index with `std.meta.param`. Bodies are built with `quote { .. }` or `ExprNode` values. |
| Failures | Generated code is type checked like handwritten code. A call that can fail needs an explicit `?` inside the `quote`. |
| Inspection | `blood show --expanded derive_consumer.Order` prints the generated impl. |

## Failure cases

Each file in `experiments/derive/invalid/` is added to a copy of the consumer, and `blood check` must refuse it.

| Case | Refused by | Message contains | Manual impl |
| --- | --- | --- | --- |
| Unknown key `renmae` | compiler | `unknown attribute key renmae` | Not needed, fix the attribute |
| `rename: 1` | compiler | ``attribute key `rename` expects `str`, got `int` `` | Not needed, fix the attribute |
| `rename: ""` | deriver | `rename must not be empty` | Not needed, fix the attribute |
| Two fields named `id` on the wire | deriver | ``two fields use the wire name `id` `` | Not needed, fix the names |
| Generic struct | deriver | `does not support generic types` | Covers it: `Page<T>` in `manual.blood` |
| `f64` field, no impl | type checker | ``no impl of `derive_model.Model` for `f64` `` | Covers it: `Reading` in `manual.blood` maps the whole struct |

A consumer cannot add `impl Model for f64`, because it owns neither the trait nor the type. It has to write the impl for its own struct, or `core` has to provide the scalar.

## Open points for D1, D2 and A1

- `required` and `optional` must be public, since generated code calls them from the consumer's package.
- `core` needs `Model` impls for `str` and `Option<T>` before generation covers this shape.
- Here `None` is written as `null`. Omission, unknown fields and nested `Option` are not handled.
- A dependency fetched through `.Git`, enums, nested structs and Wasm were not tested.
