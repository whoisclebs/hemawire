# Início rápido: um modelo, uma tabela, um erro de tipo

[English](README.md)

1. Instale o [Blood 0.0.30](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started), Clang 16 ou mais
   novo e Git.
2. Em um diretório vazio, copie `package.blood`, `order.blood` e `main.blood` de
   [examples/consumer/json-and-toon](../../examples/consumer/json-and-toon).
3. Rode:

```sh
blood pkg lock
blood run shop.main
```

Saída:

```text
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
toon: Type at $[1].total_cents (line 3, column 12): expected u64, found str
```

A última linha diz que o segundo pedido (`$[1]`, a contagem começa em 0) tem um texto em `total_cents`, na linha 3,
coluna 12. O valor não aparece na mensagem.

Para usar um só formato, veja [json-only](../../examples/consumer/json-only) ou
[toon-only](../../examples/consumer/toon-only). O outro adaptador não é baixado.

**Forma de instalação testada:** dependência Git fixada em um commit
(`7b8911e2ba16f29f2b1fd7f21d960958055d07e7e535cec7d420e346ad9daf76`), a partir de um diretório novo, em Linux x86-64. Ainda não há release.
Dependência por `branch` ou por caminho local para os adaptadores não foi testada aqui.
