# Consumer applications

Three applications that install HemaWire from Git, as a project outside this repository does. None of them is a
workspace member.

| Directory | Declares | Shows |
| --- | --- | --- |
| [json-and-toon](json-and-toon) | `hemawire`, `hemawire_json`, `hemawire_toon` | JSON to a TOON table, and a type error |
| [json-only](json-only) | `hemawire`, `hemawire_json` | JSON round trip and a type error |
| [toon-only](toon-only) | `hemawire`, `hemawire_toon` | TOON round trip and a type error |

The [quickstart](../../docs/quickstart/README.md) explains how to run one. To run all three in temporary
directories and compare them with their `expected-output.txt`:

```sh
examples/consumer/verify.sh
```
