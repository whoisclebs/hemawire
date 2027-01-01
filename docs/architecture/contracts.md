# Module contracts for 0.1.0

Accepted in A1. The reasons are in [accepted.md](../decisions/accepted.md). A signature below is the interface other
tasks may build against. Change it through the integrator, in the same PR that changes this file. Today `core/` has everything in
the block below except `canonical_number` (C3).

## Layers

```text
hemawire_json ──┐
                ├──> hemawire (core) ──> std
hemawire_toon ──┘
      └──> toon (writer only, pinned)
```

All three declare `caps: []`. Adapters never import each other. No global mutable state, no I/O.

## Core: `hemawire`

```blood
// Derivable for structs with named fields and for enums without data.
@deriver(hemawire.derive, attrs: hemawire.Attrs,
    uses: [hemawire.required, hemawire.optional, hemawire.required_aliased, hemawire.optional_aliased,
        hemawire.present, hemawire.deny_unknown, hemawire.object, hemawire.object_omitting,
        hemawire.Context.field, std.Option, hemawire.variant_text, hemawire.variant_index,
        /* and the `JsonReader` and `JsonWriter` functions of the direct path */])
pub trait Model {
    fn to_value(x: Self, ctx: Context) -> std.json.Value from {} fails { Error }
    fn from_value(value: std.json.Value, ctx: Context) -> Self from {} fails { Error }
    // The direct path between JSON text and a value. The defaults go through the two functions above.
    fn write_json(x: Self, mut writer: JsonWriter) from {} fails { Undecided }
    fn read_json(text: [u8], mut at: u64, mut reader: JsonReader) -> Self from {} fails { Undecided }
}

@derive(Copy, Eq, Show)
pub enum UnknownFields { Reject, Ignore }

@derive(Copy, Eq, Show)
pub enum DuplicateKeys { Reject, KeepFirst, KeepLast }

// One member per key, in the place of the first. `.Reject` returns the tree as it is.
pub fn resolve_duplicates(move value: std.json.Value, duplicates: DuplicateKeys) -> std.json.Value

// `.Value`, `.Json` and `.Toon` are the library's own. Any other format is `.Named` with a short
// one-line name, which `report` prints. The enum gets no new case.
pub enum Format { Value, Json, Toon, Named { name: str } }

pub struct Context {
    pub format: Format = .Value
    pub segments: Vec<Segment> = []
    pub position: Option<Position> = .None
    pub unknown: UnknownFields = .Reject      // new. `field` and `index` keep it
    pub duplicates: DuplicateKeys = .Reject   // `field` and `index` keep it
}

@derive(Copy, Eq, Show)
pub enum ErrorKind { Type, Range, Missing, DuplicateKey, Syntax, Unknown, Limit }

pub struct Limits {
    pub max_bytes: u64 = 16_777_216           // input size
    pub max_depth: u64 = 128                  // nested containers. Values above 128 are refused
    pub max_members: u64 = 10_000             // members of one object
}

// Helpers for derived and manual models
pub fn required<T: Model>(value: std.json.Value, name: str, ctx: Context) -> T from {} fails { Error }
pub fn optional<T: Model>(value: std.json.Value, name: str, ctx: Context) -> Option<T> from {} fails { Error }
pub fn or_default<T: Model>(value: std.json.Value, name: str, move fallback: T, ctx: Context) -> T from { fallback } fails { Error }
pub fn deny_unknown(value: std.json.Value, names: Vec<str>, ctx: Context) fails { Error }
pub fn object(keys: Vec<str>, values: Vec<std.json.Value>) -> std.json.Value

// Helpers for field attributes
pub fn required_aliased<T: Model>(value: std.json.Value, name: str, alias: str, ctx: Context) -> T from {} fails { Error }
pub fn optional_aliased<T: Model>(value: std.json.Value, name: str, alias: str, ctx: Context) -> Option<T> from {} fails { Error }
pub fn present<T: Model>(value: std.json.Value, names: Vec<str>, ctx: Context) -> Option<T> from {} fails { Error }   // None only when missing
pub fn object_omitting(keys: Vec<str>, values: Vec<std.json.Value>, omitted: Vec<bool>) -> std.json.Value

// Helpers for enums without data
pub fn variant_text(name: str) -> std.json.Value
pub fn variant_index(value: std.json.Value, names: Vec<str>, ctx: Context) -> u64 from {} fails { Error }   // Type

// Diagnostics
pub fn Context.path(ctx: Context) -> str                // whole path, used as the key of a position table
pub fn Error.report(error: Error) -> str                // one line for logs, names cut after 64 bytes
pub fn Error.locate(error: Error, positions: std.Map<str, Position>) -> Error   // path or nearest ancestor

// Used by both adapters
pub fn check_input(length: u64, ctx: Context, limits: Limits) fails { Error }   // settings, then max_bytes
pub fn check_tree(value: std.json.Value, ctx: Context, limits: Limits) fails { Error }
pub fn canonical_number(text: str) -> Option<str>      // TOON 4.4 section 2 form, computed on digits

// The direct path, for the JSON adapter and derived code
pub struct Undecided {}                                // the tree has to decide. Not an error of the input
pub fn JsonReader.decode<T: Model>(input: str, unknown: UnknownFields, duplicates: DuplicateKeys, limits: Limits) -> T from {} fails { Undecided }
pub fn JsonWriter.encode<T: Model>(value: T, non_finite: NonFinite, limits: Limits) -> str from {} fails { Undecided }
pub fn has_surrogate_escape(text: [u8]) -> bool        // JSON text that the standard reader has accepted

// Impls: bool, str, i64, u64, f64 (finite), Vec<T>, Option<T>, std.Map<str, V>
```

