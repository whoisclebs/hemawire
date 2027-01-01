# Replays (Q4)

Reduced inputs kept as plain tests. `qa/properties/run.sh` copies the `*.blood` files here next to the property
tests and runs them on the VM and the native engine.

So far the library has produced no failure. The two reductions below come from the negative controls in `run.sh`, which
break an expectation on purpose to show that a failure records its seed and a reduced input.

| Control | Seed | Reduced input |
| --- | --- | --- |
| expect TOON to keep number spelling | 0 | `[[{"a":{"aa":null,"a":null,"aaaa":10.000000}},[{"":null},{"":"a"},{"":false}],0]]`, indent 2, comma, strict |
| expect `count` to default to 8 | 0 | a tree printed by the run, reading `defaults from JSON` |

The first is kept in `replay_tests.blood`: TOON reads `10.000000` back as `10`, which is the agreed behaviour.

A `bt1_` token names the draws of one generator. It stops replaying when the generator changes, which is why a fix
should add the reduced input here as a literal.
