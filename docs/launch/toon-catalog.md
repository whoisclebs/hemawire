# Draft: TOON implementation catalog entry

The catalog is the "Community Implementations" table of
[docs/ecosystem/implementations.md](https://github.com/toon-format/toon/blob/main/docs/ecosystem/implementations.md)
in `toon-format/toon`, sorted by language. That page asks for one row per project. Do not open the pull request
before 0.1.0 exists.

Row:

```text
| **Blood** | [hemawire](https://github.com/whoisclebs/hemawire) | 4.4 | [@whoisclebs](https://github.com/whoisclebs) |
```

Pull request text:

> Adds HemaWire, typed JSON and TOON serialization for Blood. It targets `toon-spec: 4.4` and runs the spec's
> encode and decode fixtures in CI. One deliberate exception: by default NaN and infinity raise an error where 4.4 asks
> for `null`, and `non_finite: .Null` writes it. Evidence: https://github.com/whoisclebs/hemawire/blob/main/docs/compatibility/README.md