Invariants:

- Integers never pass through `f64`. A number token is validated, then converted once.
- Fields are read by walking members in order. Never `get`, which hides a repeated key.
- `optional` returns `None` for a missing key and for `null`. `or_default` uses the fallback only for a missing key.
- `deny_unknown` runs before the fields are read. It refuses a value that is not an object, and under
  `UnknownFields.Ignore` does nothing else. A manual projection
  that does not call it keeps ignoring extra keys.
- Limits: `max_bytes` (16 MiB) is checked by adapters on input. `max_depth` counts nested objects and lists (a scalar
  document is 0) and `max_members` counts the members of one object. `check_tree` applies the last two. Lists have no
  length limit of their own.
- Each limit accepts its own value and refuses the next.
- The TOON reader has two more bounds. The column names repeated across the rows of a table may add up to
  16 times `max_bytes`, and more fails with `Limit`. The position table holds at most 64 MiB of paths; past that
  it records no more, without failing, and an error takes the position of an ancestor.
- Kinds: `Missing` and `Unknown` say that the shape of an object differs from the model. `Type` is a value of another
  type.
- `check_tree` fails on a number token that is not valid JSON (`Syntax`), unpaired keys and values (`Syntax`), a
  repeated key (`DuplicateKey`) and an exceeded limit (`Limit`). Adapters call it before writing.
- Writing a non-finite `f64` fails with `Range`. It becomes `null` only when the caller asks with
  `non_finite: .Null` on the encode options, which reaches the model through `Context.non_finite`.
- The direct path accepts only what the tree path accepts, with the same value or the same bytes. It fails with
  `Undecided` on any error and whenever it is not sure, and may do so on valid input. The adapter then repeats the work
  through the tree, which alone decides and builds the error.
- A manual model implements `to_value` and `from_value` only. The default `write_json` and `read_json` build the tree of
  that value and give it the same `Context` as the tree path. The other functions of `JsonReader` and `JsonWriter` are
  public because derived code calls them from other packages. They are not meant for manual models and may change.
- `canonical_number` returns `None` for an invalid token or an exponent beyond one billion.
- An error carries category, format, path, expected and found. Never the document or a field value.
- Lines and byte columns start at 1, list indexes at 0.

