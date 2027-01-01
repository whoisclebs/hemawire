# Resumo: regras de dados e diagnóstico

O [guia completo](README.md), em inglês, traz os exemplos em JSON e TOON. Cada regra abaixo vem de um teste em
[guide_tests.blood](tests/guide_tests.blood). Para rodar todos, use `docs/guide/run.sh`.

| Assunto | Regra | Teste |
| --- | --- | --- |
| Dois formatos | O mesmo modelo lê e escreve JSON e TOON. Os pedidos de exemplo voltam byte a byte | `one model reads and writes both formats` |
| Erro por campo | O erro traz categoria, caminho, tipo esperado e encontrado. No TOON traz também linha e coluna | `a wrong field is reported and can be corrected` |
| Números | Inteiros nunca passam por `f64`. Fora da faixa dá `Range`. Fração em campo inteiro dá `Type`. Gravar `NaN` ou infinito dá `Range`; com `non_finite: .Null` na chamada vira `null`, que só volta em um campo `Option<f64>` | `the numeric domain of u64` |
| IDs no JavaScript | Acima de `2^53 − 1`, envie como texto, com um tipo próprio escrito à mão | `an ID above 2^53 - 1 travels as a string` |
| `null` e ausência | Em `Option`, os dois viram `None`, e `None` é escrito como `null`, ou omitido com `omit_none`. Nos demais campos são erro, e um padrão cobre só a ausência | `null and missing in derived models` |
| Chaves repetidas | Recusadas por padrão. `duplicates: .KeepFirst` ou `.KeepLast` fica com um dos valores, e o TOON com `strict: false` fica com o último | `repeated and unknown keys` |
| Chaves desconhecidas | Recusadas em modelos derivados, a não ser com `unknown: .Ignore` | `repeated and unknown keys` |
| Equivalência | Vale o valor, não a grafia. A ordem das chaves não muda um modelo derivado | `equivalence is by value, not by spelling` |

## Corrigir um campo

```toon
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,abc
```

O erro é `Type` em `$[1].total_cents` (o segundo pedido), linha 3, coluna 12: esperava `u64` e encontrou `str`.
Troque `abc` pelo valor em centavos.

```toon
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
```

## O que está testado

Veja [o que foi testado e o que está planejado](../compatibility/README.md).