The field matrix in [values.md](../decisions/values.md#field-mapping) is accepted. `Option<Option<T>>` is refused.
The deriver accepts `rename`, `alias`, `omit_none`, `skip`, `rename_all` on the type and declared field defaults
([attributes](../attributes.md)). Enums without data are read and written as their variant name.

## JSON: `hemawire_json`

```blood
pub struct DecodeOptions {
    pub unknown: hemawire.UnknownFields = .Reject
    pub duplicates: hemawire.DuplicateKeys = .Reject
    pub limits: hemawire.Limits = hemawire.Limits {}
}
pub struct EncodeOptions {
    pub indent: u64 = 0
    pub non_finite: hemawire.NonFinite = .Reject
    pub limits: hemawire.Limits = hemawire.Limits {}
}

pub fn decode_value_bytes(input: [u8], options: DecodeOptions = DecodeOptions {}) -> std.json.Value from {} fails { hemawire.Error }
pub fn decode_value(input: str, options: DecodeOptions = DecodeOptions {}) -> std.json.Value from {} fails { hemawire.Error }
pub fn encode_value(value: std.json.Value, options: EncodeOptions = EncodeOptions {}) -> str from {} fails { hemawire.Error }

pub fn decode<T: hemawire.Model>(input: str, options: DecodeOptions = DecodeOptions {}) -> T from {} fails { hemawire.Error }
pub fn encode<T: hemawire.Model>(value: T, options: EncodeOptions = EncodeOptions {}) -> str from {} fails { hemawire.Error }
```

- Exactly one document. Output is compact JSON. A non-zero `indent` writes one member or element per line with that
  many spaces per level, at most 256, with no final newline. Tokens are the same as in compact output.
- `std.json.Bad` never escapes. It becomes `Syntax` (or `Limit` for size and depth) with `format: .Json` and the
  position from `Bad.location` when there is one.
- `decode` fills a model error that has no position with that of its path in the input, or else its nearest ancestor. A
  refused repeated key is placed on the repeating key. The input is walked again, only after a failure.
- Invalid UTF-8, a byte order mark and lone surrogates are rejected.
- `decode_value*` keeps repeated keys, as JSON allows them. `encode_value` refuses them. The typed `decode` has to call
  `check_tree` (J2), so that a repeated key never reaches a model unnoticed. Under `duplicates: .KeepFirst` or
  `.KeepLast` it calls `resolve_duplicates` first.
- The typed `decode` and `encode` take the direct path first. An input that ends in an error is therefore read twice, and
  once more to find the position.

## TOON: `hemawire_toon`

```blood
@derive(Copy, Eq, Show)
pub enum Delimiter { Comma, Tab, Pipe }

pub struct DecodeOptions {
    pub strict: bool = true
    pub indent: u64 = 2
    pub unknown: hemawire.UnknownFields = .Reject
    pub duplicates: hemawire.DuplicateKeys = .Reject
    pub limits: hemawire.Limits = hemawire.Limits {}
}
pub struct EncodeOptions {
    pub indent: u64 = 2
    pub delimiter: Delimiter = .Comma
    pub non_finite: hemawire.NonFinite = .Reject
    pub limits: hemawire.Limits = hemawire.Limits {}
}

pub fn decode_value_bytes(input: [u8], options: DecodeOptions = DecodeOptions {}) -> std.json.Value from {} fails { hemawire.Error }
pub fn decode_value(input: str, options: DecodeOptions = DecodeOptions {}) -> std.json.Value from {} fails { hemawire.Error }
pub fn encode_value(value: std.json.Value, options: EncodeOptions = EncodeOptions {}) -> str from {} fails { hemawire.Error }

pub fn decode<T: hemawire.Model>(input: str, options: DecodeOptions = DecodeOptions {}) -> T from {} fails { hemawire.Error }
pub fn encode<T: hemawire.Model>(value: T, options: EncodeOptions = EncodeOptions {}) -> str from {} fails { hemawire.Error }

// Internal, between the reader and the typed entry point
struct Located {
    value: std.json.Value
    positions: std.Map<str, hemawire.Position>      // key: hemawire.Context.path()
}
```

Reader:

- Keeps the number token as written, except that a negative zero becomes `0`. It never calls `parse_f64`.
- Records the position from the original line, before trimming or unescaping.
- `decode` fills a model error that has no position from the entry for its path, or else its nearest ancestor.
- Never reserves memory from a declared length. `strict: false` applies only the recoveries of TOON 4.4 section 14.4.
  Under it, or under `duplicates: .KeepFirst` or `.KeepLast`, a repeated key is resolved before the model can see it.

Writer:

- `check_tree`, then build `toon.Value` from the ordered tree, numbers through `canonical_number` and
  `toon.raw_string`. Never build `toon.Value.Number`. No `toon` type appears in a public signature.
- Keep the [adapter prototype](../../experiments/toon_encode/adapter.blood)'s duplicate check, because `toon.Value`
  objects are maps.
- Targets `toon-spec: 4.4`.
